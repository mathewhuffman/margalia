import { Module } from '@nestjs/common';
import { BookClubsModule } from '../book-clubs/book-clubs.module';
import { LiveModule } from '../live/live.module';
import { PrismaModule } from '../prisma/prisma.module';
import { ChapterThoughtsController } from './chapter-thoughts.controller';
import { ChapterThoughtsService } from './chapter-thoughts.service';
import { ThoughtMediaStorageService } from './thought-media-storage.service';

@Module({
  imports: [PrismaModule, LiveModule, BookClubsModule],
  controllers: [ChapterThoughtsController],
  providers: [ChapterThoughtsService, ThoughtMediaStorageService],
})
export class ChapterThoughtsModule {}
