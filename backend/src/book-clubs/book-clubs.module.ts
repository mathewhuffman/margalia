import { Module } from '@nestjs/common';
import { BookClubsController } from './book-clubs.controller';
import { BookClubsService } from './book-clubs.service';

@Module({
  controllers: [BookClubsController],
  providers: [BookClubsService],
  exports: [BookClubsService],
})
export class BookClubsModule {}
