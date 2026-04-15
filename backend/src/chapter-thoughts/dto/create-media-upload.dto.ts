import { IsEnum, IsNotEmpty, IsString, MaxLength } from 'class-validator';
import { ThoughtMediaType } from '@prisma/client';

export class CreateMediaUploadDto {
  @IsEnum(ThoughtMediaType)
  mediaType!: ThoughtMediaType;

  @IsString()
  @IsNotEmpty()
  @MaxLength(255)
  fileName!: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(255)
  contentType!: string;
}
