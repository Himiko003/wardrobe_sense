import { useCallback, useEffect, useState } from 'react';
import { RefreshCw, Search, Truck } from 'lucide-react';
import { adminApi, ApiError } from '../lib/api';
import { formatCurrency, formatDateTime, formatLabel } from '../lib/format';
import type {
  AdminOrderDetail,
  AdminOrderListItem,
  OrderStatus,
  ShipmentStatus,
  UserRole,
} from '../lib/types';
import {
  Button,
  Drawer,
  EmptyState,
  ErrorBanner,
  SkeletonRows,
  StatusBadge,
} from '../components/ui';

const ORDER_FILTERS: Array<{ value: '' | OrderStatus; label: string }> = [
  { value: '', label: 'All' },
  { value: 'PENDING_PAYMENT', label: 'Pending Payment' },
  { value: 'PAID', label: 'Paid' },
  { value: 'PROCESSING', label: 'Processing' },
  { value: 'PACKED', label: 'Packed' },
  { value: 'SHIPPED', label: 'Shipped' },
  { value: 'DELIVERED', label: 'Delivered' },
  { value: 'CANCELLED', label: 'Cancelled' },
];

const NEXT_SHIPMENT_STATUS: Record<ShipmentStatus, ShipmentStatus[]> = {
  PENDING: ['PROCESSING', 'CANCELLED'],
  PROCESSING: ['PACKED', 'CANCELLED'],
  PACKED: ['SHIPPED'],
  SHIPPED: ['DELIVERED'],
  DELIVERED: [],
  CANCELLED: [],
};

function generateSimulatedResi(order: AdminOrderDetail): string {
  const paidRef =
    order.payments.find((p) => p.status === 'PAID')?.referenceId ??
    order.payments[0]?.referenceId;
  if (paidRef && /^WS-PAY-/i.test(paidRef)) {
    return paidRef.replace(/^WS-PAY-/i, 'WS-SIM-').toUpperCase();
  }
  const cleanOrder = order.orderNumber.replace(/[^A-Z0-9]/gi, '').slice(-8);
  const rand = Math.random().toString(36).slice(2, 6).toUpperCase();
  return `WS-SIM-${cleanOrder}-${rand}`;
}

export function OrdersPage({
  token,
  userRole,
  initialOrderId,
  onClearInitialOrder,
  onUnauthorized,
}: {
  token: string;
  userRole: UserRole;
  initialOrderId: string | null;
  onClearInitialOrder: () => void;
  onUnauthorized: () => void;
}) {
  const canFulfill = userRole === 'ADMIN' || userRole === 'FULFILLMENT_MANAGER';
  const [statusFilter, setStatusFilter] = useState<'' | OrderStatus>('');
  const [query, setQuery] = useState('');
  const [orders, setOrders] = useState<AdminOrderListItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [selectedOrderId, setSelectedOrderId] = useState<string | null>(
    initialOrderId,
  );
  const [detail, setDetail] = useState<AdminOrderDetail | null>(null);
  const [detailLoading, setDetailLoading] = useState(false);
  const [detailError, setDetailError] = useState<string | null>(null);

  const [nextStatus, setNextStatus] = useState<ShipmentStatus>('PROCESSING');
  const [trackingNumber, setTrackingNumber] = useState('');
  const [location, setLocation] = useState('Jakarta Fulfillment Hub');
  const [note, setNote] = useState('');
  const [mutating, setMutating] = useState(false);
  const [actionFeedback, setActionFeedback] = useState<string | null>(null);

  const loadOrders = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const data = await adminApi.listOrders(token, {
        status: statusFilter || undefined,
        q: query,
      });
      setOrders(data);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) {
        onUnauthorized();
        return;
      }
      setError(err instanceof Error ? err.message : 'Unable to load orders.');
    } finally {
      setLoading(false);
    }
  }, [token, statusFilter, query, onUnauthorized]);

  const loadDetail = useCallback(
    async (orderId: string) => {
      setDetailLoading(true);
      setDetailError(null);
      setActionFeedback(null);
      try {
        const data = await adminApi.getOrderDetail(token, orderId);
        setDetail(data);
        setTrackingNumber(
          data.shipment?.trackingNumber?.trim() || generateSimulatedResi(data),
        );
        const options = data.shipment
          ? NEXT_SHIPMENT_STATUS[data.shipment.status]
          : [];
        if (options.length > 0) {
          setNextStatus(options[0]);
        }
      } catch (err) {
        if (err instanceof ApiError && err.status === 401) {
          onUnauthorized();
          return;
        }
        setDetailError(
          err instanceof Error ? err.message : 'Unable to load order detail.',
        );
      } finally {
        setDetailLoading(false);
      }
    },
    [token, onUnauthorized],
  );

  useEffect(() => {
    void loadOrders();
  }, [loadOrders]);

  useEffect(() => {
    if (selectedOrderId) {
      void loadDetail(selectedOrderId);
    }
  }, [selectedOrderId, loadDetail]);

  async function handleInitShipment() {
    if (!detail) return;
    setMutating(true);
    setDetailError(null);
    setActionFeedback(null);
    try {
      await adminApi.createShipment(token, detail.id);
      setActionFeedback('Simulated shipment initialized.');
      await Promise.all([loadDetail(detail.id), loadOrders()]);
    } catch (err) {
      setDetailError(
        err instanceof Error ? err.message : 'Unable to initialize shipment.',
      );
    } finally {
      setMutating(false);
    }
  }

  async function handleUpdateShipment() {
    if (!detail) return;
    setMutating(true);
    setDetailError(null);
    setActionFeedback(null);
    try {
      await adminApi.updateShipmentStatus(token, detail.id, {
        status: nextStatus,
        trackingNumber: trackingNumber.trim() || undefined,
        location: location.trim() || undefined,
        note: note.trim() || undefined,
      });
      setNote('');
      setActionFeedback(`Shipment updated to ${formatLabel(nextStatus)}.`);
      await Promise.all([loadDetail(detail.id), loadOrders()]);
    } catch (err) {
      setDetailError(
        err instanceof Error ? err.message : 'Unable to update shipment.',
      );
    } finally {
      setMutating(false);
    }
  }

  function closeDrawer() {
    setSelectedOrderId(null);
    setDetail(null);
    setDetailError(null);
    onClearInitialOrder();
  }

  const allowedNext = detail?.shipment
    ? NEXT_SHIPMENT_STATUS[detail.shipment.status]
    : [];

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-hairline pb-5">
        <div>
          <p className="font-mono-meta text-[10px] uppercase text-ink-muted">
            Orders & Fulfillment
          </p>
          <h1 className="mt-1 text-4xl font-semibold text-ink">
            Customer Orders
          </h1>
        </div>
        <Button variant="secondary" size="sm" onClick={() => void loadOrders()}>
          <RefreshCw className="w-3.5 h-3.5" />
          Refresh
        </Button>
      </div>

      <div className="flex flex-col md:flex-row gap-3 md:items-center md:justify-between">
        <div className="flex flex-wrap gap-1.5">
          {ORDER_FILTERS.map((f) => {
            const active = statusFilter === f.value;
            return (
              <button
                key={f.value || 'ALL'}
                type="button"
                onClick={() => setStatusFilter(f.value)}
                className={`px-3 py-1.5 rounded border text-[11px] font-mono-meta uppercase cursor-pointer transition-colors ${
                  active
                    ? 'bg-cta text-cta-ink border-cta'
                    : 'bg-surface text-ink-muted border-hairline hover:border-control-border'
                }`}
              >
                {f.label}
              </button>
            );
          })}
        </div>

        <div className="relative w-full md:w-72">
          <Search className="w-4 h-4 text-ink-muted absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search order #, name, email"
            className="w-full pl-9 pr-3 py-2 rounded bg-surface border border-hairline text-sm focus:outline-none focus:border-cta"
          />
        </div>
      </div>

      {error && <ErrorBanner message={error} onRetry={() => void loadOrders()} />}

      {loading ? (
        <SkeletonRows rows={6} />
      ) : orders.length === 0 ? (
        <EmptyState
          title="No Matching Orders"
          description="Try clearing the search query or selecting a different order status filter."
        />
      ) : (
        <div className="bg-surface border border-hairline rounded overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b border-hairline font-mono-meta text-[10px] uppercase text-ink-muted">
                <th className="py-3 px-4 font-medium">Order</th>
                <th className="py-3 px-4 font-medium">Customer</th>
                <th className="py-3 px-4 font-medium">Status</th>
                <th className="py-3 px-4 font-medium">Shipment / Resi</th>
                <th className="py-3 px-4 font-medium text-right">Total</th>
                <th className="py-3 px-4 font-medium text-right">Date</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-hairline text-sm">
              {orders.map((order) => (
                <tr
                  key={order.id}
                  onClick={() => setSelectedOrderId(order.id)}
                  className="hover:bg-sage-tint/55 cursor-pointer transition-colors"
                >
                  <td className="py-3.5 px-4">
                    <div className="font-mono-meta text-xs text-ink">
                      {order.orderNumber}
                    </div>
                    <div className="text-xs text-ink-muted">
                      {order.itemsCount} item{order.itemsCount === 1 ? '' : 's'}
                    </div>
                  </td>
                  <td className="py-3.5 px-4">
                    <div className="font-medium text-ink">
                      {order.customerName}
                    </div>
                    <div className="text-xs text-ink-muted">
                      {order.customerEmail}
                    </div>
                  </td>
                  <td className="py-3.5 px-4">
                    <StatusBadge status={order.status} />
                  </td>
                  <td className="py-3.5 px-4 text-xs text-ink-muted">
                    <div>
                      {order.shippingProvider} {order.shippingService}
                    </div>
                    {order.shipment?.trackingNumber && (
                      <div className="font-mono-meta text-[10px] text-sage-ink mt-0.5">
                        {order.shipment.trackingNumber}
                      </div>
                    )}
                  </td>
                  <td className="py-3.5 px-4 text-right font-mono-meta text-xs text-ink whitespace-nowrap">
                    {formatCurrency(order.totalAmount, order.currency)}
                  </td>
                  <td className="py-3.5 px-4 text-right text-xs text-ink-muted whitespace-nowrap">
                    {formatDateTime(order.createdAt)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      <Drawer
        open={Boolean(selectedOrderId)}
        title={detail?.orderNumber ?? 'Order Detail'}
        subtitle={detail ? formatDateTime(detail.createdAt) : 'Loading...'}
        onClose={closeDrawer}
      >
        {detailLoading ? (
          <SkeletonRows rows={4} />
        ) : (
          <div className="space-y-6">
            {detailError && <ErrorBanner message={detailError} />}
            {actionFeedback && (
              <div className="p-3 rounded bg-sage-tint border border-sage/60 text-xs text-sage-ink">
                {actionFeedback}
              </div>
            )}

            {detail && (
              <>
                <div className="flex flex-wrap items-center justify-between gap-2 pb-4 border-b border-hairline">
                  <div>
                    <div className="font-medium text-ink">
                      {detail.user.profile?.displayName ?? detail.user.email}
                    </div>
                    <div className="text-xs text-ink-muted">
                      {detail.user.email}
                    </div>
                  </div>
                  <StatusBadge status={detail.status} />
                </div>

                <div>
                  <h3 className="font-mono-meta text-[10px] uppercase text-ink-muted mb-3">
                    Line Items
                  </h3>
                  <ul className="divide-y divide-hairline border border-hairline rounded bg-surface">
                    {detail.items.map((item) => (
                      <li
                        key={item.id}
                        className="p-3 flex items-center justify-between gap-3 text-sm"
                      >
                        <div className="min-w-0">
                          <div className="font-medium text-ink truncate">
                            {item.productNameSnapshot}
                          </div>
                          <div className="text-xs text-ink-muted">
                            {item.skuSnapshot} • Size {item.sizeSnapshot} • Qty{' '}
                            {item.quantity}
                          </div>
                        </div>
                        <div className="font-mono-meta text-xs text-ink whitespace-nowrap">
                          {formatCurrency(item.subtotal, detail.currency)}
                        </div>
                      </li>
                    ))}
                  </ul>
                  <div className="mt-3 flex justify-between text-sm font-medium text-ink">
                    <span>Total Amount</span>
                    <span className="font-mono-meta">
                      {formatCurrency(detail.totalAmount, detail.currency)}
                    </span>
                  </div>
                </div>

                <div className="p-4 rounded bg-surface border border-hairline space-y-4">
                  <div className="flex items-center justify-between gap-2">
                    <div className="flex items-center gap-2">
                      <Truck className="w-4 h-4 text-sage-ink" />
                      <h3 className="font-mono-meta text-[10px] uppercase text-ink">
                        Fulfillment & Simulated Tracking
                      </h3>
                    </div>
                    {detail.shipment && (
                      <StatusBadge status={detail.shipment.status} />
                    )}
                  </div>

                  {detail.shipment ? (
                    <div className="text-xs text-ink-muted space-y-1">
                      <div>
                        Tracking Number:{' '}
                        <span className="font-mono-meta text-ink">
                          {detail.shipment.trackingNumber ?? 'Not assigned'}
                        </span>
                      </div>
                      <div>
                        Courier: {detail.shippingProvider} {detail.shippingService}
                        {detail.shipment.etd ? ` • ETD ${detail.shipment.etd}` : ''}
                      </div>
                    </div>
                  ) : (
                    <p className="text-xs text-ink-muted">
                      No shipment record yet for this order.
                    </p>
                  )}

                  {canFulfill &&
                    !detail.shipment &&
                    detail.status === 'PAID' && (
                      <Button
                        size="sm"
                        disabled={mutating}
                        onClick={() => void handleInitShipment()}
                      >
                        Initialize Simulated Shipment
                      </Button>
                    )}

                  {canFulfill && detail.shipment && allowedNext.length > 0 && (
                    <div className="pt-3 border-t border-hairline space-y-3">
                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                        <div>
                          <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                            Next Status
                          </label>
                          <select
                            value={nextStatus}
                            onChange={(e) =>
                              setNextStatus(e.target.value as ShipmentStatus)
                            }
                            className="w-full px-3 py-2 rounded bg-canvas border border-hairline text-xs"
                          >
                            {allowedNext.map((s) => (
                              <option key={s} value={s}>
                                {formatLabel(s)}
                              </option>
                            ))}
                          </select>
                        </div>
                        <div>
                          <div className="flex items-center justify-between mb-1">
                            <label className="font-mono-meta text-[10px] uppercase text-ink-muted">
                              Simulated Resi
                            </label>
                            {detail && (
                              <button
                                type="button"
                                onClick={() =>
                                  setTrackingNumber(generateSimulatedResi(detail))
                                }
                                className="font-mono-meta text-[9.5px] uppercase text-sage-ink hover:text-sage-ink underline cursor-pointer"
                              >
                                Auto-Generate
                              </button>
                            )}
                          </div>
                          <input
                            type="text"
                            value={trackingNumber}
                            onChange={(e) => setTrackingNumber(e.target.value)}
                            placeholder="WS-SIM-..."
                            className="w-full px-3 py-2 rounded bg-canvas border border-hairline text-xs font-mono-meta"
                          />
                        </div>
                      </div>
                      <input
                        type="text"
                        value={location}
                        onChange={(e) => setLocation(e.target.value)}
                        placeholder="Checkpoint location"
                        className="w-full px-3 py-2 rounded bg-canvas border border-hairline text-xs"
                      />
                      <input
                        type="text"
                        value={note}
                        onChange={(e) => setNote(e.target.value)}
                        placeholder="Optional operator note"
                        className="w-full px-3 py-2 rounded bg-canvas border border-hairline text-xs"
                      />
                      <Button
                        size="sm"
                        disabled={mutating}
                        onClick={() => void handleUpdateShipment()}
                      >
                        {mutating ? 'Updating...' : 'Update Fulfillment Status'}
                      </Button>
                    </div>
                  )}

                  {detail.shipment?.trackingEvents &&
                    detail.shipment.trackingEvents.length > 0 && (
                      <div className="pt-3 border-t border-hairline space-y-2">
                        <p className="font-mono-meta text-[10px] uppercase text-ink-muted">
                          Tracking Log
                        </p>
                        {[...detail.shipment.trackingEvents]
                          .reverse()
                          .map((evt, idx) => (
                            <div
                              key={`${evt.timestamp}-${idx}`}
                              className="text-xs border-l-2 border-sage pl-3 py-0.5"
                            >
                              <div className="font-medium text-ink">
                                {evt.title}
                              </div>
                              <div className="text-ink-muted">
                                {evt.location} • {formatDateTime(evt.timestamp)}
                              </div>
                            </div>
                          ))}
                      </div>
                    )}
                </div>

                {detail.payments.length > 0 && (
                  <div>
                    <h3 className="font-mono-meta text-[10px] uppercase text-ink-muted mb-2">
                      Payment Attempts
                    </h3>
                    <div className="space-y-2">
                      {detail.payments.map((p) => (
                        <div
                          key={p.id}
                          className="p-3 rounded bg-surface border border-hairline flex items-center justify-between gap-2 text-xs"
                        >
                          <div>
                            <div className="font-mono-meta text-ink">
                              #{p.attemptNumber} • {p.referenceId}
                            </div>
                            <div className="text-ink-muted">
                              {p.provider}
                              {p.paymentMethod ? ` • ${p.paymentMethod}` : ''}
                            </div>
                          </div>
                          <StatusBadge status={p.status} />
                        </div>
                      ))}
                    </div>
                  </div>
                )}
              </>
            )}
          </div>
        )}
      </Drawer>
    </div>
  );
}
