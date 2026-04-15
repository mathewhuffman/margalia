import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { RedisService } from '../redis/redis.service';

@Injectable()
export class HealthService {
  constructor(
    private readonly prismaService: PrismaService,
    private readonly redisService: RedisService,
  ) {}

  async check() {
    const [database, redis] = await Promise.allSettled([
      this.prismaService.$queryRawUnsafe('SELECT 1'),
      this.redisService.ping(),
    ]);

    return {
      status:
        database.status === 'fulfilled' && redis.status === 'fulfilled'
          ? 'ok'
          : 'degraded',
      timestamp: new Date().toISOString(),
      services: {
        database:
          database.status === 'fulfilled'
            ? 'up'
            : database.reason instanceof Error
              ? database.reason.message
              : 'down',
        redis:
          redis.status === 'fulfilled'
            ? 'up'
            : redis.reason instanceof Error
              ? redis.reason.message
              : 'down',
      },
    };
  }
}
