import { IsBoolean, IsOptional, IsString, MaxLength } from 'class-validator';

export class UpdateOutfitDto {
  @IsOptional()
  @IsString()
  @MaxLength(160)
  name?: string;

  @IsOptional()
  @IsBoolean()
  isFavorite?: boolean;
}

