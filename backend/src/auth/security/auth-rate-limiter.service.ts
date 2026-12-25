import { HttpException, HttpStatus, Injectable } from '@nestjs/common';

interface RateLimitBucket {
  timestamps: number[];
}

@Injectable()
export class AuthRateLimiterService {
  private readonly buckets = new Map<string, RateLimitBucket>();

  consume(key: string, maxRequests: number, windowMs: number): void {
    const now = Date.now();
    const cutoff = now - windowMs;

    const bucket = this.buckets.get(key) ?? { timestamps: [] };
    bucket.timestamps = bucket.timestamps.filter((ts) => ts > cutoff);

    if (bucket.timestamps.length >= maxRequests) {
      this.buckets.set(key, bucket);
      throw new HttpException(
        'Too many requests. Please try again later.',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    bucket.timestamps.push(now);
    this.buckets.set(key, bucket);
  }

  reset(): void {
    this.buckets.clear();
  }
}
