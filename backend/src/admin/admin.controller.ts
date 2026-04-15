import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { Public } from '../common/decorators/public.decorator';
import { AdminService } from './admin.service';
import { CreateBookDto } from './dto/create-book.dto';
import { UpdateBookDto } from './dto/update-book.dto';

@Public()
@Controller('admin/books')
export class AdminController {
  constructor(private readonly adminService: AdminService) {}

  @Post()
  async createBook(@Body() dto: CreateBookDto) {
    return this.adminService.createBook(dto);
  }

  @Patch(':bookId')
  async updateBook(
    @Param('bookId') bookId: string,
    @Body() dto: UpdateBookDto,
  ) {
    return this.adminService.updateBook(bookId, dto);
  }

  @Delete(':bookId')
  async deleteBook(@Param('bookId') bookId: string) {
    return this.adminService.deleteBook(bookId);
  }

  @Get()
  async listBooks(@Query('page') page = 1, @Query('limit') limit = 20) {
    return this.adminService.listBooks(+page, +limit);
  }
}
