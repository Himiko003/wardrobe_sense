import { useCallback, useEffect, useState, type FormEvent } from 'react';
import { Pencil, Plus, RefreshCw, Trash2 } from 'lucide-react';
import { adminApi, ApiError } from '../lib/api';
import {
  formatCurrency,
  formatDateTime,
  formatPriceInput,
  parsePriceInput,
} from '../lib/format';
import type { AdminVoucher, UserRole, VoucherType } from '../lib/types';
import {
  Button,
  ConfirmDialog,
  EmptyState,
  ErrorBanner,
  Modal,
  SkeletonRows,
  StatusBadge,
} from '../components/ui';

function getVoucherStatus(v: AdminVoucher): string {
  if (!v.isActive) return 'ARCHIVED';
  if (v.expiresAt && new Date(v.expiresAt).getTime() <= Date.now()) {
    return 'EXPIRED';
  }
  if (v.usageLimit !== null && v.usedCount >= v.usageLimit) {
    return 'QUOTA_FULL';
  }
  return 'ACTIVE';
}

export function VouchersPage({
  token,
  userRole,
  onUnauthorized,
}: {
  token: string;
  userRole: UserRole;
  onUnauthorized: () => void;
}) {
  const canEdit = userRole === 'ADMIN' || userRole === 'CATALOG_MANAGER';

  const [vouchers, setVouchers] = useState<AdminVoucher[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [feedback, setFeedback] = useState<string | null>(null);

  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<AdminVoucher | null>(null);
  const [saving, setSaving] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);

  const [code, setCode] = useState('');
  const [description, setDescription] = useState('');
  const [type, setType] = useState<VoucherType>('PERCENT');
  const [value, setValue] = useState('10');
  const [minSpend, setMinSpend] = useState('0');
  const [maxDiscount, setMaxDiscount] = useState('50.000');
  const [usageLimit, setUsageLimit] = useState('100');
  const [perUserLimit, setPerUserLimit] = useState('1');
  const [expiresAt, setExpiresAt] = useState('');
  const [isActive, setIsActive] = useState(true);
  const [deleteTarget, setDeleteTarget] = useState<AdminVoucher | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const list = await adminApi.listAdminVouchers(token);
      setVouchers(list);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) {
        onUnauthorized();
        return;
      }
      setError(err instanceof Error ? err.message : 'Unable to load vouchers.');
    } finally {
      setLoading(false);
    }
  }, [token, onUnauthorized]);

  useEffect(() => {
    void load();
  }, [load]);

  function openCreate() {
    setEditing(null);
    setCode('');
    setDescription('');
    setType('PERCENT');
    setValue('10');
    setMinSpend('0');
    setMaxDiscount('50.000');
    setUsageLimit('100');
    setPerUserLimit('1');
    setExpiresAt('');
    setIsActive(true);
    setFormError(null);
    setModalOpen(true);
  }

  function openEdit(v: AdminVoucher) {
    setEditing(v);
    setCode(v.code);
    setDescription(v.description ?? '');
    setType(v.type);
    setValue(v.type === 'FIXED' ? formatPriceInput(v.value) : String(v.value));
    setMinSpend(formatPriceInput(v.minSpend));
    setMaxDiscount(v.maxDiscount !== null ? formatPriceInput(v.maxDiscount) : '');
    setUsageLimit(v.usageLimit !== null ? String(v.usageLimit) : '');
    setPerUserLimit(String(v.perUserLimit));
    setExpiresAt(v.expiresAt ? v.expiresAt.slice(0, 10) : '');
    setIsActive(v.isActive);
    setFormError(null);
    setModalOpen(true);
  }

  async function handleSave(e: FormEvent) {
    e.preventDefault();
    setSaving(true);
    setFormError(null);
    setFeedback(null);
    try {
      const parsedValue =
        type === 'FIXED' ? parsePriceInput(value) : Number(value);
      const parsedMin = parsePriceInput(minSpend);
      const parsedMax =
        type === 'PERCENT' && maxDiscount.trim()
          ? parsePriceInput(maxDiscount)
          : null;
      const parsedLimit = usageLimit.trim()
        ? Math.max(1, Math.floor(Number(usageLimit)))
        : null;
      const parsedPerUser = Math.max(1, Math.floor(Number(perUserLimit) || 1));
      const isoExpires = expiresAt.trim()
        ? new Date(`${expiresAt.trim()}T23:59:59.000Z`).toISOString()
        : null;

      if (editing) {
        await adminApi.updateVoucher(token, editing.id, {
          description: description.trim() || null,
          type,
          value: parsedValue,
          minSpend: parsedMin,
          maxDiscount: parsedMax,
          usageLimit: parsedLimit,
          perUserLimit: parsedPerUser,
          expiresAt: isoExpires,
          isActive,
        });
        setFeedback(`Updated voucher "${editing.code}".`);
      } else {
        const created = await adminApi.createVoucher(token, {
          code: code.trim().toUpperCase(),
          description: description.trim() || undefined,
          type,
          value: parsedValue,
          minSpend: parsedMin,
          maxDiscount: parsedMax,
          usageLimit: parsedLimit,
          perUserLimit: parsedPerUser,
          expiresAt: isoExpires,
          isActive,
        });
        setFeedback(`Created voucher "${created.code}".`);
      }
      setModalOpen(false);
      await load();
    } catch (err) {
      setFormError(
        err instanceof Error ? err.message : 'Unable to save voucher.',
      );
    } finally {
      setSaving(false);
    }
  }

  async function handleToggleActive(v: AdminVoucher) {
    setError(null);
    setFeedback(null);
    try {
      await adminApi.updateVoucher(token, v.id, { isActive: !v.isActive });
      setFeedback(
        `${v.isActive ? 'Disabled' : 'Enabled'} voucher "${v.code}".`,
      );
      await load();
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Unable to update voucher.',
      );
    }
  }

  async function handleDelete(v: AdminVoucher) {
    setError(null);
    setFeedback(null);
    try {
      await adminApi.deleteVoucher(token, v.id);
      setDeleteTarget(null);
      setFeedback(`Deleted voucher "${v.code}".`);
      await load();
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Unable to delete voucher.',
      );
      setDeleteTarget(null);
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-hairline pb-5">
        <div>
          <p className="font-mono-meta text-[10px] uppercase text-ink-muted">
            Promotions &amp; Discounts
          </p>
          <h1 className="mt-1 text-4xl font-semibold text-ink">Vouchers</h1>
        </div>
        <div className="flex gap-2">
          <Button variant="secondary" size="sm" onClick={() => void load()}>
            <RefreshCw className="w-3.5 h-3.5" />
            Refresh
          </Button>
          {canEdit && (
            <Button size="sm" onClick={openCreate}>
              <Plus className="w-3.5 h-3.5" />
              New Voucher
            </Button>
          )}
        </div>
      </div>

      {feedback && (
        <div className="p-3 rounded bg-sage-tint border border-sage/60 text-xs text-sage-ink">
          {feedback}
        </div>
      )}
      {error && <ErrorBanner message={error} onRetry={() => void load()} />}

      {loading ? (
        <SkeletonRows rows={4} />
      ) : vouchers.length === 0 ? (
        <EmptyState
          title="No Vouchers Yet"
          description="Create promo codes (percent or fixed IDR) that customers can apply during checkout."
          action={
            canEdit ? (
              <Button onClick={openCreate}>Create First Voucher</Button>
            ) : undefined
          }
        />
      ) : (
        <div className="bg-surface border border-hairline rounded overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b border-hairline font-mono-meta text-[10px] uppercase text-ink-muted whitespace-nowrap">
                <th className="py-3 pl-5 pr-3 font-medium">Code</th>
                <th className="py-3 px-3 font-medium">Discount</th>
                <th className="py-3 px-3 font-medium">Usage</th>
                <th className="py-3 px-3 font-medium">Status</th>
                <th className="py-3 px-3 font-medium">Expires</th>
                {canEdit && (
                  <th className="py-3 pl-3 pr-5 font-medium text-right">
                    Actions
                  </th>
                )}
              </tr>
            </thead>
            <tbody className="divide-y divide-hairline text-sm">
              {vouchers.map((v) => {
                const status = getVoucherStatus(v);
                return (
                  <tr key={v.id} className="hover:bg-sage-tint/45">
                    <td className="py-3.5 pl-5 pr-3">
                      <div className="font-mono-meta text-xs font-semibold text-ink">
                        {v.code}
                      </div>
                      {v.description && (
                        <div className="text-xs text-ink-muted mt-0.5 truncate max-w-xs">
                          {v.description}
                        </div>
                      )}
                    </td>
                    <td className="py-3.5 px-3 text-xs whitespace-nowrap">
                      <div className="font-medium text-ink">
                        {v.type === 'PERCENT'
                          ? `${v.value}%${v.maxDiscount ? ` (max ${formatCurrency(v.maxDiscount)})` : ''}`
                          : formatCurrency(v.value)}
                      </div>
                      <div className="text-ink-muted">
                        Min spend: {formatCurrency(v.minSpend)}
                      </div>
                    </td>
                    <td className="py-3.5 px-3 font-mono-meta text-xs text-ink whitespace-nowrap">
                      {v.usedCount} / {v.usageLimit ?? '∞'}
                      <div className="text-[10px] text-ink-muted">
                        {v.perUserLimit}/user
                      </div>
                    </td>
                    <td className="py-3.5 px-3 whitespace-nowrap">
                      <StatusBadge
                        status={
                          status === 'ARCHIVED'
                            ? 'INACTIVE'
                            : status === 'QUOTA_FULL'
                              ? 'PENDING'
                              : status
                        }
                      />
                    </td>
                    <td className="py-3.5 px-3 text-xs text-ink-muted whitespace-nowrap">
                      {v.expiresAt ? formatDateTime(v.expiresAt) : 'No expiry'}
                    </td>
                    {canEdit && (
                      <td className="py-3.5 pl-3 pr-5 text-right whitespace-nowrap">
                        <div className="inline-flex items-center justify-end gap-1.5">
                          <Button
                            variant="ghost"
                            size="xs"
                            aria-label={`Edit ${v.code}`}
                            onClick={() => openEdit(v)}
                          >
                            <Pencil className="w-3.5 h-3.5" />
                          </Button>
                          <Button
                            variant="secondary"
                            size="xs"
                            onClick={() => void handleToggleActive(v)}
                          >
                            {v.isActive ? 'Disable' : 'Enable'}
                          </Button>
                          <Button
                            variant="danger"
                            size="xs"
                            disabled={v.usedCount > 0 || v.redemptionsCount > 0}
                            aria-label={`Delete ${v.code}`}
                            title={
                              v.usedCount > 0
                                ? 'Already redeemed — disable instead'
                                : `Delete ${v.code}`
                            }
                            onClick={() => setDeleteTarget(v)}
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                          </Button>
                        </div>
                      </td>
                    )}
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      )}

      <Modal
        open={modalOpen}
        title={editing ? `Edit ${editing.code}` : 'New Voucher'}
        subtitle="Customers apply this code during checkout to receive a discount"
        onClose={() => setModalOpen(false)}
      >
        <form onSubmit={handleSave} className="space-y-4">
          {formError && <ErrorBanner message={formError} />}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Voucher Code
              </label>
              <input
                required
                disabled={Boolean(editing)}
                value={code}
                onChange={(e) => setCode(e.target.value.toUpperCase())}
                placeholder="e.g. WELCOME15"
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta uppercase disabled:opacity-60"
              />
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Discount Type
              </label>
              <select
                value={type}
                onChange={(e) => {
                  const next = e.target.value as VoucherType;
                  setType(next);
                  setValue(next === 'PERCENT' ? '10' : '25.000');
                }}
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              >
                <option value="PERCENT">Percentage (%)</option>
                <option value="FIXED">Fixed Amount (IDR)</option>
              </select>
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                {type === 'PERCENT' ? 'Percent (1–100)' : 'Amount (IDR)'}
              </label>
              <input
                required
                type={type === 'FIXED' ? 'text' : 'number'}
                inputMode="numeric"
                min={type === 'PERCENT' ? 1 : undefined}
                max={type === 'PERCENT' ? 100 : undefined}
                value={value}
                onChange={(e) =>
                  setValue(
                    type === 'FIXED'
                      ? formatPriceInput(e.target.value)
                      : e.target.value,
                  )
                }
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
              />
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Minimum Spend (IDR)
              </label>
              <input
                type="text"
                inputMode="numeric"
                value={minSpend}
                onChange={(e) => setMinSpend(formatPriceInput(e.target.value))}
                placeholder="0"
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
              />
            </div>
            {type === 'PERCENT' && (
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Max Discount (IDR, optional)
                </label>
                <input
                  type="text"
                  inputMode="numeric"
                  value={maxDiscount}
                  onChange={(e) =>
                    setMaxDiscount(formatPriceInput(e.target.value))
                  }
                  placeholder="No cap"
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
                />
              </div>
            )}
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Global Quota (optional)
              </label>
              <input
                type="number"
                min={1}
                value={usageLimit}
                onChange={(e) => setUsageLimit(e.target.value)}
                placeholder="Unlimited"
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
              />
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Limit Per User
              </label>
              <input
                type="number"
                min={1}
                required
                value={perUserLimit}
                onChange={(e) => setPerUserLimit(e.target.value)}
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
              />
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Expires On (optional)
              </label>
              <input
                type="date"
                value={expiresAt}
                onChange={(e) => setExpiresAt(e.target.value)}
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              />
            </div>
          </div>

          <div>
            <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
              Description (optional)
            </label>
            <input
              value={description}
              onChange={(e) => setDescription(e.target.value)}
              placeholder="e.g. Launch promo for first orders"
              className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
            />
          </div>

          <label className="flex items-center gap-2 text-xs text-ink cursor-pointer">
            <input
              type="checkbox"
              checked={isActive}
              onChange={(e) => setIsActive(e.target.checked)}
            />
            Active and redeemable at checkout
          </label>

          <div className="pt-2 flex justify-end gap-2">
            <Button
              type="button"
              variant="secondary"
              onClick={() => setModalOpen(false)}
            >
              Cancel
            </Button>
            <Button type="submit" disabled={saving}>
              {saving
                ? 'Saving...'
                : editing
                  ? 'Save Changes'
                  : 'Create Voucher'}
            </Button>
          </div>
        </form>
      </Modal>

      <ConfirmDialog
        open={Boolean(deleteTarget)}
        title="Delete Voucher?"
        description={`Permanently delete voucher "${deleteTarget?.code}"? Only unused vouchers can be deleted.`}
        confirmLabel="Delete Voucher"
        onCancel={() => setDeleteTarget(null)}
        onConfirm={() => {
          if (deleteTarget) {
            void handleDelete(deleteTarget);
          }
        }}
      />
    </div>
  );
}
