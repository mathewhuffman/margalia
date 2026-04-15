import { Module } from '@nestjs/common';
import { BooksController } from './books.controller';
import { BooksService } from './books.service';
import { OpenLibraryBooksService } from './open-library-books.service';

@Module({
  controllers: [BooksController],
  providers: [BooksService, OpenLibraryBooksService],
})
export class BooksModule {}
