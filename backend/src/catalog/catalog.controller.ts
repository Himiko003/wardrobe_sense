import {
  Controller,
  Get,
  Param,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { CatalogService } from './catalog.service.js';
import { GetProductsQueryDto } from './dto/get-products.dto.js';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';
import { AccessTokenService } from '../auth/security/access-token.service.js';
import type { FastifyRequest } from 'fastify';

@Controller('catalog')
export class CatalogController {
  constructor(
    private readonly catalogService: CatalogService,
    private readonly accessTokenService: AccessTokenService,
  ) {}

  private async tryExtractUserId(req: FastifyRequest): Promise<string | undefined> {
    const authHeader = req.headers.authorization;
    if (typeof authHeader === 'string' && authHeader.startsWith('Bearer ')) {
      const token = authHeader.slice(7).trim();
      try {
        const claims = await this.accessTokenService.verify(token);
        return claims.sub;
      } catch {
        return undefined;
      }
    }
    return undefined;
  }

  @Get('products')
  async getProducts(
    @Query() query: GetProductsQueryDto,
    @Req() req: FastifyRequest,
  ) {
    const userId = await this.tryExtractUserId(req);
    return this.catalogService.getProducts(query, userId);
  }

  @Get('categories')
  async getCategories() {
    return this.catalogService.getCategories();
  }

  @Get('brands')
  async getBrands() {
    return this.catalogService.getBrands();
  }

  @Get('recommended')
  @UseGuards(AccessTokenGuard)
  async getRecommended(
    @Req() req: AuthenticatedRequest,
    @Query('limit') limit?: number,
  ) {
    return this.catalogService.getRecommendedProducts(
      req.auth.userId,
      limit ? Number(limit) : 8,
    );
  }

  @Get('products/:idOrSlug')
  async getProduct(
    @Param('idOrSlug') idOrSlug: string,
    @Req() req: FastifyRequest,
  ) {
    const userId = await this.tryExtractUserId(req);
    return this.catalogService.getProductByIdOrSlug(idOrSlug, userId);
  }

  @Get('products/:id/compatibility')
  @UseGuards(AccessTokenGuard)
  async getProductCompatibility(
    @Param('id') id: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.catalogService.getProductCompatibility(id, req.auth.userId);
  }
}
