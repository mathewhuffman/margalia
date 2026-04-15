import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  Prisma,
  ThoughtMediaType,
  ThoughtTagType,
  ThoughtVisibilityType,
} from '@prisma/client';
import { BookClubsService } from '../book-clubs/book-clubs.service';
import { LiveReadingGateway } from '../live/live-reading.gateway';
import { PrismaService } from '../prisma/prisma.service';
import { CreateChapterThoughtDto } from './dto/create-chapter-thought.dto';
import { CreateMediaUploadDto } from './dto/create-media-upload.dto';
import { ListChapterThoughtsQueryDto } from './dto/list-chapter-thoughts-query.dto';
import { ThoughtMediaStorageService } from './thought-media-storage.service';

const thoughtBaseSelect = {
  id: true,
  userId: true,
  bookId: true,
  chapterId: true,
  pageNumber: true,
  textContent: true,
  visibilityType: true,
  visibilityTargets: true,
  createdAt: true,
  user: {
    select: {
      id: true,
      name: true,
      avatarUrl: true,
    },
  },
  chapter: {
    select: {
      id: true,
      number: true,
      title: true,
    },
  },
  _count: {
    select: {
      media: true,
      highlights: true,
      tags: true,
    },
  },
} satisfies Prisma.ChapterThoughtSelect;

type ThoughtBaseRecord = Prisma.ChapterThoughtGetPayload<{
  select: typeof thoughtBaseSelect;
}>;

interface NormalizedVisibilityTargets {
  userIds: string[];
  clubIds: string[];
}

@Injectable()
export class ChapterThoughtsService {
  constructor(
    private readonly prismaService: PrismaService,
    private readonly bookClubsService: BookClubsService,
    private readonly thoughtMediaStorageService: ThoughtMediaStorageService,
    private readonly liveReadingGateway: LiveReadingGateway,
  ) {}

  async createMediaUpload(userId: string, dto: CreateMediaUploadDto) {
    return this.thoughtMediaStorageService.createUploadInstruction(userId, dto);
  }

  async createThought(
    userId: string,
    bookId: string,
    dto: CreateChapterThoughtDto,
  ) {
    await this.assertBookExists(bookId);
    await this.assertChapterBelongsToBook(bookId, dto.chapterId);

    const visibilityTargets = this.normalizeVisibilityTargets(
      dto.visibilityType,
      dto.visibilityTargets,
    );
    await this.bookClubsService.assertCanShareToClubs(
      userId,
      bookId,
      visibilityTargets.clubIds,
    );
    const visibilityTargetsJson: Prisma.InputJsonObject | null =
      visibilityTargets.userIds.length > 0 ||
      visibilityTargets.clubIds.length > 0
        ? {
            userIds: visibilityTargets.userIds,
            clubIds: visibilityTargets.clubIds,
          }
        : null;
    this.validateHighlights(dto.highlights ?? []);
    this.validateMediaOwnership(userId, dto.media ?? []);

    const createdThought = await this.prismaService.chapterThought.create({
      data: {
        userId,
        bookId,
        chapterId: dto.chapterId ?? null,
        pageNumber: dto.pageNumber ?? null,
        textContent: dto.text.trim(),
        visibilityType: dto.visibilityType,
        ...(visibilityTargetsJson != null && {
          visibilityTargets: visibilityTargetsJson,
        }),
        media: {
          create: (dto.media ?? []).map((media) => ({
            type: media.mediaType,
            storageKey: media.storageKey,
            contentType: media.contentType,
            originalFileName: media.fileName,
          })),
        },
        highlights: {
          create: (dto.highlights ?? []).map((highlight) => ({
            text: highlight.text.trim(),
            startIndex: highlight.startIndex,
            endIndex: highlight.endIndex,
          })),
        },
        tags: {
          create: this.deduplicateTags(dto.tags ?? []).map((tag) => ({
            type: tag.type,
            label: tag.label.trim(),
          })),
        },
      },
      select: { id: true },
    });

    const thought = await this.getThoughtById(createdThought.id, {
      includeMedia: true,
      includeHighlights: true,
    });

    this.liveReadingGateway.broadcastThoughtCreated({
      bookId,
      chapterId: dto.chapterId ?? null,
      thought,
    });

    return thought;
  }

  async listThoughts(
    userId: string,
    bookId: string,
    query: ListChapterThoughtsQueryDto,
  ) {
    await this.assertBookExists(bookId);
    await this.assertChapterBelongsToBook(bookId, query.chapterId);

    const where: Prisma.ChapterThoughtWhereInput = {
      bookId,
      ...(query.chapterId != null
        ? { chapterId: query.chapterId }
        : { chapterId: null }),
      OR: await this.visibilityAccessRules(userId),
    };

    const [total, items] = await this.prismaService.$transaction([
      this.prismaService.chapterThought.count({ where }),
      this.prismaService.chapterThought.findMany({
        where,
        skip: (query.page - 1) * query.limit,
        take: query.limit,
        orderBy: { createdAt: 'desc' },
        select: thoughtBaseSelect,
      }),
    ]);

    const thoughts = await this.attachRelations(items, {
      includeMedia: query.includeMedia,
      includeHighlights: query.includeHighlights,
      includeTags: query.includeTags,
    });

    return {
      items: thoughts,
      page: query.page,
      limit: query.limit,
      total,
      hasMore: query.page * query.limit < total,
      nextPage: query.page * query.limit < total ? query.page + 1 : null,
    };
  }

  private async getThoughtById(
    thoughtId: string,
    options: { includeMedia: boolean; includeHighlights: boolean },
  ) {
    const thought = await this.prismaService.chapterThought.findUnique({
      where: { id: thoughtId },
      select: thoughtBaseSelect,
    });

    if (!thought) {
      throw new NotFoundException('Thought could not be found.');
    }

    const [mapped] = await this.attachRelations([thought], {
      ...options,
      includeTags: true,
    });
    return mapped;
  }

  private async attachRelations(
    thoughts: ThoughtBaseRecord[],
    options: {
      includeMedia: boolean;
      includeHighlights: boolean;
      includeTags: boolean;
    },
  ) {
    if (thoughts.length == 0) {
      return [];
    }

    const thoughtIds = thoughts.map((thought) => thought.id);
    const mediaRows = options.includeMedia
      ? await this.prismaService.thoughtMedia.findMany({
          where: {
            thoughtId: { in: thoughtIds },
          },
          orderBy: { createdAt: 'asc' },
        })
      : [];
    const highlightRows = options.includeHighlights
      ? await this.prismaService.thoughtHighlight.findMany({
          where: {
            thoughtId: { in: thoughtIds },
          },
          orderBy: { createdAt: 'asc' },
        })
      : [];
    const tagRows = options.includeTags
      ? await this.prismaService.thoughtTag.findMany({
          where: {
            thoughtId: { in: thoughtIds },
          },
          orderBy: { createdAt: 'asc' },
        })
      : [];

    const mediaByThoughtId = new Map<string, typeof mediaRows>();
    mediaRows.forEach((media) => {
      const existing = mediaByThoughtId.get(media.thoughtId) ?? [];
      existing.push(media);
      mediaByThoughtId.set(media.thoughtId, existing);
    });

    const highlightsByThoughtId = new Map<string, typeof highlightRows>();
    highlightRows.forEach((highlight) => {
      const existing = highlightsByThoughtId.get(highlight.thoughtId) ?? [];
      existing.push(highlight);
      highlightsByThoughtId.set(highlight.thoughtId, existing);
    });

    const tagsByThoughtId = new Map<string, typeof tagRows>();
    tagRows.forEach((tag) => {
      const existing = tagsByThoughtId.get(tag.thoughtId) ?? [];
      existing.push(tag);
      tagsByThoughtId.set(tag.thoughtId, existing);
    });

    return Promise.all(
      thoughts.map(async (thought) => {
        const media = await Promise.all(
          (mediaByThoughtId.get(thought.id) ?? []).map(async (item) => ({
            id: item.id,
            type: item.type,
            fileName: item.originalFileName,
            contentType: item.contentType,
            storageKey: item.storageKey,
            url: await this.thoughtMediaStorageService.resolveReadUrl(
              item.storageKey,
            ),
          })),
        );
        const highlights = (highlightsByThoughtId.get(thought.id) ?? []).map(
          (item) => ({
            id: item.id,
            text: item.text,
            startIndex: item.startIndex,
            endIndex: item.endIndex,
          }),
        );

        const tags = (tagsByThoughtId.get(thought.id) ?? []).map((item) => ({
          id: item.id,
          type: item.type,
          label: item.label,
        }));

        return {
          id: thought.id,
          bookId: thought.bookId,
          chapterId: thought.chapterId,
          pageNumber: thought.pageNumber,
          text: thought.textContent,
          visibilityType: thought.visibilityType,
          visibilityTargets: this.parseVisibilityTargets(
            thought.visibilityTargets,
          ),
          createdAt: thought.createdAt,
          author: thought.user,
          chapter: thought.chapter,
          mediaCount: thought._count.media,
          highlightCount: thought._count.highlights,
          tagCount: thought._count.tags,
          media,
          highlights,
          tags,
        };
      }),
    );
  }

  private async visibilityAccessRules(
    userId: string,
  ): Promise<Prisma.ChapterThoughtWhereInput[]> {
    const memberClubIds = await this.bookClubsService.getMemberClubIds(userId);

    return [
      { userId },
      { visibilityType: ThoughtVisibilityType.PUBLIC },
      {
        visibilityType: ThoughtVisibilityType.SELECTED_FRIENDS,
        visibilityTargets: {
          path: ['userIds'],
          array_contains: [userId],
        },
      },
      ...memberClubIds.map((clubId) => ({
        visibilityType: ThoughtVisibilityType.BOOK_CLUBS,
        visibilityTargets: {
          path: ['clubIds'],
          array_contains: [clubId],
        },
      })),
    ];
  }

  private normalizeVisibilityTargets(
    visibilityType: ThoughtVisibilityType,
    value?: {
      userIds?: string[];
      clubIds?: string[];
    },
  ): NormalizedVisibilityTargets {
    const userIds = [
      ...new Set((value?.userIds ?? []).map((entry) => entry.trim())),
    ].filter((entry) => entry.length > 0);
    const clubIds = [
      ...new Set((value?.clubIds ?? []).map((entry) => entry.trim())),
    ].filter((entry) => entry.length > 0);

    if (
      visibilityType === ThoughtVisibilityType.SELECTED_FRIENDS &&
      userIds.length == 0
    ) {
      throw new BadRequestException(
        'Selected-friends visibility requires at least one target user id.',
      );
    }

    if (visibilityType === ThoughtVisibilityType.SELECTED_FRIENDS) {
      return { userIds, clubIds: [] };
    }

    if (
      visibilityType === ThoughtVisibilityType.BOOK_CLUBS &&
      clubIds.length == 0
    ) {
      throw new BadRequestException(
        'Book-club visibility requires at least one target club id.',
      );
    }

    if (visibilityType === ThoughtVisibilityType.BOOK_CLUBS) {
      return { userIds: [], clubIds };
    }

    return { userIds: [], clubIds: [] };
  }

  private parseVisibilityTargets(value: Prisma.JsonValue | null) {
    if (value == null || typeof value !== 'object' || Array.isArray(value)) {
      return { userIds: [], clubIds: [] };
    }

    const record = value as Record<string, unknown>;

    return {
      userIds: Array.isArray(record.userIds)
        ? record.userIds.filter(
            (entry): entry is string => typeof entry === 'string',
          )
        : [],
      clubIds: Array.isArray(record.clubIds)
        ? record.clubIds.filter(
            (entry): entry is string => typeof entry === 'string',
          )
        : [],
    };
  }

  private deduplicateTags(
    tags: Array<{ type: ThoughtTagType; label: string }>,
  ) {
    const seen = new Set<string>();
    return tags.filter((tag) => {
      const key = `${tag.type}:${tag.label.trim().toLowerCase()}`;
      if (seen.has(key)) {
        return false;
      }
      seen.add(key);
      return true;
    });
  }

  private validateHighlights(
    highlights: Array<{
      text: string;
      startIndex?: number;
      endIndex?: number;
    }>,
  ) {
    highlights.forEach((highlight, index) => {
      if (
        highlight.startIndex != null &&
        highlight.endIndex != null &&
        highlight.endIndex < highlight.startIndex
      ) {
        throw new BadRequestException(
          `Highlight ${index + 1} has an end index before its start index.`,
        );
      }
    });
  }

  private validateMediaOwnership(
    userId: string,
    media: Array<{ storageKey: string; mediaType: ThoughtMediaType }>,
  ) {
    media.forEach((item) => {
      if (!item.storageKey.startsWith(`thoughts/${userId}/`)) {
        throw new BadRequestException(
          'Media attachments must be uploaded with your own signed upload key first.',
        );
      }

      if (
        item.mediaType === ThoughtMediaType.IMAGE ||
        item.mediaType === ThoughtMediaType.VOICE
      ) {
        return;
      }

      throw new BadRequestException('Unsupported media attachment type.');
    });
  }

  private async assertBookExists(bookId: string) {
    const book = await this.prismaService.book.findUnique({
      where: { id: bookId },
      select: { id: true },
    });

    if (!book) {
      throw new NotFoundException('Book could not be found.');
    }
  }

  private async assertChapterBelongsToBook(
    bookId: string,
    chapterId: string | undefined,
  ) {
    if (chapterId == null) {
      return;
    }

    const chapter = await this.prismaService.chapter.findFirst({
      where: {
        id: chapterId,
        bookId,
      },
      select: { id: true },
    });

    if (!chapter) {
      throw new NotFoundException(
        'The selected chapter does not belong to this book.',
      );
    }
  }
}
