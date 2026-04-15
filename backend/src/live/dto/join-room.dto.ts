import { IsString, MaxLength } from 'class-validator';

export class JoinRoomDto {
  @IsString()
  @MaxLength(120)
  roomId!: string;
}
