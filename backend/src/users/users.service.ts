import { Injectable, NotFoundException } from '@nestjs/common';
import { AuthProvider } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { OAuthProfile } from './oauth-profile.interface';

@Injectable()
export class UsersService {
  constructor(private readonly prismaService: PrismaService) {}

  async findById(id: string) {
    return this.prismaService.user.findUnique({
      where: { id },
      select: {
        id: true,
        email: true,
        name: true,
        avatarUrl: true,
        createdAt: true,
        updatedAt: true,
      },
    });
  }

  async findRequiredById(id: string) {
    const user = await this.findById(id);

    if (!user) {
      throw new NotFoundException('User could not be found.');
    }

    return user;
  }

  async findOAuthIdentity(provider: AuthProvider, providerUserId: string) {
    return this.prismaService.oAuthIdentity.findUnique({
      where: {
        provider_providerUserId: {
          provider,
          providerUserId,
        },
      },
      include: {
        user: true,
      },
    });
  }

  async syncFromOAuthProfile(profile: OAuthProfile) {
    const existingIdentity = await this.findOAuthIdentity(
      profile.provider,
      profile.providerUserId,
    );

    if (existingIdentity) {
      return this.prismaService.user.update({
        where: { id: existingIdentity.userId },
        data: {
          name: profile.displayName,
          avatarUrl: profile.avatarUrl,
        },
        select: {
          id: true,
          email: true,
          name: true,
          avatarUrl: true,
          createdAt: true,
          updatedAt: true,
        },
      });
    }

    return this.prismaService.$transaction(async (tx) => {
      let user = profile.emailVerified
        ? await tx.user.findUnique({
            where: { email: profile.email },
          })
        : null;

      if (!user) {
        user = await tx.user.create({
          data: {
            email: profile.email,
            name: profile.displayName,
            avatarUrl: profile.avatarUrl,
          },
        });
      } else {
        user = await tx.user.update({
          where: { id: user.id },
          data: {
            name: profile.displayName,
            avatarUrl: profile.avatarUrl,
          },
        });
      }

      await tx.oAuthIdentity.create({
        data: {
          userId: user.id,
          provider: profile.provider,
          providerUserId: profile.providerUserId,
          email: profile.email,
        },
      });

      return {
        id: user.id,
        email: user.email,
        name: user.name,
        avatarUrl: user.avatarUrl,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
      };
    });
  }
}
