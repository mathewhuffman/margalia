import { IsOptional, IsString } from 'class-validator';

export class StartJourneyDto {
  @IsOptional()
  @IsString()
  chapterId?: string;
}
