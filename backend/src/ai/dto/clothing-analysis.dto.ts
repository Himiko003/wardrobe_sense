import { IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator';

// 10 MB binary image encoded in base64 is ~13.34 MB; allow small data URI prefix.
export const MAX_BASE64_PAYLOAD_LENGTH = 14_000_000;

export class AnalyzeClothingBase64Dto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(MAX_BASE64_PAYLOAD_LENGTH)
  imageBase64!: string;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  mimeType?: string;
}
