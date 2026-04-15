import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { BookClubMemberRole, Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { RedisService } from '../redis/redis.service';
import { AssignBookClubBookDto } from './dto/assign-book-club-book.dto';
import { CreateBookClubDto } from './dto/create-book-club.dto';

const clubBookSelect = {
  id: true,
  title: true,
  author: true,
  coverUrl: true,
  hasChapters: true,
  publishedYear: true,
} satisfies Prisma.BookSelect;

const clubContextSelect = {
  id: true,
  name: true,
  ownerId: true,
  activeBookId: true,
  createdAt: true,
  updatedAt: true,
  activeBook: {
    select: clubBookSelect,
  },
  members: {
    orderBy: [{ role: 'asc' }, { createdAt: 'asc' }],
    select: {
      id: true,
      role: true,
      createdAt: true,
      userId: true,
      user: {
        select: {
          id: true,
          name: true,
          avatarUrl: true,
        },
      },
    },
  },
  _count: {
    select: {
      members: true,
    },
  },
} satisfies Prisma.BookClubSelect;

type ClubContextRecord = Prisma.BookClubGetPayload<{
  select: typeof clubContextSelect;
}>;

@Injectable()
export class BookClubsService {
  private readonly membershipCacheTtlSeconds = 900;

  constructor(
    private readonly prismaService: PrismaService,
    private readonly redisService: RedisService,
  ) {}

  async createClub(userId: string, dto: CreateBookClubDto) {
    const clubName = dto.name.trim();

    if (clubName.length == 0) {
      throw new BadRequestException('Club name is required.');
    }

    const club = await this.prismaService.bookClub.create({
      data: {
        name: clubName,
        ownerId: userId,
        members: {
          create: {
            userId,
            role: BookClubMemberRole.OWNER,
          },
        },
      },
      select: clubContextSelect,
    });

    await this.invalidateMemberClubIdsCache(userId);

    return this.mapClubContext(club, userId);
  }

  async joinClub(userId: string, clubId: string) {
    await this.assertClubExists(clubId);

    const existingMembership =
      await this.prismaService.bookClubMember.findUnique({
        where: {
          clubId_userId: {
            clubId,
            userId,
          },
        },
        select: {
          id: true,
        },
      });

    if (existingMembership) {
      throw new ConflictException('You are already a member of this club.');
    }

    await this.prismaService.bookClubMember.create({
      data: {
        clubId,
        userId,
        role: BookClubMemberRole.MEMBER,
      },
    });

    await this.invalidateMemberClubIdsCache(userId);

    return this.getClubContext(userId, clubId);
  }

  async assignBook(userId: string, clubId: string, dto: AssignBookClubBookDto) {
    const membership = await this.requireMembership(clubId, userId);

    if (membership.role !== BookClubMemberRole.OWNER) {
      throw new ForbiddenException(
        'Only the club owner can assign the club book.',
      );
    }

    const bookId = dto.bookId.trim();

    if (bookId.length == 0) {
      throw new BadRequestException('A book id is required.');
    }

    await this.assertBookExists(bookId);

    await this.prismaService.bookClub.update({
      where: { id: clubId },
      data: {
        activeBookId: bookId,
      },
    });

    return this.getClubContext(userId, clubId);
  }

  async getClubContext(userId: string, clubId: string) {
    await this.requireMembership(clubId, userId);

    const club = await this.prismaService.bookClub.findUnique({
      where: { id: clubId },
      select: clubContextSelect,
    });

    if (!club) {
      throw new NotFoundException('Book club could not be found.');
    }

    return this.mapClubContext(club, userId);
  }

  async getMemberClubIds(userId: string) {
    const cachedClubIds = await this.readMemberClubIdsCache(userId);

    if (cachedClubIds != null) {
      return cachedClubIds;
    }

    const memberships = await this.prismaService.bookClubMember.findMany({
      where: { userId },
      select: {
        clubId: true,
      },
      orderBy: {
        createdAt: 'asc',
      },
    });

    const clubIds = memberships.map((membership) => membership.clubId);
    await this.writeMemberClubIdsCache(userId, clubIds);

    return clubIds;
  }

  async assertCanShareToClubs(
    userId: string,
    bookId: string,
    clubIds: string[],
  ) {
    if (clubIds.length == 0) {
      return;
    }

    const targetClubIds = [
      ...new Set(clubIds.map((entry) => entry.trim())),
    ].filter((entry) => entry.length > 0);

    const memberships = await this.prismaService.bookClubMember.findMany({
      where: {
        userId,
        clubId: {
          in: targetClubIds,
        },
      },
      select: {
        clubId: true,
        club: {
          select: {
            name: true,
            activeBookId: true,
          },
        },
      },
    });

    const membershipByClubId = new Map(
      memberships.map((membership) => [membership.clubId, membership]),
    );

    const missingMembershipIds = targetClubIds.filter(
      (clubId) => !membershipByClubId.has(clubId),
    );

    if (missingMembershipIds.length > 0) {
      throw new ForbiddenException(
        `You can only share club thoughts into clubs you belong to. Missing memberships: ${missingMembershipIds.join(', ')}.`,
      );
    }

    const mismatchedBookClub = memberships.find(
      (membership) => membership.club.activeBookId !== bookId,
    );

    if (mismatchedBookClub) {
      throw new BadRequestException(
        `Club thoughts must target clubs whose assigned book matches this thought. "${mismatchedBookClub.club.name}" is currently reading a different book.`,
      );
    }
  }

  private mapClubContext(club: ClubContextRecord, userId: string) {
    const viewerMembership = club.members.find(
      (member) => member.userId == userId,
    );

    return {
      id: club.id,
      name: club.name,
      ownerId: club.ownerId,
      activeBookId: club.activeBookId,
      activeBook: club.activeBook,
      createdAt: club.createdAt,
      updatedAt: club.updatedAt,
      viewerRole: viewerMembership?.role ?? null,
      memberCount: club._count.members,
      members: club.members.map((member) => ({
        id: member.id,
        role: member.role,
        joinedAt: member.createdAt,
        user: member.user,
      })),
    };
  }

  private async requireMembership(clubId: string, userId: string) {
    const membership = await this.prismaService.bookClubMember.findUnique({
      where: {
        clubId_userId: {
          clubId,
          userId,
        },
      },
      select: {
        role: true,
      },
    });

    if (!membership) {
      const club = await this.prismaService.bookClub.findUnique({
        where: { id: clubId },
        select: { id: true },
      });

      if (!club) {
        throw new NotFoundException('Book club could not be found.');
      }

      throw new ForbiddenException(
        'You need to join this club before you can access its reading context.',
      );
    }

    return membership;
  }

  private async assertClubExists(clubId: string) {
    const club = await this.prismaService.bookClub.findUnique({
      where: { id: clubId },
      select: { id: true },
    });

    if (!club) {
      throw new NotFoundException('Book club could not be found.');
    }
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

  private memberClubIdsCacheKey(userId: string) {
    return `book-clubs:memberships:${userId}`;
  }

  private async readMemberClubIdsCache(userId: string) {
    try {
      const cachedValue = await this.redisService.client.get(
        this.memberClubIdsCacheKey(userId),
      );

      if (!cachedValue) {
        return null;
      }

      const parsed = JSON.parse(cachedValue) as unknown;

      if (!Array.isArray(parsed)) {
        return null;
      }

      return parsed.filter(
        (entry): entry is string => typeof entry === 'string',
      );
    } catch {
      return null;
    }
  }

  private async writeMemberClubIdsCache(userId: string, clubIds: string[]) {
    try {
      await this.redisService.client.set(
        this.memberClubIdsCacheKey(userId),
        JSON.stringify(clubIds),
        'EX',
        this.membershipCacheTtlSeconds,
      );
    } catch {
      // Membership cache writes should never block the main club flow.
    }
  }

  private async invalidateMemberClubIdsCache(userId: string) {
    try {
      await this.redisService.client.del(this.memberClubIdsCacheKey(userId));
    } catch {
      // Cache invalidation failure should not block a successful membership change.
    }
  }
}
