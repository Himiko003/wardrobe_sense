import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createHash } from 'node:crypto';
import { promises as fs } from 'node:fs';
import * as path from 'node:path';

export interface StoredFileResult {
  objectKey: string;
  publicUrl: string;
  mimeType: string;
  byteSize: number;
  checksumSha256: string;
}

@Injectable()
export class StorageService {
  private readonly logger = new Logger(StorageService.name);
  private readonly uploadDir: string;
  private readonly baseUrl: string;

  constructor(private readonly configService: ConfigService) {
    this.uploadDir = path.resolve(process.cwd(), 'uploads');
    const port = this.configService.get<number>('PORT', 3000);
    this.baseUrl = this.configService.get<string>(
      'STORAGE_BASE_URL',
      `http://localhost:${port}`,
    );
    void this.ensureUploadDir();
  }

  private async ensureUploadDir(): Promise<void> {
    try {
      await fs.mkdir(this.uploadDir, { recursive: true });
    } catch (error) {
      this.logger.error('Failed to create upload directory', error);
    }
  }

  async storeFile(
    buffer: Buffer,
    objectKey: string,
    mimeType: string,
  ): Promise<StoredFileResult> {
    const fullPath = path.join(this.uploadDir, objectKey);
    const parentDir = path.dirname(fullPath);

    await fs.mkdir(parentDir, { recursive: true });
    await fs.writeFile(fullPath, buffer);

    const checksumSha256 = createHash('sha256').update(buffer).digest('hex');
    const byteSize = buffer.length;
    const publicUrl = `${this.baseUrl}/uploads/${objectKey.replace(/\\/g, '/')}`;

    return {
      objectKey,
      publicUrl,
      mimeType,
      byteSize,
      checksumSha256,
    };
  }

  async deleteFile(objectKey: string): Promise<void> {
    try {
      const fullPath = path.join(this.uploadDir, objectKey);
      await fs.unlink(fullPath);
    } catch (error) {
      const message = error instanceof Error ? error.message : String(error);
      this.logger.warn(`Could not delete file at ${objectKey}: ${message}`);
    }
  }

  getPublicUrl(objectKey: string): string {
    if (objectKey.startsWith('http://') || objectKey.startsWith('https://')) {
      return objectKey;
    }
    const cleanKey = objectKey.replace(/\\/g, '/');
    if (cleanKey.startsWith('/uploads/')) {
      return `${this.baseUrl}${cleanKey}`;
    }
    if (cleanKey.startsWith('uploads/')) {
      return `${this.baseUrl}/${cleanKey}`;
    }
    return `${this.baseUrl}/uploads/${cleanKey}`;
  }
}
