import { IsEnum, IsInt, IsOptional, Max, Min } from 'class-validator';
import { UserBookStatus } from '@prisma/client';

export class ListUserBooksQueryDto {
  @IsOptional()
  @IsEnum(UserBookStatus)
  status?: UserBookStatus;

  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(50)
  limit = 20;

  @IsOptional()
  @IsInt()
  @Min(1)
  page = 1;
}
