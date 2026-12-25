import { Transform } from 'class-transformer';
import {
  IsArray,
  IsBoolean,
  IsDateString,
  IsDecimal,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Length,
  Matches,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

import {
  WardrobeCategory,
  WardrobeOccasion,
  WardrobePattern,
  WardrobeSeason,
  WardrobeStyle,
} from '../../generated/prisma/enums.js';

export class UpdateWardrobeItemDto {
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  name?: string;

  @IsOptional()
  @IsEnum(WardrobeCategory)
  category?: WardrobeCategory;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  subcategory?: string | null;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(80)
  primaryColor?: string;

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
  @IsString()
  @MaxLength(40)
  size?: string | null;

  @IsOptional()
  @IsString()
  @MaxLength(120)
  brand?: string | null;

  @IsOptional()
  @IsDecimal({ decimal_digits: '0,2', force_decimal: false })
  purchasePrice?: string | null;

  @IsOptional()
  @Transform(({ value }) =>
    typeof value === 'string' ? value.trim().toUpperCase() : value,
  )
  @IsString()
  @Length(3, 3)
  @Matches(/^[A-Z]{3}$/, {
    message: 'currency must be a 3-letter ISO currency code.',
  })
  currency?: string;

  @IsOptional()
  @IsDateString()
  purchaseDate?: string | null;

  @IsOptional()
  @IsBoolean()
  isFavorite?: boolean;

  @IsOptional()
  @IsString()
  @MaxLength(2000)
  notes?: string | null;
}