import {
  Controller,
  Delete,
  Get,
  Param,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { WishlistService } from './wishlist.service.js';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

@Controller('wishlist')
@UseGuards(AccessTokenGuard)
export class WishlistController {
  constructor(private readonly wishlistService: WishlistService) {}

  @Get()
  async getWishlist(@Req() req: AuthenticatedRequest) {
    return this.wishlistService.getUserWishlist(req.auth.userId);
  }

  @Post(':productId')
  async addToWishlist(
    @Param('productId') productId: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.wishlistService.addToWishlist(req.auth.userId, productId);
  }

  @Delete(':productId')
  async removeFromWishlist(
    @Param('productId') productId: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.wishlistService.removeFromWishlist(req.auth.userId, productId);
  }
}
