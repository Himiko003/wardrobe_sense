import { Type } from 'class-transformer';
import {
  IsArray,
  IsEnum,
  IsIn,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  Min,
} from 'class-validator';

import {
  WardrobeOccasion,
  WardrobeStyle,
} from '../../generated/prisma/enums.js';

export const TIME_OF_DAY_VALUES = [
  'MORNING',
  'AFTERNOON',
  'EVENING',
  'NIGHT',
] as const;

export type TimeOfDayValue = (typeof TIME_OF_DAY_VALUES)[number];

export const WEATHER_CONDITIONS = [
  'CLEAR',
  'CLOUDY',
  'RAIN',
  'SNOW',
  'WINDY',
] as const;

export type WeatherConditionValue = (typeof WEATHER_CONDITIONS)[number];

export class GenerateOutfitsDto {
  @IsOptional()
  @IsEnum(WardrobeOccasion)
  occasion?: WardrobeOccasion;

  @IsOptional()
  @IsEnum(WardrobeStyle)
  style?: WardrobeStyle;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  temperatureC?: number;

  @IsOptional()
  @IsIn(WEATHER_CONDITIONS)
  condition?: WeatherConditionValue;

  @IsOptional()
  @IsIn(TIME_OF_DAY_VALUES)
  timeOfDay?: TimeOfDayValue;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(5)
  targetFormality?: number;

  @IsOptional()
  @IsUUID()
  anchorItemId?: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  excludeSignatures?: string[];

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(10)
  limit = 3;

  @IsOptional()
  @IsArray()
  @IsEnum(WardrobeStyle, { each: true })
  preferredStyles?: WardrobeStyle[];

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  preferredColors?: string[];
}

