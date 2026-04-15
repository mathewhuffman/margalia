import { Injectable, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AuthProvider } from '@prisma/client';
import { OAuth2Client } from 'google-auth-library';
import { OAuthProfile } from '../../users/oauth-profile.interface';

@Injectable()
export class GoogleIdentityService {
  constructor(private readonly configService: ConfigService) {}

  async verifyIdToken(
    idToken: string,
    displayName?: string,
    avatarUrl?: string,
  ): Promise<OAuthProfile> {
    const clientId = this.configService.get<string>('auth.googleClientId');

    if (!clientId) {
      throw new UnauthorizedException(
        'GOOGLE_CLIENT_ID is not configured for this environment.',
      );
    }

    const googleClient = new OAuth2Client(clientId);
    const ticket = await googleClient.verifyIdToken({
      idToken,
      audience: clientId,
    });
    const payload = ticket.getPayload();

    if (!payload?.sub || !payload.email) {
      throw new UnauthorizedException('Google identity payload is incomplete.');
    }

    return {
      provider: AuthProvider.GOOGLE,
      providerUserId: payload.sub,
      email: payload.email,
      emailVerified: Boolean(payload.email_verified),
      displayName:
        displayName ?? payload.name ?? payload.email.split('@')[0] ?? 'Reader',
      avatarUrl: avatarUrl ?? payload.picture,
    };
  }
}
