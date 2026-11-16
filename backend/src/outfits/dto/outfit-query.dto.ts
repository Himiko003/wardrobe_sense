import { Transform, Type } from 'class-transformer';
import {
  IsBoolean,
  IsEnum,
  IsIn,
  IsInt,
  IsOptional,
  Max,
  Min,
} from 'class-validator';

import {
  WardrobeOccasion,
  WardrobeStyle,
} from '../../generated/prisma/enums.js';

export class OutfitQueryDto {
  @IsOptional()
  @Transform(({ value }) => {
    if (value === 'true') return true;
    if (value === 'false') return false;
    return value;
  })
  @IsBoolean()
  isFavorite?: boolean;

  @IsOptional()
  @IsEnum(WardrobeOccasion)
  occasion?: WardrobeOccasion;

  @IsOptional()
  @IsEnum(WardrobeStyle)
  style?: WardrobeStyle;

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
  @IsIn(['createdAt', 'updatedAt', 'lastWornAt', 'wearCount'])
  sortBy: 'createdAt' | 'updatedAt' | 'lastWornAt' | 'wearCount' = 'createdAt';

  @IsOptional()
  @IsIn(['asc', 'desc'])
  sortOrder: 'asc' | 'desc' = 'desc';
}

