import { createParamDecorator, ExecutionContext } from '@nestjs/common';
import type { JwtAuthenticatedUser } from '../../auth/jwt-authenticated-user.interface';

export const CurrentUser = createParamDecorator(
  (_data: unknown, context: ExecutionContext) => {
    const request = context
      .switchToHttp()
      .getRequest<{ user: JwtAuthenticatedUser }>();

    return request.user;
  },
);
