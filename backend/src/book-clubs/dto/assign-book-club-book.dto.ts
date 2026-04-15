import { IsNotEmpty, IsString } from 'class-validator';

export class AssignBookClubBookDto {
  @IsString()
  @IsNotEmpty()
  bookId!: string;
}
