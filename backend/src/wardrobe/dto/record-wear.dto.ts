import {
  IsDateString,
  IsEnum,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';

import { WardrobeOccasion } from '../../generated/prisma/enums.js';

export class RecordWearDto {
  @IsOptional()
  @IsDateString()
  wornAt?: string;

  @IsOptional()
  @IsEnum(WardrobeOccasion)
  occasion?: WardrobeOccasion;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  notes?: string;
}