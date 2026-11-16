import { Injectable } from '@nestjs/common';
import { createHash, randomBytes } from 'node:crypto';

export interface GeneratedToken {
    raw: string;
    hash: string;
}

@Injectable()
export class TokenService {
    generateOpaqueToken(byteLength = 32): GeneratedToken {
        const raw = randomBytes(byteLength).toString('base64url');
        const hash = this.hash(raw);

        return {
            raw,
            hash,
        };
    }

    hash(token: string): string {
        return createHash('sha256')
            .update(token, 'utf8')
            .digest('hex');
    }
}