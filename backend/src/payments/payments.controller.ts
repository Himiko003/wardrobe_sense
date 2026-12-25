import {
  Body,
  Controller,
  Get,
  Header,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  Req,
  UseFilters,
  UseGuards,
  UsePipes,
  ValidationPipe,
} from '@nestjs/common';

import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

import { CreatePaymentDto } from './dto/create-payment.dto.js';
import type { PaymentResponseDto } from './dto/payment-response.dto.js';
import { RetryPaymentDto } from './dto/retry-payment.dto.js';
import { PaymentProviderExceptionFilter } from './guards/payment-provider-exception.filter.js';
import { XenditWebhookGuard } from './guards/xendit-webhook.guard.js';
import type { EventProcessingResult } from './payment-lifecycle.service.js';
import { PaymentsService } from './payments.service.js';

@Controller()
@UseFilters(PaymentProviderExceptionFilter)
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) {}

  @Post('orders/:orderId/payments')
  @UseGuards(AccessTokenGuard)
  async createPaymentForOrder(
    @Param('orderId', ParseUUIDPipe) orderId: string,
    @Req() req: AuthenticatedRequest,
    @Body() dto: CreatePaymentDto,
  ): Promise<PaymentResponseDto> {
    return this.paymentsService.createPaymentForOrder(
      req.auth.userId,
      orderId,
      dto,
    );
  }

  @Get('orders/:orderId/payments')
  @UseGuards(AccessTokenGuard)
  async listOrderPayments(
    @Param('orderId', ParseUUIDPipe) orderId: string,
    @Req() req: AuthenticatedRequest,
  ): Promise<PaymentResponseDto[]> {
    return this.paymentsService.listOrderPayments(req.auth.userId, orderId);
  }

  @Post('payments/webhooks/xendit')
  @HttpCode(HttpStatus.OK)
  @UseGuards(XenditWebhookGuard)
  @UsePipes(new ValidationPipe({ whitelist: false, forbidNonWhitelisted: false, transform: false }))
  async handleXenditWebhook(
    @Body() payload: Record<string, unknown>,
  ): Promise<{ received: true } & EventProcessingResult> {
    return this.paymentsService.handleXenditWebhook(payload);
  }

  /**
   * Non-authoritative browser return landing pages for Xendit PAYMENT_LINK redirects.
   * Never mutates order or payment state; clients verify authoritative status via authenticated API.
   */
  @Get('payments/return/success')
  @Header('Content-Type', 'text/html; charset=utf-8')
  paymentReturnSuccess(): string {
    return '<!doctype html><html><body style="font-family:sans-serif;padding:24px;background:#FBF9F5;color:#233329;"><h2>Payment Submitted</h2><p>Thank you. Please return to the Wardrobe Sense app while we verify your payment status.</p></body></html>';
  }

  @Get('payments/return/cancel')
  @Header('Content-Type', 'text/html; charset=utf-8')
  paymentReturnCancel(): string {
    return '<!doctype html><html><body style="font-family:sans-serif;padding:24px;background:#FBF9F5;color:#233329;"><h2>Payment Not Completed</h2><p>Your payment session was cancelled or did not finish. You can retry from Wardrobe Sense.</p></body></html>';
  }

  @Get('payments/return/failure')
  @Header('Content-Type', 'text/html; charset=utf-8')
  paymentReturnFailure(): string {
    return this.paymentReturnCancel();
  }

  @Get('payments/:paymentId')
  @UseGuards(AccessTokenGuard)
  async getPaymentById(
    @Param('paymentId', ParseUUIDPipe) paymentId: string,
    @Req() req: AuthenticatedRequest,
  ): Promise<PaymentResponseDto> {
    return this.paymentsService.getPaymentById(req.auth.userId, paymentId);
  }

  @Post('payments/:paymentId/retry')
  @UseGuards(AccessTokenGuard)
  async retryPayment(
    @Param('paymentId', ParseUUIDPipe) paymentId: string,
    @Req() req: AuthenticatedRequest,
    @Body() dto: RetryPaymentDto,
  ): Promise<PaymentResponseDto> {
    return this.paymentsService.retryPayment(req.auth.userId, paymentId, dto);
  }

  @Post('payments/:paymentId/sync')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  async syncPaymentStatus(
    @Param('paymentId', ParseUUIDPipe) paymentId: string,
    @Req() req: AuthenticatedRequest,
  ): Promise<PaymentResponseDto> {
    return this.paymentsService.syncPaymentStatus(req.auth.userId, paymentId);
  }
}
