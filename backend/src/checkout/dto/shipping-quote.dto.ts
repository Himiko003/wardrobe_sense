import { IsNotEmpty, IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';

export class ShippingQuoteDto {
  @IsUUID()
  @IsNotEmpty()
  addressId!: string;

  @IsString()
  @IsNotEmpty()
  courierCode!: string;

  @IsString()
  @IsNotEmpty()
  serviceCode!: string;

  @IsOptional()
  @IsString()
  @MaxLength(40)
  voucherCode?: string;
}

