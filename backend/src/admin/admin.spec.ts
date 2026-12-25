import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  type ExecutionContext,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { jest } from '@jest/globals';

import { RolesGuard } from '../auth/security/roles.guard.js';
import type { PrismaService } from '../database/prisma.service.js';
import type { StorageService } from '../storage/storage.service.js';
import {
  OrderStatus,
  ProductStatus,
  UserRole,
} from '../generated/prisma/client.js';
import { AdminController } from './admin.controller.js';
import { AdminService } from './admin.service.js';

function createExecutionContext(
  handler: (...args: unknown[]) => unknown,
  role: string,
): ExecutionContext {
  return {
    getHandler: () => handler,
    getClass: () => AdminController,
    switchToHttp: () => ({
      getRequest: () => ({
        auth: { userId: 'actor-1', role },
      }),
    }),
  } as unknown as ExecutionContext;
}

describe('Admin Module RBAC & Service (Phase 13)', () => {
  const reflector = new Reflector();
  const guard = new RolesGuard(reflector);

  const prisma = {
    order: {
      findMany: jest.fn<(...args: unknown[]) => Promise<unknown[]>>(),
      findUnique: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
    },
    user: {
      count: jest.fn<(...args: unknown[]) => Promise<number>>(),
      findMany: jest.fn<(...args: unknown[]) => Promise<unknown[]>>(),
    },
    productVariant: {
      findMany: jest.fn<(...args: unknown[]) => Promise<unknown[]>>(),
      findFirst: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      create: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      update: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      delete: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
    },
    product: {
      findMany: jest.fn<(...args: unknown[]) => Promise<unknown[]>>(),
      findUnique: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      update: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      delete: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
    },
    brand: {
      findMany: jest.fn<(...args: unknown[]) => Promise<unknown[]>>(),
      findFirst: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      findUnique: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      create: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      update: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      delete: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
    },
    category: {
      findMany: jest.fn<(...args: unknown[]) => Promise<unknown[]>>(),
      findFirst: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      findUnique: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      create: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      update: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      delete: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
    },
    voucher: {
      findMany: jest.fn<(...args: unknown[]) => Promise<unknown[]>>(),
      findUnique: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      create: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      update: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
      delete: jest.fn<(...args: unknown[]) => Promise<unknown>>(),
    },
  };

  const storageService = {
    storeFile: jest.fn(async (_buf: Buffer, key: string) => ({
      objectKey: key,
      publicUrl: `http://localhost:3000/uploads/${key}`,
    })),
  } as unknown as StorageService;

  let service: AdminService;

  beforeEach(() => {
    jest.clearAllMocks();
    service = new AdminService(
      prisma as unknown as PrismaService,
      storageService,
    );
  });

  describe('RolesGuard RBAC Enforcement', () => {
    it('rejects CUSTOMER with 403 Forbidden on every admin endpoint', () => {
      const handlers = [
        AdminController.prototype.getSummary,
        AdminController.prototype.listOrders,
        AdminController.prototype.getOrderDetail,
        AdminController.prototype.listProducts,
        AdminController.prototype.createProduct,
        AdminController.prototype.updateProduct,
        AdminController.prototype.deleteProduct,
        AdminController.prototype.createVariant,
        AdminController.prototype.updateVariant,
        AdminController.prototype.deleteVariant,
        AdminController.prototype.listBrands,
        AdminController.prototype.createBrand,
        AdminController.prototype.updateBrand,
        AdminController.prototype.deleteBrand,
        AdminController.prototype.listCategories,
        AdminController.prototype.createCategory,
        AdminController.prototype.updateCategory,
        AdminController.prototype.deleteCategory,
        AdminController.prototype.listVouchers,
        AdminController.prototype.createVoucher,
        AdminController.prototype.updateVoucher,
        AdminController.prototype.deleteVoucher,
        AdminController.prototype.listUsers,
      ];

      for (const handler of handlers) {
        expect(() =>
          guard.canActivate(
            createExecutionContext(
              handler as (...args: unknown[]) => unknown,
              UserRole.CUSTOMER,
            ),
          ),
        ).toThrow(ForbiddenException);
      }
    });

    it('allows ADMIN on all admin endpoints', () => {
      expect(
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.getSummary as (...args: unknown[]) => unknown,
            UserRole.ADMIN,
          ),
        ),
      ).toBe(true);
      expect(
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.listUsers as (...args: unknown[]) => unknown,
            UserRole.ADMIN,
          ),
        ),
      ).toBe(true);
      expect(
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.createProduct as (...args: unknown[]) => unknown,
            UserRole.ADMIN,
          ),
        ),
      ).toBe(true);
    });

    it('allows FULFILLMENT_MANAGER on summary/orders but rejects catalog writes & users', () => {
      expect(
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.getSummary as (...args: unknown[]) => unknown,
            UserRole.FULFILLMENT_MANAGER,
          ),
        ),
      ).toBe(true);
      expect(
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.listOrders as (...args: unknown[]) => unknown,
            UserRole.FULFILLMENT_MANAGER,
          ),
        ),
      ).toBe(true);
      expect(() =>
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.createProduct as (...args: unknown[]) => unknown,
            UserRole.FULFILLMENT_MANAGER,
          ),
        ),
      ).toThrow(ForbiddenException);
      expect(() =>
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.listUsers as (...args: unknown[]) => unknown,
            UserRole.FULFILLMENT_MANAGER,
          ),
        ),
      ).toThrow(ForbiddenException);
    });

    it('allows CATALOG_MANAGER on products/variants but rejects orders & users', () => {
      expect(
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.createProduct as (...args: unknown[]) => unknown,
            UserRole.CATALOG_MANAGER,
          ),
        ),
      ).toBe(true);
      expect(() =>
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.listOrders as (...args: unknown[]) => unknown,
            UserRole.CATALOG_MANAGER,
          ),
        ),
      ).toThrow(ForbiddenException);
      expect(() =>
        guard.canActivate(
          createExecutionContext(
            AdminController.prototype.listUsers as (...args: unknown[]) => unknown,
            UserRole.CATALOG_MANAGER,
          ),
        ),
      ).toThrow(ForbiddenException);
    });
  });

  describe('AdminService', () => {
    it('aggregates simulated revenue only from paid/fulfilled orders and flags low stock variants', async () => {
      prisma.order.findMany.mockResolvedValue([
        {
          id: 'o-1',
          orderNumber: 'WS-001',
          status: OrderStatus.PAID,
          totalAmount: '500000',
          currency: 'IDR',
          createdAt: new Date('2026-12-19T10:00:00Z'),
          user: { email: 'a@example.com', profile: { displayName: 'Aria' } },
          shipment: null,
        },
        {
          id: 'o-2',
          orderNumber: 'WS-002',
          status: OrderStatus.PENDING_PAYMENT,
          totalAmount: '900000',
          currency: 'IDR',
          createdAt: new Date('2026-12-19T09:00:00Z'),
          user: { email: 'b@example.com', profile: null },
          shipment: null,
        },
        {
          id: 'o-3',
          orderNumber: 'WS-003',
          status: OrderStatus.CANCELLED,
          totalAmount: '300000',
          currency: 'IDR',
          createdAt: new Date('2026-12-18T09:00:00Z'),
          user: { email: 'c@example.com', profile: null },
          shipment: null,
        },
      ]);
      prisma.user.count.mockResolvedValue(12);
      prisma.productVariant.findMany.mockResolvedValue([
        {
          id: 'v-low',
          sku: 'WS-LOW-S',
          size: 'S',
          inventoryQuantity: 4,
          reservedQuantity: 2,
          product: { id: 'p-1', name: 'Sage Linen Shirt' },
        },
        {
          id: 'v-ok',
          sku: 'WS-OK-M',
          size: 'M',
          inventoryQuantity: 20,
          reservedQuantity: 1,
          product: { id: 'p-1', name: 'Sage Linen Shirt' },
        },
      ]);

      const summary = await service.getSummary();

      expect(summary.totalOrders).toBe(3);
      expect(summary.activeOrdersCount).toBe(2);
      expect(summary.simulatedRevenue).toBe(500000);
      expect(summary.totalUsers).toBe(12);
      expect(summary.lowStockCount).toBe(1);
      expect(summary.lowStockVariants[0].availableStock).toBe(2);
      expect(summary.ordersByStatus[OrderStatus.PAID]).toBe(1);
      expect(summary.ordersByStatus[OrderStatus.PENDING_PAYMENT]).toBe(1);
    });

    it('lists users without selecting passwordHash or sensitive tokens', async () => {
      prisma.user.findMany.mockResolvedValue([
        {
          id: 'u-1',
          email: 'customer@example.com',
          role: UserRole.CUSTOMER,
          status: 'ACTIVE',
          emailVerifiedAt: new Date(),
          createdAt: new Date('2026-12-01T00:00:00Z'),
          profile: {
            displayName: 'Maya',
            firstName: 'Maya',
            lastName: null,
            onboardingCompletedAt: new Date(),
          },
          _count: { orders: 2, wardrobeItems: 8 },
        },
      ]);

      const users = await service.listUsers({});

      const callArg = prisma.user.findMany.mock.calls[0]?.[0] as {
        select: Record<string, unknown>;
      };
      expect(callArg.select).not.toHaveProperty('passwordHash');
      expect(callArg.select).not.toHaveProperty('sessions');
      expect(users[0]).toMatchObject({
        email: 'customer@example.com',
        ordersCount: 2,
        wardrobeItemsCount: 8,
        emailVerified: true,
        onboardingCompleted: true,
      });
    });

    it('toggles product status cleanly via updateProduct', async () => {
      prisma.product.findUnique.mockResolvedValue({
        id: 'p-1',
        status: ProductStatus.DRAFT,
        publishedAt: null,
      });
      prisma.product.update.mockResolvedValue({
        id: 'p-1',
        status: ProductStatus.PUBLISHED,
        price: '450000',
      });

      const updated = await service.updateProduct('p-1', {
        status: ProductStatus.PUBLISHED,
      });

      expect(updated.status).toBe(ProductStatus.PUBLISHED);
      expect(updated.price).toBe(450000);
    });

    it('rejects duplicate size and color when creating a variant', async () => {
      prisma.product.findUnique.mockResolvedValue({ id: 'p-1' });
      prisma.productVariant.findFirst.mockResolvedValue({
        id: 'v-existing',
        sku: 'BAJU-M-1',
        size: 'M',
      });

      await expect(
        service.createVariant('p-1', {
          sku: 'BAJU-M-2',
          size: 'm',
          color: 'Ivory',
          inventoryQuantity: 5,
        }),
      ).rejects.toThrow(ConflictException);
      expect(prisma.productVariant.create).not.toHaveBeenCalled();
    });

    it('enforces safe delete rules on variants (must be disabled, unreserved, and unused)', async () => {
      prisma.productVariant.findFirst.mockResolvedValueOnce({
        id: 'v-1',
        isAvailable: true,
        reservedQuantity: 0,
        _count: { orderItems: 0 },
      });
      await expect(service.deleteVariant('p-1', 'v-1')).rejects.toThrow(
        BadRequestException,
      );

      prisma.productVariant.findFirst.mockResolvedValueOnce({
        id: 'v-1',
        isAvailable: false,
        reservedQuantity: 1,
        _count: { orderItems: 0 },
      });
      await expect(service.deleteVariant('p-1', 'v-1')).rejects.toThrow(
        ConflictException,
      );

      prisma.productVariant.findFirst.mockResolvedValueOnce({
        id: 'v-1',
        isAvailable: false,
        reservedQuantity: 0,
        _count: { orderItems: 2 },
      });
      await expect(service.deleteVariant('p-1', 'v-1')).rejects.toThrow(
        ConflictException,
      );

      prisma.productVariant.findFirst.mockResolvedValueOnce({
        id: 'v-1',
        isAvailable: false,
        reservedQuantity: 0,
        _count: { orderItems: 0 },
      });
      prisma.productVariant.delete.mockResolvedValueOnce({ id: 'v-1' });
      const res = await service.deleteVariant('p-1', 'v-1');
      expect(res).toEqual({ deleted: true, id: 'v-1' });
      expect(prisma.productVariant.delete).toHaveBeenCalledWith({
        where: { id: 'v-1' },
      });
    });

    it('enforces safe delete rules on products (must be archived, unreserved, and unused)', async () => {
      prisma.product.findUnique.mockResolvedValueOnce({
        id: 'p-1',
        status: ProductStatus.PUBLISHED,
        variants: [],
        _count: { orderItems: 0 },
      });
      await expect(service.deleteProduct('p-1')).rejects.toThrow(
        BadRequestException,
      );

      prisma.product.findUnique.mockResolvedValueOnce({
        id: 'p-1',
        status: ProductStatus.ARCHIVED,
        variants: [{ reservedQuantity: 1 }],
        _count: { orderItems: 0 },
      });
      await expect(service.deleteProduct('p-1')).rejects.toThrow(
        ConflictException,
      );

      prisma.product.findUnique.mockResolvedValueOnce({
        id: 'p-1',
        status: ProductStatus.ARCHIVED,
        variants: [{ reservedQuantity: 0 }],
        _count: { orderItems: 1 },
      });
      await expect(service.deleteProduct('p-1')).rejects.toThrow(
        ConflictException,
      );

      prisma.product.findUnique.mockResolvedValueOnce({
        id: 'p-1',
        status: ProductStatus.ARCHIVED,
        variants: [{ reservedQuantity: 0 }],
        _count: { orderItems: 0 },
      });
      prisma.product.delete.mockResolvedValueOnce({ id: 'p-1' });
      const res = await service.deleteProduct('p-1');
      expect(res).toEqual({ deleted: true, id: 'p-1' });
      expect(prisma.product.delete).toHaveBeenCalledWith({
        where: { id: 'p-1' },
      });
    });

    it('rejects duplicate brand and blocks deleting brands used by products', async () => {
      prisma.brand.findFirst.mockResolvedValueOnce({
        id: 'b-1',
        name: 'Aesthetic Works',
      });
      await expect(
        service.createBrand({ name: 'aesthetic works' }),
      ).rejects.toThrow(ConflictException);
      expect(prisma.brand.create).not.toHaveBeenCalled();

      prisma.brand.findUnique.mockResolvedValueOnce({
        id: 'b-1',
        name: 'Aesthetic Works',
        _count: { products: 3 },
      });
      await expect(service.deleteBrand('b-1')).rejects.toThrow(
        ConflictException,
      );

      prisma.brand.findUnique.mockResolvedValueOnce({
        id: 'b-2',
        name: 'Unused Brand',
        _count: { products: 0 },
      });
      prisma.brand.delete.mockResolvedValueOnce({ id: 'b-2' });
      await expect(service.deleteBrand('b-2')).resolves.toEqual({
        deleted: true,
        id: 'b-2',
      });
    });

    it('rejects duplicate category and blocks deleting categories with products or children', async () => {
      prisma.category.findFirst.mockResolvedValueOnce({
        id: 'c-1',
        name: 'Tops & Shirts',
      });
      await expect(
        service.createCategory({ name: 'Tops & Shirts' }),
      ).rejects.toThrow(ConflictException);
      expect(prisma.category.create).not.toHaveBeenCalled();

      prisma.category.findUnique.mockResolvedValueOnce({
        id: 'c-1',
        name: 'Tops & Shirts',
        _count: { products: 2, children: 0 },
      });
      await expect(service.deleteCategory('c-1')).rejects.toThrow(
        ConflictException,
      );

      prisma.category.findUnique.mockResolvedValueOnce({
        id: 'c-2',
        name: 'Parent Cat',
        _count: { products: 0, children: 1 },
      });
      await expect(service.deleteCategory('c-2')).rejects.toThrow(
        ConflictException,
      );

      prisma.category.findUnique.mockResolvedValueOnce({
        id: 'c-3',
        name: 'Empty Cat',
        _count: { products: 0, children: 0 },
      });
      prisma.category.delete.mockResolvedValueOnce({ id: 'c-3' });
      await expect(service.deleteCategory('c-3')).resolves.toEqual({
        deleted: true,
        id: 'c-3',
      });
    });

    it('rejects duplicate voucher codes and blocks deleting redeemed vouchers', async () => {
      prisma.voucher.findUnique.mockResolvedValueOnce({ id: 'v-1' });
      await expect(
        service.createVoucher({
          code: 'ws15',
          type: 'PERCENT',
          value: 15,
        }),
      ).rejects.toThrow(ConflictException);
      expect(prisma.voucher.create).not.toHaveBeenCalled();

      prisma.voucher.findUnique.mockResolvedValueOnce({
        id: 'v-1',
        usedCount: 2,
        _count: { redemptions: 2 },
      });
      await expect(service.deleteVoucher('v-1')).rejects.toThrow(
        ConflictException,
      );

      prisma.voucher.findUnique.mockResolvedValueOnce({
        id: 'v-2',
        usedCount: 0,
        _count: { redemptions: 0 },
      });
      prisma.voucher.delete.mockResolvedValueOnce({ id: 'v-2' });
      await expect(service.deleteVoucher('v-2')).resolves.toEqual({
        deleted: true,
        id: 'v-2',
      });
    });
  });
});
