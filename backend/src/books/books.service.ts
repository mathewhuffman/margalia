import { Injectable, NotFoundException } from '@nestjs/common';
import { BookMetadataSource, type Prisma, type Chapter } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { RedisService } from '../redis/redis.service';
import { ListBooksQueryDto } from './dto/list-books-query.dto';
import { SearchBooksQueryDto } from './dto/search-books-query.dto';
import {
  type ExternalBookMetadata,
  OpenLibraryBooksService,
} from './open-library-books.service';

const bookListSelect = {
  id: true,
  title: true,
  author: true,
  coverUrl: true,
  hasChapters: true,
  publishedYear: true,
} satisfies Prisma.BookSelect;

const chapterSelect = {
  id: true,
  number: true,
  title: true,
  pageStart: true,
  pageEnd: true,
} satisfies Prisma.ChapterSelect;

const bookDetailSelect = {
  id: true,
  title: true,
  author: true,
  coverUrl: true,
  description: true,
  publishedYear: true,
  hasChapters: true,
  metadataSource: true,
  metadataKey: true,
  chapters: {
    orderBy: {
      number: 'asc',
    },
    select: chapterSelect,
  },
} satisfies Prisma.BookSelect;

type BookListItem = Prisma.BookGetPayload<{ select: typeof bookListSelect }>;
type BookDetailRecord = Prisma.BookGetPayload<{
  select: typeof bookDetailSelect;
}>;
type BooksPageResponse = {
  items: ReturnType<BooksService['mapBookListItem']>[];
  page: number;
  limit: number;
  total: number;
  hasMore: boolean;
  nextPage: number | null;
};

@Injectable()
export class BooksService {
  private readonly searchCacheTtlSeconds = 600;
  private readonly detailCacheTtlSeconds = 1800;
  private readonly popularCacheTtlSeconds = 900;

  constructor(
    private readonly prismaService: PrismaService,
    private readonly redisService: RedisService,
    private readonly openLibraryBooksService: OpenLibraryBooksService,
  ) {}

  async searchBooks(query: SearchBooksQueryDto) {
    const normalizedQuery = query.q?.trim() ?? '';

    if (normalizedQuery.length === 0) {
      return this.getPopularBooks({ limit: query.limit });
    }

    const cacheKey = this.searchCacheKey(
      normalizedQuery,
      query.page,
      query.limit,
    );
    const cachedResponse = await this.readCache(cacheKey);

    if (cachedResponse != null) {
      return cachedResponse;
    }

    const localResponse = await this.searchLocalBooks(
      normalizedQuery,
      query.page,
      query.limit,
    );

    try {
      const externalResponse = await this.openLibraryBooksService.searchBooks(
        normalizedQuery,
        query.page,
        query.limit,
      );

      if (externalResponse.items.length > 0) {
        const persistedExternalItems = await this.persistExternalBooks(
          externalResponse.items,
        );
        const response = this.mergePageResponses({
          primary: localResponse,
          secondary: this.createPageResponse({
            items: persistedExternalItems,
            page: query.page,
            limit: query.limit,
            total: externalResponse.total,
          }),
          limit: query.limit,
        });

        await this.writeCache(cacheKey, response, this.searchCacheTtlSeconds);

        return response;
      }
    } catch {
      // Fall back to the local catalog when the external provider is unavailable.
    }

    await this.writeCache(cacheKey, localResponse, this.searchCacheTtlSeconds);

    return localResponse;
  }

  async getPopularBooks(query: ListBooksQueryDto) {
    const cacheKey = this.popularCacheKey(query.limit);
    const cachedResponse = await this.readCache(cacheKey);

    if (cachedResponse != null) {
      return cachedResponse;
    }

    const localItems = await this.prismaService.book.findMany({
      take: query.limit,
      orderBy: [{ hasChapters: 'desc' }, { updatedAt: 'desc' }],
      select: bookListSelect,
    });

    if (localItems.length >= query.limit) {
      const response = this.createPageResponse({
        items: localItems,
        page: 1,
        limit: query.limit,
        total: localItems.length,
      });

      await this.writeCache(cacheKey, response, this.popularCacheTtlSeconds);

      return response;
    }

    try {
      const trendingBooks = await this.openLibraryBooksService.getTrendingBooks(
        query.limit,
      );

      if (trendingBooks.length > 0) {
        const items = await this.persistExternalBooks(trendingBooks);
        const response = this.mergePageResponses({
          primary: this.createPageResponse({
            items: localItems,
            page: 1,
            limit: query.limit,
            total: localItems.length,
          }),
          secondary: this.createPageResponse({
            items,
            page: 1,
            limit: query.limit,
            total: items.length,
          }),
          limit: query.limit,
        });

        await this.writeCache(cacheKey, response, this.popularCacheTtlSeconds);

        return response;
      }
    } catch {
      // If the external feed is unavailable, return whatever is already local.
    }

    const fallbackResponse = this.createPageResponse({
      items: localItems,
      page: 1,
      limit: query.limit,
      total: localItems.length,
    });

    await this.writeCache(
      cacheKey,
      fallbackResponse,
      this.popularCacheTtlSeconds,
    );

    return fallbackResponse;
  }

  async getBookDetail(bookId: string) {
    const cacheKey = this.detailCacheKey(bookId);
    const cachedResponse = await this.readCache(cacheKey);

    if (cachedResponse != null) {
      return cachedResponse;
    }

    let book = await this.findBookDetailRecord(bookId);

    if (!book) {
      throw new NotFoundException('Book could not be found.');
    }

    if (
      book.metadataSource === BookMetadataSource.OPEN_LIBRARY &&
      book.metadataKey != null &&
      this.needsRemoteHydration(book)
    ) {
      try {
        const remoteMetadata = await this.openLibraryBooksService.getWorkDetail(
          book.metadataKey,
        );

        await this.prismaService.book.update({
          where: { id: bookId },
          data: {
            title:
              remoteMetadata.title.length > 0
                ? remoteMetadata.title
                : book.title,
            coverUrl: remoteMetadata.coverUrl ?? book.coverUrl,
            description: remoteMetadata.description ?? book.description,
            publishedYear: remoteMetadata.publishedYear ?? book.publishedYear,
          },
        });

        book = await this.findBookDetailRecord(bookId);
      } catch {
        // Non-critical enrichment — keep serving the locally persisted record.
      }
    }

    if (!book) {
      throw new NotFoundException('Book could not be found.');
    }

    const response = this.mapBookDetail(book);
    await this.writeCache(cacheKey, response, this.detailCacheTtlSeconds);

    return response;
  }

  private async searchLocalBooks(query: string, page: number, limit: number) {
    const where: Prisma.BookWhereInput = {
      OR: [
        {
          title: {
            contains: query,
            mode: 'insensitive',
          },
        },
        {
          author: {
            contains: query,
            mode: 'insensitive',
          },
        },
      ],
    };

    const [total, items] = await this.prismaService.$transaction([
      this.prismaService.book.count({ where }),
      this.prismaService.book.findMany({
        where,
        skip: (page - 1) * limit,
        take: limit,
        orderBy: [{ hasChapters: 'desc' }, { title: 'asc' }],
        select: bookListSelect,
      }),
    ]);

    return this.createPageResponse({ items, page, limit, total });
  }

  private async persistExternalBooks(books: ExternalBookMetadata[]) {
    const deduplicatedBooks = Array.from(
      new Map(
        books.map((book) => [
          `${BookMetadataSource.OPEN_LIBRARY}:${book.metadataKey}`,
          book,
        ]),
      ).values(),
    );

    return Promise.all(
      deduplicatedBooks.map((book) =>
        this.prismaService.book.upsert({
          where: {
            metadataSource_metadataKey: {
              metadataSource: BookMetadataSource.OPEN_LIBRARY,
              metadataKey: book.metadataKey,
            },
          },
          update: {
            title: book.title,
            author: book.author,
            coverUrl: book.coverUrl,
            description: book.description,
            publishedYear: book.publishedYear,
          },
          create: {
            title: book.title,
            author: book.author,
            coverUrl: book.coverUrl,
            description: book.description,
            publishedYear: book.publishedYear,
            metadataSource: BookMetadataSource.OPEN_LIBRARY,
            metadataKey: book.metadataKey,
          },
          select: bookListSelect,
        }),
      ),
    );
  }

  private async findBookDetailRecord(bookId: string) {
    return this.prismaService.book.findUnique({
      where: { id: bookId },
      select: bookDetailSelect,
    });
  }

  private needsRemoteHydration(book: BookDetailRecord) {
    return (
      book.description == null ||
      book.description.trim().length === 0 ||
      book.coverUrl == null ||
      book.publishedYear == null
    );
  }

  private createPageResponse({
    items,
    page,
    limit,
    total,
  }: {
    items: BookListItem[];
    page: number;
    limit: number;
    total: number;
  }): BooksPageResponse {
    return {
      items: items.map((item) => this.mapBookListItem(item)),
      page,
      limit,
      total,
      hasMore: page * limit < total,
      nextPage: page * limit < total ? page + 1 : null,
    };
  }

  private mergePageResponses({
    primary,
    secondary,
    limit,
  }: {
    primary: BooksPageResponse;
    secondary: BooksPageResponse;
    limit: number;
  }): BooksPageResponse {
    const mergedItems = Array.from(
      new Map(
        [...primary.items, ...secondary.items].map((item) => [
          this.bookIdentityKey(item.title, item.author),
          item,
        ]),
      ).values(),
    ).slice(0, limit);

    const total = primary.total + secondary.total;

    return {
      items: mergedItems,
      page: primary.page,
      limit,
      total,
      hasMore: total > limit,
      nextPage: total > limit ? primary.page + 1 : null,
    };
  }

  private mapBookListItem(item: BookListItem) {
    return {
      id: item.id,
      title: item.title,
      author: item.author,
      coverUrl: item.coverUrl,
      hasChapters: item.hasChapters,
      publishedYear: item.publishedYear,
    };
  }

  private bookIdentityKey(title: string, author: string) {
    return `${title.trim().toLowerCase()}::${author.trim().toLowerCase()}`;
  }

  private mapBookDetail(book: BookDetailRecord) {
    const chapters = book.chapters.map((chapter) => ({
      id: chapter.id,
      number: chapter.number,
      title: chapter.title,
      pageStart: chapter.pageStart,
      pageEnd: chapter.pageEnd,
    }));

    return {
      ...this.mapBookListItem(book),
      description: book.description,
      chapters,
      journey: {
        mode: chapters.length > 0 ? 'chapter' : 'book',
        nodes:
          chapters.length > 0
            ? chapters.map((chapter) => this.mapChapterNode(chapter))
            : [
                {
                  id: `book-node:${book.id}`,
                  type: 'book',
                  title: book.title,
                  subtitle:
                    'Chapter data has not been added yet, so this journey begins as a single book-level reflection node.',
                  chapterId: null,
                  number: null,
                  pageStart: null,
                  pageEnd: null,
                },
              ],
      },
    };
  }

  private mapChapterNode(
    chapter: Pick<Chapter, 'id' | 'number' | 'title' | 'pageStart' | 'pageEnd'>,
  ) {
    return {
      id: chapter.id,
      type: 'chapter',
      title: chapter.title,
      subtitle: `Chapter ${chapter.number}`,
      chapterId: chapter.id,
      number: chapter.number,
      pageStart: chapter.pageStart,
      pageEnd: chapter.pageEnd,
    };
  }

  private searchCacheKey(query: string, page: number, limit: number) {
    return `books:search:${query.toLowerCase()}:page:${page}:limit:${limit}`;
  }

  private popularCacheKey(limit: number) {
    return `books:popular:limit:${limit}`;
  }

  private detailCacheKey(bookId: string) {
    return `books:detail:${bookId}`;
  }

  private async readCache(key: string) {
    try {
      const cachedValue = await this.redisService.client.get(key);

      if (!cachedValue) {
        return null;
      }

      return JSON.parse(cachedValue) as Record<string, unknown>;
    } catch {
      return null;
    }
  }

  private async writeCache(key: string, value: unknown, ttlSeconds: number) {
    try {
      await this.redisService.client.set(
        key,
        JSON.stringify(value),
        'EX',
        ttlSeconds,
      );
    } catch {
      // Cache write failures should never block a core read path.
    }
  }
}
