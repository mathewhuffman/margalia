import { ConfigModule } from '@nestjs/config';
import { Module } from '@nestjs/common';
import configuration from './config/configuration';
import { envValidationSchema } from './config/env.validation';
import { PrismaModule } from './prisma/prisma.module';
import { RedisModule } from './redis/redis.module';
import { HealthModule } from './health/health.module';
import { UsersModule } from './users/users.module';
import { AuthModule } from './auth/auth.module';
import { LiveModule } from './live/live.module';
import { BooksModule } from './books/books.module';
import { BookClubsModule } from './book-clubs/book-clubs.module';
import { UserBooksModule } from './user-books/user-books.module';
import { AdminModule } from './admin/admin.module';
import { ChapterThoughtsModule } from './chapter-thoughts/chapter-thoughts.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      cache: true,
      load: [configuration],
      validationSchema: envValidationSchema,
    }),
    PrismaModule,
    RedisModule,
    HealthModule,
    UsersModule,
    AuthModule,
    BooksModule,
    BookClubsModule,
    UserBooksModule,
    AdminModule,
    ChapterThoughtsModule,
    LiveModule,
  ],
})
export class AppModule {}
