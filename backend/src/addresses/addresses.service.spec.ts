import { jest } from '@jest/globals';
import { AddressesService } from './addresses.service.js';

describe('AddressesService', () => {
  let service: AddressesService;
  let mockPrisma: any;

  beforeEach(() => {
    mockPrisma = {
      userAddress: {
        findMany: jest.fn(),
        findFirst: jest.fn(),
        count: jest.fn(),
        create: jest.fn(),
        update: jest.fn(),
        updateMany: jest.fn(),
        delete: jest.fn(),
      },
      $transaction: jest.fn(async (cb) => cb(mockPrisma)),
    };

    service = new AddressesService(mockPrisma);
  });

  it('getUserAddresses returns addresses ordered by isDefault and createdAt', async () => {
    mockPrisma.userAddress.findMany.mockResolvedValue([
      { id: 'addr-1', isDefault: true, label: 'Home' },
      { id: 'addr-2', isDefault: false, label: 'Office' },
    ]);

    const result = await service.getUserAddresses('user-1');

    expect(result).toHaveLength(2);
    expect(mockPrisma.userAddress.findMany).toHaveBeenCalledWith({
      where: { userId: 'user-1' },
      orderBy: [{ isDefault: 'desc' }, { createdAt: 'desc' }],
    });
  });

  it('createAddress sets isDefault true if first address', async () => {
    mockPrisma.userAddress.count.mockResolvedValue(0);
    mockPrisma.userAddress.create.mockResolvedValue({
      id: 'addr-new',
      userId: 'user-1',
      recipientName: 'Febriyan',
      isDefault: true,
    });

    const result = await service.createAddress('user-1', {
      recipientName: 'Febriyan',
      phoneNumber: '08123456789',
      streetAddress: 'Jl. Sudirman No. 1',
      city: 'Jakarta',
      province: 'DKI Jakarta',
      postalCode: '10220',
    });

    expect(result.isDefault).toBe(true);
    expect(mockPrisma.userAddress.create).toHaveBeenCalledWith({
      data: expect.objectContaining({
        isDefault: true,
        recipientName: 'Febriyan',
      }),
    });
  });

  it('setDefaultAddress updates existing defaults to false and target to true', async () => {
    mockPrisma.userAddress.findFirst.mockResolvedValue({
      id: 'addr-2',
      userId: 'user-1',
    });
    mockPrisma.userAddress.update.mockResolvedValue({
      id: 'addr-2',
      isDefault: true,
    });

    const result = await service.setDefaultAddress('user-1', 'addr-2');

    expect(mockPrisma.userAddress.updateMany).toHaveBeenCalledWith({
      where: { userId: 'user-1', isDefault: true },
      data: { isDefault: false },
    });
    expect(mockPrisma.userAddress.update).toHaveBeenCalledWith({
      where: { id: 'addr-2' },
      data: { isDefault: true },
    });
    expect(result.isDefault).toBe(true);
  });
});
