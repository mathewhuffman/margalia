import {
  Body,
  Controller,
  Get,
  Param,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import type { JwtAuthenticatedUser } from '../auth/jwt-authenticated-user.interface';
import { UserBooksService } from './user-books.service';
import { StartJourneyDto } from './dto/start-journey.dto';
import { UpdateProgressDto } from './dto/update-progress.dto';
import { ListUserBooksQueryDto } from './dto/list-user-books-query.dto';

@Controller('user-books')
export class UserBooksController {
  constructor(private readonly userBooksService: UserBooksService) {}

  @Post(':bookId/start')
  async startJourney(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Param('bookId') bookId: string,
    @Body() dto: StartJourneyDto,
  ) {
    return this.userBooksService.startJourney(user.userId, bookId, dto);
  }

  @Patch(':bookId/progress')
  async updateProgress(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Param('bookId') bookId: string,
    @Body() dto: UpdateProgressDto,
  ) {
    return this.userBooksService.updateProgress(user.userId, bookId, dto);
  }

  @Post(':bookId/complete')
  async markCompleted(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Param('bookId') bookId: string,
  ) {
    return this.userBooksService.markCompleted(user.userId, bookId);
  }

  @Get()
  async getUserBooks(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Query() query: ListUserBooksQueryDto,
  ) {
    return this.userBooksService.getUserBooks(user.userId, query);
  }

  @Get('continue-reading')
  async getContinueReading(@CurrentUser() user: JwtAuthenticatedUser) {
    return this.userBooksService.getContinueReading(user.userId);
  }

  @Get(':bookId/progress')
  async getBookProgress(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Param('bookId') bookId: string,
  ) {
    return this.userBooksService.getBookProgress(user.userId, bookId);
  }
}
