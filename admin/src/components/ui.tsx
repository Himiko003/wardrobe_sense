import type { ReactNode } from 'react';
import { AlertCircle, X } from 'lucide-react';
import { formatLabel } from '../lib/format';

export function Button({
  children,
  variant = 'primary',
  size = 'md',
  className = '',
  ...props
}: React.ButtonHTMLAttributes<HTMLButtonElement> & {
  variant?: 'primary' | 'secondary' | 'danger' | 'ghost';
  size?: 'xs' | 'sm' | 'md';
}) {
  const base =
    'inline-flex items-center justify-center gap-1.5 rounded font-medium transition-colors disabled:opacity-45 disabled:cursor-not-allowed cursor-pointer';
  const sizing =
    size === 'xs'
      ? 'px-2 py-1.5 text-xs'
      : size === 'sm'
        ? 'px-3 py-1.5 text-xs'
        : 'px-4 py-2.5 text-xs font-mono-meta uppercase';
  const styles = {
    primary: 'bg-cta text-cta-ink hover:bg-cta-hover border border-cta',
    secondary: 'bg-transparent text-sage-ink border border-control-border hover:bg-sage-tint',
    danger: 'bg-danger-tint text-danger border border-danger/40 hover:bg-danger hover:text-cta-ink',
    ghost: 'bg-transparent text-ink-muted hover:text-ink hover:bg-surface',
  }[variant];

  return (
    <button className={`${base} ${sizing} ${styles} ${className}`} {...props}>
      {children}
    </button>
  );
}

export function StatusBadge({ status }: { status: string }) {
  const normalized = status.trim().toUpperCase();
  const palette =
    normalized === 'PAID' ||
    normalized === 'DELIVERED' ||
    normalized === 'PUBLISHED' ||
    normalized === 'ACTIVE' ||
    normalized === 'VERIFIED'
      ? 'bg-sage-tint text-sage-ink border-sage/60'
      : normalized === 'PENDING_PAYMENT' ||
          normalized === 'PENDING' ||
          normalized === 'PROCESSING' ||
          normalized === 'PACKED' ||
          normalized === 'SHIPPED' ||
          normalized === 'DRAFT'
        ? 'bg-warning-tint text-warning border-warning-border/50'
        : normalized === 'CANCELLED' ||
            normalized === 'FAILED' ||
            normalized === 'REFUNDED' ||
            normalized === 'SUSPENDED' ||
            normalized === 'ARCHIVED'
          ? 'bg-danger-tint text-danger border-danger/40'
          : 'bg-surface text-ink-muted border-hairline';

  return (
    <span
      className={`inline-flex items-center px-2 py-0.5 rounded border text-[10px] font-mono-meta uppercase whitespace-nowrap ${palette}`}
    >
      {formatLabel(normalized)}
    </span>
  );
}

export function ErrorBanner({
  message,
  onRetry,
}: {
  message: string;
  onRetry?: () => void;
}) {
  return (
    <div className="flex items-start gap-3 p-4 rounded bg-danger-tint border border-danger/35 text-danger">
      <AlertCircle className="w-4 h-4 shrink-0 mt-0.5" />
      <div className="flex-1 text-sm leading-relaxed">{message}</div>
      {onRetry && (
        <Button variant="danger" size="sm" onClick={onRetry}>
          Retry
        </Button>
      )}
    </div>
  );
}

export function EmptyState({
  title,
  description,
  action,
}: {
  title: string;
  description: string;
  action?: ReactNode;
}) {
  return (
    <div className="flex flex-col items-center justify-center py-16 px-6 text-center rounded bg-surface border border-hairline">
      <h3 className="text-2xl font-semibold text-ink">{title}</h3>
      <p className="mt-2 max-w-md text-sm text-ink-muted leading-relaxed">{description}</p>
      {action && <div className="mt-5">{action}</div>}
    </div>
  );
}

export function SkeletonRows({ rows = 5 }: { rows?: number }) {
  return (
    <div className="space-y-3 animate-pulse">
      {Array.from({ length: rows }).map((_, i) => (
        <div
          key={i}
          className="h-14 rounded bg-surface border border-hairline"
        />
      ))}
    </div>
  );
}

export function Modal({
  open,
  title,
  subtitle,
  onClose,
  children,
  wide = false,
}: {
  open: boolean;
  title: string;
  subtitle?: string;
  onClose: () => void;
  children: ReactNode;
  wide?: boolean;
}) {
  if (!open) return null;
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-backdrop">
      <div
        className={`w-full ${wide ? 'max-w-3xl' : 'max-w-lg'} max-h-[90vh] flex flex-col rounded bg-canvas border border-hairline`}
      >
        <div className="flex items-start justify-between gap-4 px-6 py-5 border-b border-hairline">
          <div>
            <h2 className="text-2xl font-semibold text-ink">{title}</h2>
            {subtitle && (
              <p className="mt-1 text-xs text-ink-muted">{subtitle}</p>
            )}
          </div>
          <button
            type="button"
            aria-label="Close modal"
            onClick={onClose}
            className="p-1.5 rounded text-ink-muted hover:bg-surface hover:text-ink cursor-pointer"
          >
            <X className="w-4 h-4" />
          </button>
        </div>
        <div className="p-6 overflow-y-auto">{children}</div>
      </div>
    </div>
  );
}

export function Drawer({
  open,
  title,
  subtitle,
  onClose,
  children,
}: {
  open: boolean;
  title: string;
  subtitle?: string;
  onClose: () => void;
  children: ReactNode;
}) {
  if (!open) return null;
  return (
    <div className="fixed inset-0 z-50 flex justify-end bg-backdrop">
      <div className="w-full max-w-xl h-full flex flex-col bg-canvas border-l border-hairline">
        <div className="flex items-start justify-between gap-4 px-6 py-5 border-b border-hairline">
          <div>
            <h2 className="text-2xl font-semibold text-ink">{title}</h2>
            {subtitle && (
              <p className="mt-1 text-xs font-mono-meta text-ink-muted uppercase">{subtitle}</p>
            )}
          </div>
          <button
            type="button"
            aria-label="Close drawer"
            onClick={onClose}
            className="p-1.5 rounded text-ink-muted hover:bg-surface hover:text-ink cursor-pointer"
          >
            <X className="w-4 h-4" />
          </button>
        </div>
        <div className="flex-1 overflow-y-auto p-6">{children}</div>
      </div>
    </div>
  );
}

export function ConfirmDialog({
  open,
  title,
  description,
  confirmLabel = 'Confirm',
  confirmVariant = 'danger',
  onConfirm,
  onCancel,
}: {
  open: boolean;
  title: string;
  description: string;
  confirmLabel?: string;
  confirmVariant?: 'danger' | 'primary';
  onConfirm: () => void;
  onCancel: () => void;
}) {
  return (
    <Modal open={open} title={title} onClose={onCancel}>
      <p className="text-sm text-ink-muted leading-relaxed">{description}</p>
      <div className="mt-6 flex items-center justify-end gap-3">
        <Button variant="secondary" onClick={onCancel}>
          Cancel
        </Button>
        <Button variant={confirmVariant} onClick={onConfirm}>
          {confirmLabel}
        </Button>
      </div>
    </Modal>
  );
}
