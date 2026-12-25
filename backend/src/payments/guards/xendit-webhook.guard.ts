import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'node:crypto';
import type { FastifyRequest } from 'fastify';

@Injectable()
export class XenditWebhookGuard implements CanActivate {
  constructor(private readonly configService: ConfigService) {}

  canActivate(context: ExecutionContext): boolean {
    const expectedToken =
      this.configService.get<string>('XENDIT_CALLBACK_TOKEN')?.trim() || '';

    if (!expectedToken) {
      throw new UnauthorizedException('Webhook authentication is not configured.');
    }

    const request = context.switchToHttp().getRequest<FastifyRequest>();
    const rawHeader = request.headers['x-callback-token'];
    const providedToken =
      typeof rawHeader === 'string'
        ? rawHeader.trim()
        : Array.isArray(rawHeader) && typeof rawHeader[0] === 'string'
          ? rawHeader[0].trim()
          : '';

    if (!providedToken) {
      throw new UnauthorizedException('Missing x-callback-token header.');
    }

    const expectedDigest = crypto
      .createHash('sha256')
      .update(expectedToken, 'utf8')
      .digest();
    const providedDigest = crypto
      .createHash('sha256')
      .update(providedToken, 'utf8')
      .digest();

    if (!crypto.timingSafeEqual(expectedDigest, providedDigest)) {
      throw new UnauthorizedException('Invalid x-callback-token.');
    }

    return true;
  }
}
