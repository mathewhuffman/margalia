import { Transform, Type, type TransformFnParams } from 'class-transformer';
import {
  IsBoolean,
  IsInt,
  IsOptional,
  IsString,
  Max,
  Min,
} from 'class-validator';

const toBoolean = ({ value }: TransformFnParams) => {
  if (typeof value === 'boolean') {
    return value;
  }

  if (typeof value === 'string') {
    return value.toLowerCase() == 'true';
  }

  return false;
};

export class ListChapterThoughtsQueryDto {
  @IsOptional()
  @IsString()
  chapterId?: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  page = 1;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(50)
  limit = 20;

  @IsOptional()
  @Transform(toBoolean)
  @IsBoolean()
  includeMedia = true;

  @IsOptional()
  @Transform(toBoolean)
  @IsBoolean()
  includeHighlights = true;

  @IsOptional()
  @Transform(toBoolean)
  @IsBoolean()
  includeTags = true;
}
