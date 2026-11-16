import { jest } from '@jest/globals';

import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

import { GenerateOutfitsDto } from './dto/generate-outfits.dto.js';
import { RecommendationsController } from './recommendations.controller.js';
import type { RecommendationsService } from './recommendations.service.js';

describe('RecommendationsController', () => {
  let controller: RecommendationsController;

  const mockService = {
    generateOutfits: jest.fn(),
    getWardrobeGaps: jest.fn(),
  } as unknown as RecommendationsService;

  const mockReq = {
    auth: {
      userId: 'user-xyz',
    },
  } as AuthenticatedRequest;

  beforeEach(() => {
    jest.clearAllMocks();
    controller = new RecommendationsController(mockService);
  });

  it('delegates outfit generation to service with authenticated userId', async () => {
    const dto = new GenerateOutfitsDto();
    (mockService.generateOutfits as any).mockResolvedValue({
      recommendations: [],
    });

    const response = await controller.generateOutfits(mockReq, dto);

    expect(mockService.generateOutfits).toHaveBeenCalledWith('user-xyz', dto);
    expect(response).toEqual({ recommendations: [] });
  });

  it('delegates wardrobe gap analysis to service with authenticated userId', async () => {
    (mockService.getWardrobeGaps as any).mockResolvedValue({
      totalItems: 0,
      summary: 'empty',
    });

    const response = await controller.getWardrobeGaps(mockReq);

    expect(mockService.getWardrobeGaps).toHaveBeenCalledWith('user-xyz');
    expect(response).toEqual({ totalItems: 0, summary: 'empty' });
  });
});

