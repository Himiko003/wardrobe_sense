import { TokenService } from './token.service.js';

describe('TokenService', () => {
    it('generates a random token and deterministic hash', () => {
        const service = new TokenService();

        const first = service.generateOpaqueToken();
        const second = service.generateOpaqueToken();

        expect(first.raw).not.toBe(second.raw);
        expect(first.hash).not.toBe(second.hash);

        expect(first.raw).toBeTruthy();
        expect(second.raw).toBeTruthy();

        expect(first.hash).toHaveLength(64);
        expect(second.hash).toHaveLength(64);

        expect(service.hash(first.raw)).toBe(first.hash);
        expect(service.hash(second.raw)).toBe(second.hash);
    });
});