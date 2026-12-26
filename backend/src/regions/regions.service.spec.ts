import { jest } from '@jest/globals';
import { BadRequestException } from '@nestjs/common';
import { RegionsService } from './regions.service.js';

describe('RegionsService', () => {
  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('formats Indonesian region names cleanly and caches provinces', async () => {
    const fetchSpy = jest.spyOn(globalThis, 'fetch').mockResolvedValue({
      ok: true,
      json: async () => [
        { id: '32', name: 'JAWA BARAT' },
        { id: '31', name: 'DKI JAKARTA' },
        { id: '3174', name: 'KOTA JAKARTA SELATAN' },
      ],
    } as Response);

    const service = new RegionsService();
    const first = await service.getProvinces();
    const second = await service.getProvinces();

    expect(fetchSpy).toHaveBeenCalledTimes(1);
    expect(first).toEqual([
      { id: '31', name: 'DKI Jakarta' },
      { id: '32', name: 'Jawa Barat' },
      { id: '3174', name: 'Kota Jakarta Selatan' },
    ]);
    expect(second).toEqual(first);
  });

  it('rejects non-numeric region identifiers', async () => {
    const service = new RegionsService();
    await expect(service.getRegencies('invalid-id')).rejects.toThrow(
      BadRequestException,
    );
    await expect(service.getDistricts('../etc')).rejects.toThrow(
      BadRequestException,
    );
    await expect(service.getVillages('abc')).rejects.toThrow(
      BadRequestException,
    );
  });
});
