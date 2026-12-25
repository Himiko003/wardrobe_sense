import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { RolesGuard } from '../auth/security/roles.guard.js';
import { DatabaseModule } from '../database/database.module.js';
import { PaymentsModule } from '../payments/payments.module.js';
import { OrdersController } from './orders.controller.js';
import { OrdersService } from './orders.service.js';
import { ShipmentService } from './shipment.service.js';
import { ShipmentsController } from './shipments.controller.js';

@Module({
  imports: [DatabaseModule, AuthModule, PaymentsModule],
  controllers: [OrdersController, ShipmentsController],
  providers: [OrdersService, ShipmentService, RolesGuard],
  exports: [OrdersService, ShipmentService],
})
export class OrdersModule {}
