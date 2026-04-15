import { Injectable, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { Socket } from 'socket.io';
import { PrismaService } from '../prisma/prisma.service';
import type { JwtAuthenticatedUser } from '../auth/jwt-authenticated-user.interface';

interface AccessTokenPayload {
  sub: string;
  sid: string;
  email: string;
}

@Injectable()
export class WsAuthService {
  constructor(
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
    private readonly prismaService: PrismaService,
  ) {}

  async authenticate(client: Socket): Promise<JwtAuthenticatedUser> {
    const authPayload = client.handshake.auth as { token?: string } | undefined;
    const authorizationHeader = client.handshake.headers.authorization;
    const bearerToken =
      authPayload?.token ??
      (typeof authorizationHeader === 'string'
        ? authorizationHeader.replace(/^Bearer\s+/i, '')
        : undefined);

    if (!bearerToken) {
      throw new UnauthorizedException('Socket token is required.');
    }

    try {
      const payload = await this.jwtService.verifyAsync<AccessTokenPayload>(
        bearerToken,
        {
          secret: this.configService.getOrThrow<string>(
            'auth.accessTokenSecret',
          ),
        },
      );

      const session = await this.prismaService.session.findUnique({
        where: { id: payload.sid },
        select: {
          id: true,
          userId: true,
          revokedAt: true,
          expiresAt: true,
          user: {
            select: {
              email: true,
            },
          },
        },
      });

      if (
        !session ||
        session.userId != payload.sub ||
        session.revokedAt ||
        session.expiresAt.getTime() <= Date.now()
      ) {
        throw new UnauthorizedException('Socket session is no longer active.');
      }

      return {
        userId: session.userId,
        sessionId: session.id,
        email: session.user.email,
      };
    } catch {
      throw new UnauthorizedException('Socket token is invalid.');
    }
  }
}
