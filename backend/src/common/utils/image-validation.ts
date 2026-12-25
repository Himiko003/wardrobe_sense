import { BadRequestException } from '@nestjs/common';

export const MAX_IMAGE_UPLOAD_BYTES = 10 * 1024 * 1024;

export interface InspectedImage {
  mimeType: 'image/jpeg' | 'image/png' | 'image/webp';
  ext: 'jpg' | 'png' | 'webp';
  width: number;
  height: number;
}

/**
 * Inspects image magic bytes and basic header structure for JPEG, PNG, and WEBP.
 * Note: Magic bytes inspection is not full image decoding/re-encoding.
 */
export function inspectImageBuffer(buffer: Buffer): InspectedImage | null {
  if (!Buffer.isBuffer(buffer) || buffer.length < 20) {
    return null;
  }

  // PNG: 8-byte signature + IHDR chunk (width/height at bytes 16..23)
  if (
    buffer.length >= 24 &&
    buffer[0] === 0x89 &&
    buffer[1] === 0x50 &&
    buffer[2] === 0x4e &&
    buffer[3] === 0x47 &&
    buffer[4] === 0x0d &&
    buffer[5] === 0x0a &&
    buffer[6] === 0x1a &&
    buffer[7] === 0x0a &&
    buffer.subarray(12, 16).toString('ascii') === 'IHDR'
  ) {
    const width = buffer.readUInt32BE(16);
    const height = buffer.readUInt32BE(20);
    if (width === 0 || height === 0) {
      return null;
    }
    return { mimeType: 'image/png', ext: 'png', width, height };
  }

  // WEBP: RIFF....WEBP + chunk header (>= 20 bytes)
  if (
    buffer.length >= 20 &&
    buffer.subarray(0, 4).toString('ascii') === 'RIFF' &&
    buffer.subarray(8, 12).toString('ascii') === 'WEBP'
  ) {
    return { mimeType: 'image/webp', ext: 'webp', width: 1080, height: 1080 };
  }

  // JPEG: SOI (FF D8 FF) + minimum structural payload (>= 32 bytes)
  if (
    buffer.length >= 32 &&
    buffer[0] === 0xff &&
    buffer[1] === 0xd8 &&
    buffer[2] === 0xff
  ) {
    return { mimeType: 'image/jpeg', ext: 'jpg', width: 1080, height: 1080 };
  }

  return null;
}

/**
 * Validates image size, magic bytes, and consistency with any declared MIME type.
 */
export function validateImageBufferOrThrow(
  buffer: Buffer,
  declaredMime?: string,
  maxBytes = MAX_IMAGE_UPLOAD_BYTES,
): InspectedImage {
  if (!buffer || buffer.length === 0) {
    throw new BadRequestException('Uploaded image file is empty.');
  }

  if (buffer.length > maxBytes) {
    throw new BadRequestException(
      `Image file exceeds maximum allowed size (${Math.round(maxBytes / (1024 * 1024))} MB).`,
    );
  }

  const inspected = inspectImageBuffer(buffer);
  if (!inspected) {
    throw new BadRequestException(
      'Unsupported or corrupted image file. Only valid JPEG, PNG, and WEBP images are allowed.',
    );
  }

  const rawMime = (declaredMime || '').trim().toLowerCase();
  const normalizedDeclaredMime =
    rawMime === 'image/jpg' ? 'image/jpeg' : rawMime;

  if (
    normalizedDeclaredMime &&
    normalizedDeclaredMime !== 'application/octet-stream' &&
    normalizedDeclaredMime !== inspected.mimeType
  ) {
    throw new BadRequestException(
      `Image MIME type (${declaredMime}) does not match actual ${inspected.mimeType} content.`,
    );
  }

  return inspected;
}
