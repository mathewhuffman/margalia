import {
  ConnectedSocket,
  MessageBody,
  OnGatewayConnection,
  OnGatewayDisconnect,
  SubscribeMessage,
  WebSocketGateway,
  WebSocketServer,
} from '@nestjs/websockets';
import { Logger } from '@nestjs/common';
import { Server, Socket } from 'socket.io';
import type { JwtAuthenticatedUser } from '../auth/jwt-authenticated-user.interface';
import { JoinRoomDto } from './dto/join-room.dto';
import { WsAuthService } from './ws-auth.service';

interface LiveSocketData {
  user?: JwtAuthenticatedUser;
}

type LiveSocket = Socket<
  Record<string, never>,
  Record<string, never>,
  Record<string, never>,
  LiveSocketData
>;

@WebSocketGateway({
  namespace: '/live',
  cors: {
    origin: true,
    credentials: true,
  },
})
export class LiveReadingGateway
  implements OnGatewayConnection, OnGatewayDisconnect
{
  @WebSocketServer()
  server!: Server;

  private readonly logger = new Logger(LiveReadingGateway.name);

  constructor(private readonly wsAuthService: WsAuthService) {}

  async handleConnection(client: LiveSocket) {
    const user = await this.wsAuthService.authenticate(client);
    client.data.user = user;

    this.logger.debug(`Socket connected: ${user.userId}`);
  }

  handleDisconnect(client: LiveSocket) {
    const userId = client.data.user?.userId ?? 'anonymous';
    this.logger.debug(`Socket disconnected: ${userId}`);
  }

  broadcastThoughtCreated(payload: {
    bookId: string;
    chapterId: string | null;
    thought: unknown;
  }) {
    const roomIds = [
      this.bookRoomId(payload.bookId),
      this.chapterRoomId(payload.bookId, payload.chapterId),
    ];

    roomIds.forEach((roomId) => {
      this.server.to(roomId).emit('thought_created', {
        roomId,
        bookId: payload.bookId,
        chapterId: payload.chapterId,
        thought: payload.thought,
      });
    });
  }

  @SubscribeMessage('join_room')
  async joinRoom(
    @ConnectedSocket() client: LiveSocket,
    @MessageBody() payload: JoinRoomDto,
  ) {
    const userId = client.data.user?.userId ?? 'anonymous';

    await client.join(payload.roomId);

    this.server.to(payload.roomId).emit('presence_update', {
      roomId: payload.roomId,
      userId,
      state: 'joined',
      connectedAt: new Date().toISOString(),
    });

    return {
      ok: true,
      roomId: payload.roomId,
    };
  }

  @SubscribeMessage('leave_room')
  async leaveRoom(
    @ConnectedSocket() client: LiveSocket,
    @MessageBody() payload: JoinRoomDto,
  ) {
    const userId = client.data.user?.userId ?? 'anonymous';

    await client.leave(payload.roomId);

    this.server.to(payload.roomId).emit('presence_update', {
      roomId: payload.roomId,
      userId,
      state: 'left',
      disconnectedAt: new Date().toISOString(),
    });

    return {
      ok: true,
      roomId: payload.roomId,
    };
  }

  private bookRoomId(bookId: string) {
    return `book:${bookId}`;
  }

  private chapterRoomId(bookId: string, chapterId: string | null) {
    return chapterId == null
      ? `book:${bookId}:chapter:book-level`
      : `book:${bookId}:chapter:${chapterId}`;
  }
}
