import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';

export const AI_MAX_MESSAGE_LENGTH = 1000;
export const AI_MAX_HISTORY_MESSAGES = 20;
export const AI_MAX_CRITIQUE_ITEMS = 10;

export class ChatMessageInputDto {
  @IsIn(['user', 'model', 'assistant'])
  role!: 'user' | 'model' | 'assistant';

  @IsString()
  @IsNotEmpty()
  @MaxLength(AI_MAX_MESSAGE_LENGTH)
  text!: string;
}

export class StylistChatDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(AI_MAX_MESSAGE_LENGTH)
  message!: string;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(AI_MAX_HISTORY_MESSAGES)
  @ValidateNested({ each: true })
  @Type(() => ChatMessageInputDto)
  history?: ChatMessageInputDto[];
}

export class CritiqueOutfitDto {
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(AI_MAX_CRITIQUE_ITEMS)
  @IsString({ each: true })
  @IsNotEmpty({ each: true })
  itemIds!: string[];

  @IsOptional()
  @IsString()
  @MaxLength(50)
  occasion?: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @Min(-30)
  @Max(60)
  temperatureC?: number;
}
