import { IsNotEmpty, IsString, IsUUID } from 'class-validator';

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
}

