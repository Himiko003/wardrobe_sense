import { Type, Transform } from 'class-transformer';
import {
  IsBoolean,
  IsEnum,
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

import {
  WardrobeCategory,
  WardrobeItemStatus,
} from '../../generated/prisma/enums.js';

export class WardrobeQueryDto {
  @IsOptional()
  @IsString()
  @MaxLength(100)
  q?: string;

  @IsOptional()
  @IsEnum(WardrobeCategory)
  category?: WardrobeCategory;

  @IsOptional()
  @IsEnum(WardrobeItemStatus)
  status?: WardrobeItemStatus;

  @IsOptional()
  @Transform(({ value }) => {
    if (value === 'true' || value === true) return true;
    if (value === 'false' || value === false) return false;
    return value;
  })
  @IsBoolean()
  isFavorite?: boolean;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  page = 1;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(50)
  limit = 20;

  @IsOptional()
  @IsIn(['createdAt', 'updatedAt', 'name', 'lastWornAt', 'wearCount'])
  sortBy: 'createdAt' | 'updatedAt' | 'name' | 'lastWornAt' | 'wearCount' = 'createdAt';

  @IsOptional()
  @IsIn(['asc', 'desc'])
  sortOrder: 'asc' | 'desc' = 'desc';
}