import { describe, expect, it, jest } from '@jest/globals';

import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

import { PaymentsController } from './payments.controller.js';

describe('PaymentsController', () => {
  const createMock = jest.fn<(...args: unknown[]) => Promise<unknown>>();
  const listMock = jest.fn<(...args: unknown[]) => Promise<unknown>>();
  const getMock = jest.fn<(...args: unknown[]) => Promise<unknown>>();
  const retryMock = jest.fn<(...args: unknown[]) => Promise<unknown>>();
  const syncMock = jest.fn<(...args: unknown[]) => Promise<unknown>>();
  const webhookMock = jest.fn<(...args: unknown[]) => Promise<unknown>>();

  const controller = new PaymentsController({
    createPaymentForOrder: createMock,
    listOrderPayments: listMock,
    getPaymentById: getMock,
    retryPayment: retryMock,
    syncPaymentStatus: syncMock,
    handleXenditWebhook: webhookMock,
  } as never);

  const req = {
    auth: { userId: 'user-1', sessionId: 'sess-1', role: 'CUSTOMER', tokenId: 'tok-1' },
  } as unknown as AuthenticatedRequest;

  it('delegates create, list, get, retry, sync, and webhook to PaymentsService', async () => {
    createMock.mockResolvedValue({ id: 'pay-1' });
    listMock.mockResolvedValue([{ id: 'pay-1' }]);
    getMock.mockResolvedValue({ id: 'pay-1' });
    retryMock.mockResolvedValue({ id: 'pay-2' });
    syncMock.mockResolvedValue({ id: 'pay-2', status: 'PAID' });
    webhookMock.mockResolvedValue({ received: true, processed: true });

    await expect(
      controller.createPaymentForOrder('order-1', req, { channelGroup: 'VA' }),
    ).resolves.toEqual({ id: 'pay-1' });
    expect(createMock).toHaveBeenCalledWith('user-1', 'order-1', {
      channelGroup: 'VA',
    });

    await expect(controller.listOrderPayments('order-1', req)).resolves.toEqual([
      { id: 'pay-1' },
    ]);
    expect(listMock).toHaveBeenCalledWith('user-1', 'order-1');

    await expect(controller.getPaymentById('pay-1', req)).resolves.toEqual({
      id: 'pay-1',
    });
    expect(getMock).toHaveBeenCalledWith('user-1', 'pay-1');

    await expect(
      controller.retryPayment('pay-1', req, { channelGroup: 'QRIS' }),
    ).resolves.toEqual({ id: 'pay-2' });
    expect(retryMock).toHaveBeenCalledWith('user-1', 'pay-1', {
      channelGroup: 'QRIS',
    });

    await expect(controller.syncPaymentStatus('pay-2', req)).resolves.toEqual({
      id: 'pay-2',
      status: 'PAID',
    });
    expect(syncMock).toHaveBeenCalledWith('user-1', 'pay-2');

    await expect(
      controller.handleXenditWebhook({ event: 'payment_session.completed', data: {} }),
    ).resolves.toEqual({ received: true, processed: true });
    expect(webhookMock).toHaveBeenCalledWith({
      event: 'payment_session.completed',
      data: {},
    });

    expect(controller.paymentReturnSuccess()).toContain('Payment Submitted');
    expect(controller.paymentReturnCancel()).toContain('Payment Not Completed');
    expect(controller.paymentReturnFailure()).toContain('Payment Not Completed');
  });
});
