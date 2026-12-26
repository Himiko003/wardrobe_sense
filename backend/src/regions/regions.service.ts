import {
  BadRequestException,
  Injectable,
  Logger,
  Optional,
  ServiceUnavailableException,
} from '@nestjs/common';
import { RedisService } from '../redis/redis.service.js';

export interface RegionItem {
  id: string;
  name: string;
}

const REGION_ID_REGEX = /^[0-9]{1,12}$/;
const CACHE_TTL_SECONDS = 60 * 60 * 24 * 7; // 7 days
const UPPERCASE_TOKENS = new Set(['DKI', 'DI', 'NTB', 'NTT']);

@Injectable()
export class RegionsService {
  private readonly logger = new Logger(RegionsService.name);
  private readonly memoryCache = new Map<string, RegionItem[]>();
  private readonly baseUrl =
    process.env.WILAYAH_API_BASE_URL?.trim() ||
    'https://emsifa.github.io/api-wilayah-indonesia/api';

  constructor(@Optional() private readonly redisService?: RedisService) {}

  private validateId(id: string, label: string): string {
    const trimmed = id.trim();
    if (!REGION_ID_REGEX.test(trimmed)) {
      throw new BadRequestException(`Invalid ${label} id: ${id}`);
    }
    return trimmed;
  }

  formatRegionName(raw: string): string {
    return raw
      .trim()
      .split(/\s+/)
      .filter((w) => w.length > 0)
      .map((word) => {
        const upper = word.toUpperCase();
        if (UPPERCASE_TOKENS.has(upper)) return upper;
        if (upper === 'KAB.' || upper === 'KAB') return 'Kab.';
        if (upper === 'KOTA') return 'Kota';
        return `${upper[0]}${upper.slice(1).toLowerCase()}`;
      })
      .join(' ');
  }

  private async getCached(cacheKey: string): Promise<RegionItem[] | null> {
    const mem = this.memoryCache.get(cacheKey);
    if (mem) return mem;

    if (!this.redisService) return null;
    try {
      await this.redisService.ping();
      const raw = await this.redisService.getClient().get(cacheKey);
      if (!raw) return null;
      const parsed = JSON.parse(raw) as RegionItem[];
      if (Array.isArray(parsed)) {
        this.memoryCache.set(cacheKey, parsed);
        return parsed;
      }
    } catch {
      // Redis unavailable — fall back seamlessly to memory/upstream
    }
    return null;
  }

  private async setCached(
    cacheKey: string,
    items: RegionItem[],
  ): Promise<void> {
    this.memoryCache.set(cacheKey, items);
    if (!this.redisService) return;
    try {
      await this.redisService.ping();
      await this.redisService
        .getClient()
        .set(cacheKey, JSON.stringify(items), 'EX', CACHE_TTL_SECONDS);
    } catch {
      // Ignore cache write errors
    }
  }

  private async fetchRegionList(path: string, cacheKey: string): Promise<RegionItem[]> {
    const cached = await this.getCached(cacheKey);
    if (cached) return cached;

    try {
      const response = await fetch(`${this.baseUrl}${path}`, {
        signal: AbortSignal.timeout(8000),
      });
      if (!response.ok) {
        throw new Error(`HTTP ${response.status}`);
      }
      const data = (await response.json()) as Array<{
        id?: unknown;
        name?: unknown;
      }>;
      if (!Array.isArray(data)) {
        throw new Error('Unexpected response format');
      }

      const items: RegionItem[] = data
        .filter((r) => r && r.id != null && typeof r.name === 'string')
        .map((r) => ({
          id: String(r.id).trim(),
          name: this.formatRegionName(String(r.name)),
        }))
        .sort((a, b) => a.name.localeCompare(b.name));

      await this.setCached(cacheKey, items);
      return items;
    } catch (error) {
      const message = error instanceof Error ? error.message : String(error);
      this.logger.warn(`Failed to load regions from ${path}: ${message}`);
      throw new ServiceUnavailableException(
        'Could not load Indonesian region list. Please try again.',
      );
    }
  }

  async getProvinces(): Promise<RegionItem[]> {
    return this.fetchRegionList('/provinces.json', 'regions:v1:provinces');
  }

  async getRegencies(provinceId: string): Promise<RegionItem[]> {
    const id = this.validateId(provinceId, 'province');
    return this.fetchRegionList(
      `/regencies/${id}.json`,
      `regions:v1:regencies:${id}`,
    );
  }

  async getDistricts(regencyId: string): Promise<RegionItem[]> {
    const id = this.validateId(regencyId, 'regency');
    return this.fetchRegionList(
      `/districts/${id}.json`,
      `regions:v1:districts:${id}`,
    );
  }

  async getVillages(districtId: string): Promise<RegionItem[]> {
    const id = this.validateId(districtId, 'district');
    return this.fetchRegionList(
      `/villages/${id}.json`,
      `regions:v1:villages:${id}`,
    );
  }
}
