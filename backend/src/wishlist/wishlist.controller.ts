import {
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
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
    @Param('productId', new ParseUUIDPipe()) productId: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.wishlistService.addToWishlist(req.auth.userId, productId);
  }

  @Delete(':productId')
  async removeFromWishlist(
    @Param('productId', new ParseUUIDPipe()) productId: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.wishlistService.removeFromWishlist(req.auth.userId, productId);
  }
}
