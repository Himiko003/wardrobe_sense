import { IsNotEmpty, IsOptional, IsString } from 'class-validator';

export class AnalyzeClothingBase64Dto {
  @IsString()
  @IsNotEmpty()
  imageBase64!: string;

  @IsOptional()
  @IsString()
  mimeType?: string;
}

