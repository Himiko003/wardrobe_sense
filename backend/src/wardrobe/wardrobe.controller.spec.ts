import { jest } from '@jest/globals';

import type { FastifyRequest } from 'fastify';

import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

import { WardrobeController } from './wardrobe.controller.js';

describe('WardrobeController', () => {
  const wardrobeService = {
    create: jest.fn(),
    findMany: jest.fn(),
    findOne: jest.fn(),
    update: jest.fn(),
    archive: jest.fn(),
    restore: jest.fn(),
    recordWear: jest.fn(),
    getWearHistory: jest.fn(),
  };

  let controller: WardrobeController;

  beforeEach(() => {
    jest.clearAllMocks();
    controller = new WardrobeController(
      wardrobeService as never,
    );
  });

  function requestFor(userId: string): AuthenticatedRequest {
    return {
      auth: {
        userId,
        sessionId: 'session-1',
        role: 'CUSTOMER',
        tokenId: 'token-1',
      },
    } as AuthenticatedRequest;
  }

  it('passes the authenticated user to create', async () => {
    const input = {
      name: 'White Oxford Shirt',
    };

    wardrobeService.create.mockResolvedValue({
      id: 'item-1',
    });

    await controller.create(
      requestFor('user-a'),
      input as never,
    );

    expect(wardrobeService.create).toHaveBeenCalledWith(
      'user-a',
      input,
    );
  });

  it('passes the authenticated user to update', async () => {
    const input = {
      name: 'Updated Shirt',
    };

    await controller.update(
      requestFor('user-a'),
      'item-1',
      input as never,
    );

    expect(wardrobeService.update).toHaveBeenCalledWith(
      'user-a',
      'item-1',
      input,
    );
  });

  it('passes the authenticated user to wear tracking', async () => {
    const input = {
      occasion: 'CAMPUS',
    };

    await controller.recordWear(
      requestFor('user-a'),
      'item-1',
      input as never,
    );

    expect(
      wardrobeService.recordWear,
    ).toHaveBeenCalledWith(
      'user-a',
      'item-1',
      input,
    );
  });

  it('passes the authenticated user to archive', async () => {
    await controller.archive(
      requestFor('user-a'),
      'item-1',
    );

    expect(
      wardrobeService.archive,
    ).toHaveBeenCalledWith(
      'user-a',
      'item-1',
    );
  });
});