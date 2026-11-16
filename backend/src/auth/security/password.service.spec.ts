import { PasswordService } from './password.service.js';

describe('PasswordService', () => {
    it('hashes and verifies a password', async () => {
        const service = new PasswordService();

        const password = 'Wardrobe-Sense-Test-Password-123!';

        const hash = await service.hash(password);

        expect(hash).not.toBe(password);
        expect(hash).toContain('$argon2id$');

        await expect(
            service.verify(hash, password),
        ).resolves.toBe(true);

        await expect(
            service.verify(hash, 'WrongPassword'),
        ).resolves.toBe(false);
    });
});