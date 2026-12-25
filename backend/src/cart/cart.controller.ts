import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { CartService } from './cart.service.js';
import { AddCartItemDto } from './dto/add-cart-item.dto.js';
import { UpdateCartItemDto } from './dto/update-cart-item.dto.js';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

@Controller('cart')
@UseGuards(AccessTokenGuard)
export class CartController {
  constructor(private readonly cartService: CartService) {}

  @Get()
  async getCart(@Req() req: AuthenticatedRequest) {
    return this.cartService.getCart(req.auth.userId);
  }

  @Post('items')
  async addItem(
    @Req() req: AuthenticatedRequest,
    @Body() dto: AddCartItemDto,
  ) {
    return this.cartService.addItem(req.auth.userId, dto);
  }

  @Patch('items/:id')
  async updateItem(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Req() req: AuthenticatedRequest,
    @Body() dto: UpdateCartItemDto,
  ) {
    return this.cartService.updateItem(req.auth.userId, id, dto);
  }

  @Delete('items/:id')
  async removeItem(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.cartService.removeItem(req.auth.userId, id);
  }

  @Delete()
  async clearCart(@Req() req: AuthenticatedRequest) {
    return this.cartService.clearCart(req.auth.userId);
  }

  @Post('validate')
  async validateCart(@Req() req: AuthenticatedRequest) {
    return this.cartService.validateCart(req.auth.userId);
  }
}

