import { Controller, Get, Param, Query } from '@nestjs/common';
import { BooksService } from './books.service';
import { ListBooksQueryDto } from './dto/list-books-query.dto';
import { SearchBooksQueryDto } from './dto/search-books-query.dto';

@Controller('books')
export class BooksController {
  constructor(private readonly booksService: BooksService) {}

  @Get('popular')
  async getPopularBooks(@Query() query: ListBooksQueryDto) {
    return this.booksService.getPopularBooks(query);
  }

  @Get('search')
  async searchBooks(@Query() query: SearchBooksQueryDto) {
    return this.booksService.searchBooks(query);
  }

  @Get(':bookId')
  async getBookDetail(@Param('bookId') bookId: string) {
    return this.booksService.getBookDetail(bookId);
  }
}
