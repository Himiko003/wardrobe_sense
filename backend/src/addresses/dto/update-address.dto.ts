import { IsBoolean, IsOptional, IsString, MaxLength } from 'class-validator';

export class UpdateAddressDto {
  @IsString()
  @IsOptional()
  @MaxLength(60)
  label?: string;

  @IsString()
  @IsOptional()
  @MaxLength(120)
  recipientName?: string;

  @IsString()
  @IsOptional()
  @MaxLength(30)
  phoneNumber?: string;

  @IsString()
  @IsOptional()
  @MaxLength(300)
  streetAddress?: string;

  @IsString()
  @IsOptional()
  @MaxLength(120)
  subdistrict?: string;

  @IsString()
  @IsOptional()
  @MaxLength(120)
  district?: string;

  @IsString()
  @IsOptional()
  @MaxLength(100)
  city?: string;

  @IsString()
  @IsOptional()
  @MaxLength(100)
  province?: string;

  @IsString()
  @IsOptional()
  @MaxLength(20)
  postalCode?: string;

  @IsString()
  @IsOptional()
  @MaxLength(2)
  country?: string;

  @IsBoolean()
  @IsOptional()
  isDefault?: boolean;
}

