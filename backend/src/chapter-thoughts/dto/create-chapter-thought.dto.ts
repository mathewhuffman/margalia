import { Type } from 'class-transformer';
import {
  IsArray,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';
import {
  ThoughtMediaType,
  ThoughtTagType,
  ThoughtVisibilityType,
} from '@prisma/client';

export class VisibilityTargetsDto {
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  userIds?: string[];

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  clubIds?: string[];
}

export class CreateThoughtMediaDto {
  @IsEnum(ThoughtMediaType)
  mediaType!: ThoughtMediaType;

  @IsString()
  @IsNotEmpty()
  storageKey!: string;

  @IsOptional()
  @IsString()
  @MaxLength(255)
  fileName?: string;

  @IsOptional()
  @IsString()
  @MaxLength(255)
  contentType?: string;
}

export class CreateThoughtHighlightDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(4000)
  text!: string;

  @IsOptional()
  @IsInt()
  @Min(0)
  startIndex?: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  endIndex?: number;
}

export class CreateThoughtTagDto {
  @IsEnum(ThoughtTagType)
  type!: ThoughtTagType;

  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  label!: string;
}

export class CreateChapterThoughtDto {
  @IsOptional()
  @IsString()
  chapterId?: string;

  @IsOptional()
  @IsInt()
  @Min(1)
  pageNumber?: number;

  @IsString()
  @IsNotEmpty()
  @MaxLength(4000)
  text!: string;

  @IsEnum(ThoughtVisibilityType)
  visibilityType: ThoughtVisibilityType = ThoughtVisibilityType.PRIVATE;

  @IsOptional()
  @ValidateNested()
  @Type(() => VisibilityTargetsDto)
  visibilityTargets?: VisibilityTargetsDto;

  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CreateThoughtMediaDto)
  media?: CreateThoughtMediaDto[];

  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CreateThoughtHighlightDto)
  highlights?: CreateThoughtHighlightDto[];

  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CreateThoughtTagDto)
  tags?: CreateThoughtTagDto[];
}
