import {
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';

import { PrismaService } from '../database/prisma.service.js';

export interface UserProfileResult {
  firstName: string | null;
  lastName: string | null;
  displayName: string | null;
  avatarObjectKey: string | null;
  onboardingCompletedAt: Date | null;
}

@Injectable()
export class UsersService {
  constructor(
    private readonly prisma: PrismaService,
  ) {}

  async getProfile(
    userId: string,
  ): Promise<UserProfileResult> {
    const profile =
      await this.prisma.userProfile.findUnique({
        where: {
          userId,
        },
        select: {
          firstName: true,
          lastName: true,
          displayName: true,
          avatarObjectKey: true,
          onboardingCompletedAt: true,
        },
      });

    if (!profile) {
      throw new NotFoundException(
        'User profile not found.',
      );
    }

    return profile;
  }

  async updateProfile(
    userId: string,
    input: {
      firstName?: string;
      lastName?: string;
      displayName?: string;
    },
  ): Promise<UserProfileResult> {
    const data = {
      ...(input.firstName !== undefined
        ? {
            firstName:
              this.normalizeOptionalText(
                input.firstName,
              ),
          }
        : {}),
      ...(input.lastName !== undefined
        ? {
            lastName:
              this.normalizeOptionalText(
                input.lastName,
              ),
          }
        : {}),
      ...(input.displayName !== undefined
        ? {
            displayName:
              this.normalizeOptionalText(
                input.displayName,
              ),
          }
        : {}),
    };

    const profile =
      await this.prisma.userProfile.upsert({
        where: {
          userId,
        },
        create: {
          userId,
          ...data,
        },
        update: data,
        select: {
          firstName: true,
          lastName: true,
          displayName: true,
          avatarObjectKey: true,
          onboardingCompletedAt: true,
        },
      });

    return profile;
  }

  async completeOnboarding(
    userId: string,
  ): Promise<UserProfileResult> {
    const user =
      await this.prisma.user.findUnique({
        where: {
          id: userId,
        },
        select: {
          id: true,
          status: true,
        },
      });

    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException(
        'User is no longer active.',
      );
    }

    const profile =
      await this.prisma.userProfile.upsert({
        where: {
          userId,
        },
        create: {
          userId,
          onboardingCompletedAt: new Date(),
        },
        update: {
          onboardingCompletedAt: new Date(),
        },
        select: {
          firstName: true,
          lastName: true,
          displayName: true,
          avatarObjectKey: true,
          onboardingCompletedAt: true,
        },
      });

    return profile;
  }

  private normalizeOptionalText(
    value: string,
  ): string | null {
    const normalized = value.trim();

    return normalized.length > 0
      ? normalized
      : null;
  }
}