import { IsArray, IsIn, IsNotEmpty, IsOptional, IsString, ValidateNested } from 'class-validator';
import { Type } from 'class-transformer';

export class ChatMessageInputDto {
  @IsIn(['user', 'model', 'assistant'])
  role!: 'user' | 'model' | 'assistant';

  @IsString()
  @IsNotEmpty()
  text!: string;
}

export class StylistChatDto {
  @IsString()
  @IsNotEmpty()
  message!: string;

  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => ChatMessageInputDto)
  history?: ChatMessageInputDto[];
}

export class CritiqueOutfitDto {
  @IsArray()
  @IsString({ each: true })
  @IsNotEmpty()
  itemIds!: string[];

  @IsOptional()
  @IsString()
  occasion?: string;

  @IsOptional()
  temperatureC?: number;
}

