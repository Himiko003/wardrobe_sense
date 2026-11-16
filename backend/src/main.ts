import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import {
  FastifyAdapter,
  NestFastifyApplication,
} from '@nestjs/platform-fastify';
import { ConfigService } from '@nestjs/config';
import fastifyCors from '@fastify/cors';
import fastifyMultipart from '@fastify/multipart';
import fastifyStatic from '@fastify/static';
import * as path from 'node:path';
import { promises as fs } from 'node:fs';
import * as dgram from 'node:dgram';

import { AppModule } from './app.module.js';

async function bootstrap(): Promise<void> {
  const uploadDir = path.resolve(process.cwd(), 'uploads');
  await fs.mkdir(uploadDir, { recursive: true });

  const app = await NestFactory.create<NestFastifyApplication>(
    AppModule,
    new FastifyAdapter(),
  );

  app.enableShutdownHooks();

  await app.register(fastifyCors, {
    origin: true,
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'Accept', 'X-Requested-With'],
  });

  await app.register(fastifyMultipart, {
    limits: {
      fileSize: 10 * 1024 * 1024, // 10MB max upload
    },
  });

  await app.register(fastifyStatic, {
    root: uploadDir,
    prefix: '/uploads/',
    decorateReply: false,
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );

  app.setGlobalPrefix('api/v1');

  const configService = app.get(ConfigService);
  const port = configService.getOrThrow<number>('PORT');

  await app.listen(port, '0.0.0.0');

  // Lightweight UDP responder so mobile devices (Wireless Debugging on any Wi-Fi)
  // can auto-discover the backend's current LAN IP in <15ms without hardcoding IPs.
  try {
    const udpServer = dgram.createSocket({ type: 'udp4', reuseAddr: true });
    udpServer.on('message', (msg, rinfo) => {
      if (msg.toString().trim() === 'WARDROBE_SENSE_DISCOVER') {
        const reply = Buffer.from(`WARDROBE_SENSE_OK:${port}`);
        udpServer.send(reply, rinfo.port, rinfo.address);
      }
    });
    udpServer.on('error', () => {
      // Ignore UDP bind errors in restricted environments
    });
    udpServer.bind(port, '0.0.0.0');
  } catch {
    // Non-fatal if UDP is unavailable
  }
}

void bootstrap();