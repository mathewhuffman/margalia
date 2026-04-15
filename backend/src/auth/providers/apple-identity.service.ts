import { Injectable, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AuthProvider } from '@prisma/client';
import { createRemoteJWKSet, jwtVerify } from 'jose';
import { OAuthProfile } from '../../users/oauth-profile.interface';
import { UsersService } from '../../users/users.service';

interface AppleTokenClaims {
  sub: string;
  email?: string;
  email_verified?: boolean | 'true' | 'false';
}

const appleJwks = createRemoteJWKSet(
  new URL('https://appleid.apple.com/auth/keys'),
);

@Injectable()
export class AppleIdentityService {
  constructor(
    private readonly configService: ConfigService,
    private readonly usersService: UsersService,
  ) {}

  async verifyIdToken(
    idToken: string,
    displayName?: string,
    avatarUrl?: string,
  ): Promise<OAuthProfile> {
    const audiences = this.appleAudiences;

    if (audiences.length == 0) {
      throw new UnauthorizedException(
        'APPLE_CLIENT_ID or APPLE_SERVICE_ID must be configured for this environment.',
      );
    }

    const verification = await jwtVerify<AppleTokenClaims>(idToken, appleJwks, {
      issuer: 'https://appleid.apple.com',
      audience: audiences,
    });
    const claims = verification.payload;

    if (!claims.sub) {
      throw new UnauthorizedException('Apple identity payload is incomplete.');
    }

    const existingIdentity = await this.usersService.findOAuthIdentity(
      AuthProvider.APPLE,
      claims.sub,
    );
    const email = claims.email ?? existingIdentity?.user.email;

    if (!email) {
      throw new UnauthorizedException(
        'Apple did not return an email for this account. Remove the app from your Apple ID connected apps and try again.',
      );
    }

    return {
      provider: AuthProvider.APPLE,
      providerUserId: claims.sub,
      email,
      emailVerified:
        claims.email != null &&
        (claims.email_verified === true || claims.email_verified === 'true'),
      displayName: displayName ?? email.split('@')[0] ?? 'Reader',
      avatarUrl,
    };
  }

  private get appleAudiences() {
    const configuredAudiences = [
      ...this.configService.get<string[]>('auth.appleAllowedClientIds', []),
      this.configService.get<string>('auth.appleClientId', ''),
      this.configService.get<string>('auth.appleServiceId', ''),
    ]
      .map((audience) => audience.trim())
      .filter((audience) => audience.length > 0);

    return [...new Set(configuredAudiences)];
  }
}
