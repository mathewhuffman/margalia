import { IsNotEmpty, IsString, MaxLength } from 'class-validator';

export class CreateBookClubDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(120)
  name!: string;
}
