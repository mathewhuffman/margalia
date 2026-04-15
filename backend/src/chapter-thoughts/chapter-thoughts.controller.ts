import { Body, Controller, Get, Param, Post, Query } from '@nestjs/common';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import type { JwtAuthenticatedUser } from '../auth/jwt-authenticated-user.interface';
import { ChapterThoughtsService } from './chapter-thoughts.service';
import { CreateChapterThoughtDto } from './dto/create-chapter-thought.dto';
import { CreateMediaUploadDto } from './dto/create-media-upload.dto';
import { ListChapterThoughtsQueryDto } from './dto/list-chapter-thoughts-query.dto';

@Controller('books/:bookId/thoughts')
export class ChapterThoughtsController {
  constructor(
    private readonly chapterThoughtsService: ChapterThoughtsService,
  ) {}

  @Post()
  async createThought(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Param('bookId') bookId: string,
    @Body() dto: CreateChapterThoughtDto,
  ) {
    return this.chapterThoughtsService.createThought(user.userId, bookId, dto);
  }

  @Get()
  async getThoughts(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Param('bookId') bookId: string,
    @Query() query: ListChapterThoughtsQueryDto,
  ) {
    return this.chapterThoughtsService.listThoughts(user.userId, bookId, query);
  }

  @Post('media/presign')
  async createMediaUpload(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Body() dto: CreateMediaUploadDto,
  ) {
    return this.chapterThoughtsService.createMediaUpload(user.userId, dto);
  }
}
