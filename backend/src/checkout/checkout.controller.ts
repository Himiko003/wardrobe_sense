import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { CheckoutService } from './checkout.service.js';
import { ShippingQuoteDto } from './dto/shipping-quote.dto.js';
import { CreateOrderDto } from './dto/create-order.dto.js';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

@Controller('checkout')
@UseGuards(AccessTokenGuard)
export class CheckoutController {
  constructor(private readonly checkoutService: CheckoutService) {}

  @Get('shipping-options/:addressId')
  async getShippingOptions(
    @Param('addressId', new ParseUUIDPipe()) addressId: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.checkoutService.getShippingOptions(req.auth.userId, addressId);
  }

  @Post('quote')
  async getQuote(
    @Req() req: AuthenticatedRequest,
    @Body() dto: ShippingQuoteDto,
  ) {
    return this.checkoutService.getCheckoutQuote(req.auth.userId, dto);
  }

  @Post('orders')
  async createOrder(
    @Req() req: AuthenticatedRequest,
    @Body() dto: CreateOrderDto,
  ) {
    return this.checkoutService.createOrder(req.auth.userId, dto);
  }
}

