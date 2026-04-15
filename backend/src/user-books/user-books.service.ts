import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { UserBookStatus, type Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { RedisService } from '../redis/redis.service';
import { StartJourneyDto } from './dto/start-journey.dto';
import { UpdateProgressDto } from './dto/update-progress.dto';
import { ListUserBooksQueryDto } from './dto/list-user-books-query.dto';

const userBookWithProgress = {
  id: true,
  status: true,
  createdAt: true,
  book: {
    select: {
      id: true,
      title: true,
      author: true,
      coverUrl: true,
      hasChapters: true,
      publishedYear: true,
    },
  },
  readingProgress: {
    select: {
      id: true,
      currentChapterId: true,
      currentPage: true,
      progressPercent: true,
      startedAt: true,
      lastReadAt: true,
      currentChapter: {
        select: {
          id: true,
          number: true,
          title: true,
        },
      },
    },
  },
} satisfies Prisma.UserBookSelect;

@Injectable()
export class UserBooksService {
  private readonly continueReadingCacheTtlSeconds = 300;

  constructor(
    private readonly prismaService: PrismaService,
    private readonly redisService: RedisService,
  ) {}

  async startJourney(userId: string, bookId: string, dto: StartJourneyDto) {
    const book = await this.prismaService.book.findUnique({
      where: { id: bookId },
      select: { id: true },
    });

    if (!book) {
      throw new NotFoundException('Book could not be found.');
    }

    const existing = await this.prismaService.userBook.findUnique({
      where: { userId_bookId: { userId, bookId } },
      select: { id: true },
    });

    if (existing) {
      throw new ConflictException('You have already started this book.');
    }

    const userBook = await this.prismaService.userBook.create({
      data: {
        userId,
        bookId,
        status: UserBookStatus.READING,
        readingProgress: {
          create: {
            userId,
            bookId,
            currentChapterId: dto.chapterId ?? null,
            progressPercent: 0,
          },
        },
      },
      select: userBookWithProgress,
    });

    await this.invalidateContinueReadingCache(userId);

    return this.mapUserBook(userBook);
  }

  async updateProgress(userId: string, bookId: string, dto: UpdateProgressDto) {
    const userBook = await this.prismaService.userBook.findUnique({
      where: { userId_bookId: { userId, bookId } },
      select: { id: true },
    });

    if (!userBook) {
      throw new NotFoundException(
        'You have not started this book yet. Start the journey first.',
      );
    }

    const updated = await this.prismaService.userBook.update({
      where: { id: userBook.id },
      data: {
        readingProgress: {
          update: {
            ...(dto.currentChapterId !== undefined && {
              currentChapterId: dto.currentChapterId,
            }),
            ...(dto.currentPage !== undefined && {
              currentPage: dto.currentPage,
            }),
            ...(dto.progressPercent !== undefined && {
              progressPercent: dto.progressPercent,
            }),
            lastReadAt: new Date(),
          },
        },
      },
      select: userBookWithProgress,
    });

    await this.invalidateContinueReadingCache(userId);

    return this.mapUserBook(updated);
  }

  async markCompleted(userId: string, bookId: string) {
    const userBook = await this.prismaService.userBook.findUnique({
      where: { userId_bookId: { userId, bookId } },
      select: { id: true },
    });

    if (!userBook) {
      throw new NotFoundException('You have not started this book yet.');
    }

    const updated = await this.prismaService.userBook.update({
      where: { id: userBook.id },
      data: {
        status: UserBookStatus.COMPLETED,
        readingProgress: {
          update: {
            progressPercent: 100,
            lastReadAt: new Date(),
          },
        },
      },
      select: userBookWithProgress,
    });

    await this.invalidateContinueReadingCache(userId);

    return this.mapUserBook(updated);
  }

  async getUserBooks(userId: string, query: ListUserBooksQueryDto) {
    const where: Prisma.UserBookWhereInput = {
      userId,
      ...(query.status != null && { status: query.status }),
    };

    const [total, items] = await this.prismaService.$transaction([
      this.prismaService.userBook.count({ where }),
      this.prismaService.userBook.findMany({
        where,
        skip: (query.page - 1) * query.limit,
        take: query.limit,
        orderBy: { updatedAt: 'desc' },
        select: userBookWithProgress,
      }),
    ]);

    return {
      items: items.map((item) => this.mapUserBook(item)),
      page: query.page,
      limit: query.limit,
      total,
      hasMore: query.page * query.limit < total,
      nextPage: query.page * query.limit < total ? query.page + 1 : null,
    };
  }

  async getContinueReading(userId: string, limit = 4) {
    const cacheKey = this.continueReadingCacheKey(userId);
    const cached = await this.readCache(cacheKey);

    if (cached != null) {
      return cached;
    }

    const items = await this.prismaService.userBook.findMany({
      where: {
        userId,
        status: UserBookStatus.READING,
      },
      take: limit,
      orderBy: {
        readingProgress: { lastReadAt: 'desc' },
      },
      select: userBookWithProgress,
    });

    const result = items.map((item) => this.mapUserBook(item));

    await this.writeCache(
      cacheKey,
      result,
      this.continueReadingCacheTtlSeconds,
    );

    return result;
  }

  async getBookProgress(userId: string, bookId: string) {
    const userBook = await this.prismaService.userBook.findUnique({
      where: { userId_bookId: { userId, bookId } },
      select: userBookWithProgress,
    });

    if (!userBook) {
      return null;
    }

    return this.mapUserBook(userBook);
  }

  private mapUserBook(
    userBook: Prisma.UserBookGetPayload<{
      select: typeof userBookWithProgress;
    }>,
  ) {
    const progress = userBook.readingProgress;

    return {
      id: userBook.id,
      status: userBook.status,
      startedAt: userBook.createdAt,
      book: userBook.book,
      progress: progress
        ? {
            currentChapterId: progress.currentChapterId,
            currentChapter: progress.currentChapter,
            currentPage: progress.currentPage,
            progressPercent: progress.progressPercent,
            startedAt: progress.startedAt,
            lastReadAt: progress.lastReadAt,
          }
        : null,
    };
  }

  private continueReadingCacheKey(userId: string) {
    return `user-books:continue:${userId}`;
  }

  private async invalidateContinueReadingCache(userId: string) {
    try {
      await this.redisService.client.del(this.continueReadingCacheKey(userId));
    } catch {
      // Cache invalidation failure should not block the main flow.
    }
  }

  private async readCache(key: string) {
    try {
      const cached = await this.redisService.client.get(key);

      if (!cached) {
        return null;
      }

      return JSON.parse(cached) as unknown;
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
