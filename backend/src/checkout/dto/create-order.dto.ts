import { IsNotEmpty, IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';

export class CreateOrderDto {
  @IsUUID()
  @IsNotEmpty()
  addressId!: string;

  @IsString()
  @IsNotEmpty()
  courierCode!: string;

  @IsString()
  @IsNotEmpty()
  serviceCode!: string;

  @IsUUID()
  @IsNotEmpty()
  quoteId!: string;

  @IsString()
  @IsOptional()
  @MaxLength(500)
  notes?: string;

  @IsString()
  @IsOptional()
  @MaxLength(40)
  voucherCode?: string;
}
