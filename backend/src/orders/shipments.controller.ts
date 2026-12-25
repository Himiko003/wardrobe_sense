import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';

import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';
import { Roles, RolesGuard } from '../auth/security/roles.guard.js';
import { UserRole } from '../generated/prisma/client.js';
import { UpdateShipmentStatusDto } from './dto/update-shipment-status.dto.js';
import { ShipmentService } from './shipment.service.js';

@Controller('orders/:orderId/shipment')
@UseGuards(AccessTokenGuard)
export class ShipmentsController {
  constructor(private readonly shipmentService: ShipmentService) {}

  @Get()
  async getShipment(
    @Param('orderId', ParseUUIDPipe) orderId: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.shipmentService.getShipmentForOrder(req.auth, orderId);
  }

  @Post()
  @UseGuards(RolesGuard)
  @Roles(UserRole.ADMIN, UserRole.FULFILLMENT_MANAGER)
  async createShipment(
    @Param('orderId', ParseUUIDPipe) orderId: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.shipmentService.createShipmentForOrder(req.auth, orderId);
  }

  @Patch('status')
  @UseGuards(RolesGuard)
  @Roles(UserRole.ADMIN, UserRole.FULFILLMENT_MANAGER)
  async updateShipmentStatus(
    @Param('orderId', ParseUUIDPipe) orderId: string,
    @Req() req: AuthenticatedRequest,
    @Body() dto: UpdateShipmentStatusDto,
  ) {
    return this.shipmentService.updateShipmentStatus(req.auth, orderId, dto);
  }
}
