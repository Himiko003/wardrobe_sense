import { Type } from 'class-transformer';
import {
  ArrayMinSize,
  IsArray,
  IsBoolean,
  IsEnum,
  IsNotEmpty,
  IsNumber,
  IsObject,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  ValidateNested,
} from 'class-validator';

import {
  WardrobeCategory,
  WardrobeOccasion,
  WardrobeStyle,
} from '../../generated/prisma/enums.js';

export class OutfitItemSlotDto {
  @IsUUID()
  itemId!: string;

  @IsEnum(WardrobeCategory)
  slot!: WardrobeCategory;
}

export class SaveOutfitDto {
  @IsOptional()
  @IsString()
  @MaxLength(160)
  name?: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(512)
  signature!: string;

  @IsOptional()
  @IsNumber()
  score?: number;

  @IsOptional()
  @IsObject()
  matchPercentages?: Record<string, number>;

  @IsOptional()
  @IsString()
  explanation?: string;

  @IsOptional()
  @IsEnum(WardrobeOccasion)
  occasion?: WardrobeOccasion;

  @IsOptional()
  @IsEnum(WardrobeStyle)
  style?: WardrobeStyle;

  @IsOptional()
  @IsBoolean()
  isFavorite?: boolean;

  @IsArray()
  @ArrayMinSize(2)
  @ValidateNested({ each: true })
  @Type(() => OutfitItemSlotDto)
  items!: OutfitItemSlotDto[];
}

