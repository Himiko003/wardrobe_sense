import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  SetMetadata,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';

import type { UserRole } from '../../generated/prisma/client.js';
import type { AuthenticatedRequest } from './access-token.guard.js';

export const ROLES_METADATA_KEY = 'wardrobe_sense:roles';

export const Roles = (...roles: UserRole[]) =>
  SetMetadata(ROLES_METADATA_KEY, roles);

@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredRoles = this.reflector.getAllAndOverride<UserRole[]>(
      ROLES_METADATA_KEY,
      [context.getHandler(), context.getClass()],
    );

    if (!requiredRoles || requiredRoles.length === 0) {
      return true;
    }

    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const actorRole = request.auth?.role;

    if (!actorRole || !requiredRoles.includes(actorRole as UserRole)) {
      throw new ForbiddenException(
        'You do not have permission to perform this fulfillment operation.',
      );
    }

    return true;
  }
}
