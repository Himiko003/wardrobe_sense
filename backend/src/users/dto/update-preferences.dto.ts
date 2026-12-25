import {
  ArrayMaxSize,
  IsArray,
  IsEnum,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';

import {
  WardrobeOccasion,
  WardrobeStyle,
} from '../../generated/prisma/client.js';

export class UpdatePreferencesDto {
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(10)
  @IsEnum(WardrobeStyle, { each: true })
  preferredStyles?: WardrobeStyle[];

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(12)
  @IsString({ each: true })
  @MaxLength(40, { each: true })
  preferredColors?: string[];

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(11)
  @IsEnum(WardrobeOccasion, { each: true })
  occasions?: WardrobeOccasion[];
}
