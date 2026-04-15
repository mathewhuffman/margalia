import { AuthProvider, SessionPlatform } from '@prisma/client';
import {
  IsBoolean,
  IsEnum,
  IsOptional,
  IsString,
  IsUrl,
  MaxLength,
} from 'class-validator';

export class OAuthExchangeDto {
  @IsEnum(AuthProvider)
  provider!: AuthProvider;

  @IsString()
  idToken!: string;

  @IsOptional()
  @IsEnum(SessionPlatform)
  platform?: SessionPlatform;

  @IsOptional()
  @IsString()
  @MaxLength(120)
  displayName?: string;

  @IsOptional()
  @IsUrl()
  avatarUrl?: string;

  @IsOptional()
  @IsBoolean()
  returnRefreshToken?: boolean;
}
