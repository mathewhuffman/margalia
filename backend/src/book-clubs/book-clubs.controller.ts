import { Body, Controller, Get, Param, Post } from '@nestjs/common';
import type { JwtAuthenticatedUser } from '../auth/jwt-authenticated-user.interface';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { AssignBookClubBookDto } from './dto/assign-book-club-book.dto';
import { CreateBookClubDto } from './dto/create-book-club.dto';
import { BookClubsService } from './book-clubs.service';

@Controller('book-clubs')
export class BookClubsController {
  constructor(private readonly bookClubsService: BookClubsService) {}

  @Post()
  async createClub(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Body() dto: CreateBookClubDto,
  ) {
    return this.bookClubsService.createClub(user.userId, dto);
  }

  @Post(':clubId/join')
  async joinClub(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Param('clubId') clubId: string,
  ) {
    return this.bookClubsService.joinClub(user.userId, clubId);
  }

  @Post(':clubId/book')
  async assignBook(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Param('clubId') clubId: string,
    @Body() dto: AssignBookClubBookDto,
  ) {
    return this.bookClubsService.assignBook(user.userId, clubId, dto);
  }

  @Get(':clubId')
  async getClubContext(
    @CurrentUser() user: JwtAuthenticatedUser,
    @Param('clubId') clubId: string,
  ) {
    return this.bookClubsService.getClubContext(user.userId, clubId);
  }
}
