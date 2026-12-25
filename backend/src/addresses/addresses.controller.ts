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
import { AddressesService } from './addresses.service.js';
import { CreateAddressDto } from './dto/create-address.dto.js';
import { UpdateAddressDto } from './dto/update-address.dto.js';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

@Controller('addresses')
@UseGuards(AccessTokenGuard)
export class AddressesController {
  constructor(private readonly addressesService: AddressesService) {}

  @Get()
  async getAddresses(@Req() req: AuthenticatedRequest) {
    return this.addressesService.getUserAddresses(req.auth.userId);
  }

  @Get(':id')
  async getAddressById(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.addressesService.getAddressById(req.auth.userId, id);
  }

  @Post()
  async createAddress(
    @Req() req: AuthenticatedRequest,
    @Body() dto: CreateAddressDto,
  ) {
    return this.addressesService.createAddress(req.auth.userId, dto);
  }

  @Patch(':id')
  async updateAddress(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Req() req: AuthenticatedRequest,
    @Body() dto: UpdateAddressDto,
  ) {
    return this.addressesService.updateAddress(req.auth.userId, id, dto);
  }

  @Post(':id/default')
  async setDefault(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.addressesService.setDefaultAddress(req.auth.userId, id);
  }

  @Delete(':id')
  async deleteAddress(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Req() req: AuthenticatedRequest,
  ) {
    return this.addressesService.deleteAddress(req.auth.userId, id);
  }
}

