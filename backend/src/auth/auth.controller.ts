import {
  Body,
  Controller,
  Post,
  Req,
  Res,
  UnauthorizedException,
} from '@nestjs/common';
import { SessionPlatform } from '@prisma/client';
import type { Request, Response } from 'express';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Public } from '../common/decorators/public.decorator';
import { AuthService } from './auth.service';
import { RefreshSessionDto } from './dto/refresh-session.dto';
import type { JwtAuthenticatedUser } from './jwt-authenticated-user.interface';
import { OAuthExchangeDto } from './dto/oauth-exchange.dto';

const REFRESH_COOKIE_NAME = 'margalia_refresh_token';

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('oauth/exchange')
  @Public()
  async exchangeOAuthToken(
    @Body() dto: OAuthExchangeDto,
    @Req() request: Request,
    @Res({ passthrough: true }) response: Response,
  ) {
    const userAgentHeader = request.headers['user-agent'];

    const session = await this.authService.exchangeOAuthToken(dto, {
      platform: dto.platform ?? this.inferPlatform(request),
      userAgent:
        typeof userAgentHeader === 'string' ? userAgentHeader : undefined,
      ipAddress: request.ip,
    });

    this.setRefreshCookie(
      response,
      session.refreshToken,
      session.refreshTokenExpiresIn,
    );

    return {
      accessToken: session.accessToken,
      expiresIn: session.accessTokenExpiresIn,
      refreshToken: dto.returnRefreshToken ? session.refreshToken : undefined,
      refreshTokenExpiresIn: dto.returnRefreshToken
        ? session.refreshTokenExpiresIn
        : undefined,
      user: session.user,
    };
  }

  @Post('refresh')
  @Public()
  async refreshSession(
    @Body() dto: RefreshSessionDto,
    @Req() request: Request,
    @Res({ passthrough: true }) response: Response,
  ) {
    const requestCookies = request.cookies as
      | Record<string, string>
      | undefined;
    const refreshToken =
      dto.refreshToken ?? requestCookies?.[REFRESH_COOKIE_NAME];

    if (!refreshToken) {
      throw new UnauthorizedException('Refresh token is required.');
    }

    const session = await this.authService.refreshSession(refreshToken);
    this.setRefreshCookie(
      response,
      session.refreshToken,
      session.refreshTokenExpiresIn,
    );

    return {
      accessToken: session.accessToken,
      expiresIn: session.accessTokenExpiresIn,
      refreshToken: dto.returnRefreshToken ? session.refreshToken : undefined,
      refreshTokenExpiresIn: dto.returnRefreshToken
        ? session.refreshTokenExpiresIn
        : undefined,
      user: session.user,
    };
  }

  @Post('logout')
  async logout(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Res({ passthrough: true }) response: Response,
  ) {
    response.clearCookie(REFRESH_COOKIE_NAME, {
      httpOnly: true,
      path: '/api/auth',
      sameSite: 'lax',
    });

    return this.authService.logout(user.sessionId);
  }

  private inferPlatform(request: Request) {
    const userAgentHeader = request.headers['user-agent'];
    const userAgent =
      typeof userAgentHeader === 'string' ? userAgentHeader.toLowerCase() : '';

    if (userAgent.includes('iphone') || userAgent.includes('ipad')) {
      return SessionPlatform.IOS;
    }

    if (userAgent.includes('android')) {
      return SessionPlatform.ANDROID;
    }

    return SessionPlatform.WEB;
  }

  private setRefreshCookie(
    response: Response,
    refreshToken: string,
    maxAgeSeconds: number,
  ) {
    response.cookie(REFRESH_COOKIE_NAME, refreshToken, {
      httpOnly: true,
      sameSite: 'lax',
      secure: process.env.NODE_ENV === 'production',
      path: '/api/auth',
      maxAge: maxAgeSeconds * 1000,
    });
  }
}
