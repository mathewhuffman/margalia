import { AuthProvider } from '@prisma/client';

export interface OAuthProfile {
  provider: AuthProvider;
  providerUserId: string;
  email: string;
  emailVerified: boolean;
  displayName: string;
  avatarUrl?: string;
}
