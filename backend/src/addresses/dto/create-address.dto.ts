import { IsBoolean, IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator';

export class CreateAddressDto {
  @IsString()
  @IsOptional()
  @MaxLength(60)
  label?: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(120)
  recipientName!: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(30)
  phoneNumber!: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(300)
  streetAddress!: string;

  @IsString()
  @IsOptional()
  @MaxLength(120)
  subdistrict?: string;

  @IsString()
  @IsOptional()
  @MaxLength(120)
  district?: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  city!: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  province!: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(20)
  postalCode!: string;

  @IsString()
  @IsOptional()
  @MaxLength(2)
  country?: string;

  @IsBoolean()
  @IsOptional()
  isDefault?: boolean;
}

