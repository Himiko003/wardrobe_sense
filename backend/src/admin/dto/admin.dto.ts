import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsBoolean,
  IsEnum,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

import {
  OrderStatus,
  ProductStatus,
  UserRole,
  VoucherType,
  WardrobeCategory,
  WardrobeOccasion,
  WardrobePattern,
  WardrobeSeason,
  WardrobeStyle,
} from '../../generated/prisma/client.js';

export class AdminOrdersQueryDto {
  @IsOptional()
  @IsEnum(OrderStatus)
  status?: OrderStatus;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  q?: string;
}

export class AdminProductsQueryDto {
  @IsOptional()
  @IsEnum(ProductStatus)
  status?: ProductStatus;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  q?: string;
}

export class AdminUsersQueryDto {
  @IsOptional()
  @IsEnum(UserRole)
  role?: UserRole;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  q?: string;
}

export class AdminCreateProductDto {
  @IsString()
  @MaxLength(200)
  name!: string;

  @IsOptional()
  @IsString()
  @MaxLength(220)
  slug?: string;

  @IsString()
  description!: string;

  @IsUUID()
  brandId!: string;

  @IsUUID()
  categoryId!: string;

  @IsEnum(WardrobeCategory)
  wardrobeCategory!: WardrobeCategory;

  @IsString()
  @MaxLength(80)
  primaryColor!: string;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  subcategory?: string;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  secondaryColor?: string;

  @IsOptional()
  @IsEnum(WardrobePattern)
  pattern?: WardrobePattern;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  material?: string;

  @IsOptional()
  @IsEnum(WardrobeStyle)
  style?: WardrobeStyle | null;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(5)
  formality?: number | null;

  @IsOptional()
  @IsArray()
  @IsEnum(WardrobeSeason, { each: true })
  seasons?: WardrobeSeason[];

  @IsOptional()
  @IsArray()
  @IsEnum(WardrobeOccasion, { each: true })
  occasions?: WardrobeOccasion[];

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  weightGrams?: number;

  @IsTypeNumber()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  price!: number;

  @IsOptional()
  @IsEnum(ProductStatus)
  status?: ProductStatus;

  @IsOptional()
  @IsString()
  @MaxLength(512)
  imageUrl?: string;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(10)
  @IsString({ each: true })
  @MaxLength(512, { each: true })
  imageUrls?: string[];

  @IsOptional()
  @IsString()
  @MaxLength(100)
  initialSku?: string;

  @IsOptional()
  @IsString()
  @MaxLength(40)
  initialSize?: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  initialStock?: number;
}

function IsTypeNumber(): PropertyDecorator {
  return () => {
    // Marker kept strictly lightweight; validation enforced by @IsNumber.
  };
}

export class AdminUpdateProductDto {
  @IsOptional()
  @IsString()
  @MaxLength(200)
  name?: string;

  @IsOptional()
  @IsString()
  description?: string;

  @IsOptional()
  @IsUUID()
  brandId?: string;

  @IsOptional()
  @IsUUID()
  categoryId?: string;

  @IsOptional()
  @IsEnum(WardrobeCategory)
  wardrobeCategory?: WardrobeCategory;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  primaryColor?: string;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  subcategory?: string | null;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  secondaryColor?: string | null;

  @IsOptional()
  @IsEnum(WardrobePattern)
  pattern?: WardrobePattern;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  material?: string | null;

  @IsOptional()
  @IsEnum(WardrobeStyle)
  style?: WardrobeStyle | null;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(5)
  formality?: number | null;

  @IsOptional()
  @IsArray()
  @IsEnum(WardrobeSeason, { each: true })
  seasons?: WardrobeSeason[];

  @IsOptional()
  @IsArray()
  @IsEnum(WardrobeOccasion, { each: true })
  occasions?: WardrobeOccasion[];

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  weightGrams?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  price?: number;

  @IsOptional()
  @IsEnum(ProductStatus)
  status?: ProductStatus;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(10)
  @IsString({ each: true })
  @MaxLength(512, { each: true })
  imageUrls?: string[];
}

export class AdminCreateVariantDto {
  @IsString()
  @MaxLength(100)
  sku!: string;

  @IsString()
  @MaxLength(40)
  size!: string;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  color?: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  priceOverride?: number | null;

  @Type(() => Number)
  @IsInt()
  @Min(0)
  inventoryQuantity!: number;

  @IsOptional()
  @IsBoolean()
  isAvailable?: boolean;
}

export class AdminUpdateVariantDto {
  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  priceOverride?: number | null;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  inventoryQuantity?: number;

  @IsOptional()
  @IsBoolean()
  isAvailable?: boolean;
}

export class AdminCreateBrandDto {
  @IsString()
  @MaxLength(120)
  name!: string;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  description?: string;

  @IsOptional()
  @IsString()
  @MaxLength(512)
  websiteUrl?: string;
}

export class AdminUpdateBrandDto {
  @IsOptional()
  @IsString()
  @MaxLength(120)
  name?: string;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  description?: string | null;

  @IsOptional()
  @IsString()
  @MaxLength(512)
  websiteUrl?: string | null;
}

export class AdminCreateCategoryDto {
  @IsString()
  @MaxLength(100)
  name!: string;

  @IsOptional()
  @IsEnum(WardrobeCategory)
  wardrobeCategory?: WardrobeCategory | null;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  description?: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  displayOrder?: number;
}

export class AdminUpdateCategoryDto {
  @IsOptional()
  @IsString()
  @MaxLength(100)
  name?: string;

  @IsOptional()
  @IsEnum(WardrobeCategory)
  wardrobeCategory?: WardrobeCategory | null;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  description?: string | null;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  displayOrder?: number;
}

export class AdminCreateVoucherDto {
  @IsString()
  @MaxLength(40)
  code!: string;

  @IsOptional()
  @IsString()
  @MaxLength(255)
  description?: string;

  @IsEnum(VoucherType)
  type!: VoucherType;

  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0.01)
  value!: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  minSpend?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  maxDiscount?: number | null;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  usageLimit?: number | null;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  perUserLimit?: number;

  @IsOptional()
  @IsString()
  startsAt?: string | null;

  @IsOptional()
  @IsString()
  expiresAt?: string | null;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}

export class AdminUpdateVoucherDto {
  @IsOptional()
  @IsString()
  @MaxLength(255)
  description?: string | null;

  @IsOptional()
  @IsEnum(VoucherType)
  type?: VoucherType;

  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0.01)
  value?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  minSpend?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  maxDiscount?: number | null;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  usageLimit?: number | null;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  perUserLimit?: number;

  @IsOptional()
  @IsString()
  startsAt?: string | null;

  @IsOptional()
  @IsString()
  expiresAt?: string | null;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}
