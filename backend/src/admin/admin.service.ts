import { Injectable, NotFoundException } from '@nestjs/common';
import { BookMetadataSource, type Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { RedisService } from '../redis/redis.service';
import { CreateBookDto } from './dto/create-book.dto';
import { UpdateBookDto } from './dto/update-book.dto';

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
  createdAt: true,
  updatedAt: true,
  chapters: {
    orderBy: { number: 'asc' as const },
    select: {
      id: true,
      number: true,
      title: true,
      pageStart: true,
      pageEnd: true,
    },
  },
} satisfies Prisma.BookSelect;

@Injectable()
export class AdminService {
  constructor(
    private readonly prismaService: PrismaService,
    private readonly redisService: RedisService,
  ) {}

  async createBook(dto: CreateBookDto) {
    const chapters =
      dto.chapters ??
      (dto.chapterCount != null
        ? Array.from({ length: dto.chapterCount }, (_, i) => ({
            number: i + 1,
            title: `Chapter ${i + 1}`,
            pageStart: undefined,
            pageEnd: undefined,
          }))
        : []);
    const hasChapters = dto.hasChapters ?? chapters.length > 0;

    const book = await this.prismaService.book.create({
      data: {
        title: dto.title,
        author: dto.author,
        coverUrl: dto.coverUrl,
        description: dto.description,
        publishedYear: dto.publishedYear,
        hasChapters,
        metadataSource: BookMetadataSource.MANUAL,
        chapters: {
          create: chapters.map((ch) => ({
            number: ch.number,
            title: ch.title,
            pageStart: ch.pageStart,
            pageEnd: ch.pageEnd,
          })),
        },
      },
      select: bookDetailSelect,
    });

    await this.invalidateBookCaches();

    return book;
  }

  async updateBook(bookId: string, dto: UpdateBookDto) {
    const existing = await this.prismaService.book.findUnique({
      where: { id: bookId },
      select: { id: true },
    });

    if (!existing) {
      throw new NotFoundException('Book could not be found.');
    }

    const chapters = dto.chapters;
    const hasChaptersUpdate =
      dto.hasChapters ?? (chapters != null ? chapters.length > 0 : undefined);

    const book = await this.prismaService.$transaction(async (tx) => {
      if (chapters != null) {
        await tx.chapter.deleteMany({ where: { bookId } });
        await tx.chapter.createMany({
          data: chapters.map((ch) => ({
            bookId,
            number: ch.number,
            title: ch.title,
            pageStart: ch.pageStart,
            pageEnd: ch.pageEnd,
          })),
        });
      }

      return tx.book.update({
        where: { id: bookId },
        data: {
          ...(dto.title !== undefined && { title: dto.title }),
          ...(dto.author !== undefined && { author: dto.author }),
          ...(dto.coverUrl !== undefined && { coverUrl: dto.coverUrl }),
          ...(dto.description !== undefined && {
            description: dto.description,
          }),
          ...(dto.publishedYear !== undefined && {
            publishedYear: dto.publishedYear,
          }),
          ...(hasChaptersUpdate !== undefined && {
            hasChapters: hasChaptersUpdate,
          }),
        },
        select: bookDetailSelect,
      });
    });

    await this.invalidateBookCaches();

    return book;
  }

  async deleteBook(bookId: string) {
    const existing = await this.prismaService.book.findUnique({
      where: { id: bookId },
      select: { id: true },
    });

    if (!existing) {
      throw new NotFoundException('Book could not be found.');
    }

    await this.prismaService.book.delete({ where: { id: bookId } });
    await this.invalidateBookCaches();

    return { deleted: true };
  }

  async listBooks(page: number, limit: number) {
    const [total, items] = await this.prismaService.$transaction([
      this.prismaService.book.count(),
      this.prismaService.book.findMany({
        skip: (page - 1) * limit,
        take: limit,
        orderBy: { updatedAt: 'desc' },
        select: bookDetailSelect,
      }),
    ]);

    return {
      items,
      page,
      limit,
      total,
      hasMore: page * limit < total,
      nextPage: page * limit < total ? page + 1 : null,
    };
  }

  private async invalidateBookCaches() {
    try {
      const keys = await this.redisService.client.keys('books:*');
      if (keys.length > 0) {
        await this.redisService.client.del(...keys);
      }
    } catch {
      // Cache invalidation failure should not block admin operations.
    }
  }
}
