import { Injectable, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { SessionPlatform } from '@prisma/client';
import * as bcrypt from 'bcrypt';
import { JwtService } from '@nestjs/jwt';
import { OAuthExchangeDto } from './dto/oauth-exchange.dto';
import { UsersService } from '../users/users.service';
import { GoogleIdentityService } from './providers/google-identity.service';
import { AppleIdentityService } from './providers/apple-identity.service';
import { PrismaService } from '../prisma/prisma.service';

interface SessionContext {
  platform: SessionPlatform;
  userAgent?: string;
  ipAddress?: string;
}

interface RefreshTokenPayload {
  sub: string;
  sid: string;
  typ: 'refresh';
}

@Injectable()
export class AuthService {
  constructor(
    private readonly configService: ConfigService,
    private readonly jwtService: JwtService,
    private readonly usersService: UsersService,
    private readonly googleIdentityService: GoogleIdentityService,
    private readonly appleIdentityService: AppleIdentityService,
    private readonly prismaService: PrismaService,
  ) {}

  async exchangeOAuthToken(dto: OAuthExchangeDto, context: SessionContext) {
    const profile =
      dto.provider === 'GOOGLE'
        ? await this.googleIdentityService.verifyIdToken(
            dto.idToken,
            dto.displayName,
            dto.avatarUrl,
          )
        : await this.appleIdentityService.verifyIdToken(
            dto.idToken,
            dto.displayName,
            dto.avatarUrl,
          );
    const user = await this.usersService.syncFromOAuthProfile(profile);
    const session = await this.prismaService.session.create({
      data: {
        userId: user.id,
        refreshTokenHash: 'rotating',
        platform: context.platform,
        userAgent: context.userAgent,
        ipAddress: context.ipAddress,
        expiresAt: this.buildRefreshExpiryDate(),
      },
    });

    return this.rotateSessionTokens(session.id, {
      id: user.id,
      email: user.email,
      name: user.name,
      avatarUrl: user.avatarUrl,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    });
  }

  async refreshSession(refreshToken: string) {
    const payload = await this.verifyRefreshToken(refreshToken);
    const session = await this.prismaService.session.findUnique({
      where: { id: payload.sid },
      include: { user: true },
    });

    if (
      !session ||
      session.revokedAt ||
      session.expiresAt.getTime() <= Date.now()
    ) {
      throw new UnauthorizedException('Session is no longer active.');
    }

    const refreshTokenMatches = await bcrypt.compare(
      refreshToken,
      session.refreshTokenHash,
    );

    if (!refreshTokenMatches) {
      await this.prismaService.session.update({
        where: { id: session.id },
        data: {
          revokedAt: new Date(),
        },
      });

      throw new UnauthorizedException('Refresh token is invalid.');
    }

    return this.rotateSessionTokens(session.id, {
      id: session.user.id,
      email: session.user.email,
      name: session.user.name,
      avatarUrl: session.user.avatarUrl,
      createdAt: session.user.createdAt,
      updatedAt: session.user.updatedAt,
    });
  }

  async logout(sessionId: string) {
    await this.prismaService.session.updateMany({
      where: {
        id: sessionId,
        revokedAt: null,
      },
      data: {
        revokedAt: new Date(),
      },
    });

    return { success: true };
  }

  private async rotateSessionTokens(
    sessionId: string,
    user: {
      id: string;
      email: string;
      name: string;
      avatarUrl: string | null;
      createdAt: Date;
      updatedAt: Date;
    },
  ) {
    const accessToken = await this.jwtService.signAsync(
      {
        sub: user.id,
        sid: sessionId,
        email: user.email,
      },
      {
        secret: this.configService.getOrThrow<string>('auth.accessTokenSecret'),
        expiresIn: this.accessTokenTtlSeconds,
      },
    );
    const refreshToken = await this.jwtService.signAsync(
      {
        sub: user.id,
        sid: sessionId,
        typ: 'refresh',
      },
      {
        secret: this.configService.getOrThrow<string>(
          'auth.refreshTokenSecret',
        ),
        expiresIn: this.refreshTokenTtlSeconds,
      },
    );

    await this.prismaService.session.update({
      where: { id: sessionId },
      data: {
        refreshTokenHash: await bcrypt.hash(refreshToken, 10),
        expiresAt: this.buildRefreshExpiryDate(),
        lastUsedAt: new Date(),
      },
    });

    return {
      accessToken,
      accessTokenExpiresIn: this.accessTokenTtlSeconds,
      refreshToken,
      refreshTokenExpiresIn: this.refreshTokenTtlSeconds,
      user,
    };
  }

  private async verifyRefreshToken(refreshToken: string) {
    try {
      return await this.jwtService.verifyAsync<RefreshTokenPayload>(
        refreshToken,
        {
          secret: this.configService.getOrThrow<string>(
            'auth.refreshTokenSecret',
          ),
        },
      );
    } catch {
      throw new UnauthorizedException('Refresh token could not be verified.');
    }
  }

  private buildRefreshExpiryDate() {
    return new Date(Date.now() + this.refreshTokenTtlSeconds * 1000);
  }

  private get accessTokenTtlSeconds() {
    return this.configService.get<number>('auth.accessTokenTtlSeconds', 900);
  }

  private get refreshTokenTtlSeconds() {
    return this.configService.get<number>(
      'auth.refreshTokenTtlSeconds',
      2_592_000,
    );
  }
}
