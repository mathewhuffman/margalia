import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { LiveReadingGateway } from './live-reading.gateway';
import { WsAuthService } from './ws-auth.service';

@Module({
  imports: [AuthModule],
  providers: [LiveReadingGateway, WsAuthService],
  exports: [LiveReadingGateway],
})
export class LiveModule {}
