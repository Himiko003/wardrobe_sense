export function formatCurrency(amount: number, currency = 'IDR'): string {
  const safe = Number.isFinite(amount) ? Math.round(amount) : 0;
  if (currency.toUpperCase() === 'IDR') {
    return `Rp ${safe.toLocaleString('id-ID')}`;
  }
  return `${currency.toUpperCase()} ${safe.toLocaleString('en-US')}`;
}

export function formatPriceInput(raw: string | number): string {
  const digits = String(raw).replace(/\D/g, '');
  if (!digits) return '';
  return Number(digits).toLocaleString('id-ID');
}

export function parsePriceInput(raw: string): number {
  const digits = raw.replace(/\D/g, '');
  if (!digits) return 0;
  return Number(digits);
}

export function formatDateTime(iso: string | null | undefined): string {
  if (!iso) return '—';
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return '—';
  return date.toLocaleString('en-GB', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  });
}

export function formatLabel(raw: string): string {
  return raw
    .trim()
    .split('_')
    .filter(Boolean)
    .map((part) => `${part[0].toUpperCase()}${part.slice(1).toLowerCase()}`)
    .join(' ');
}

function getApiOrigin(): string {
  const apiBase = (import.meta.env.VITE_API_BASE_URL as string | undefined)
    ?.trim()
    .replace(/\/+$/, '');
  if (!apiBase) return '';
  try {
    return new URL(apiBase).origin;
  } catch {
    return '';
  }
}

export function resolveAssetUrl(raw: string | null | undefined): string | null {
  if (!raw) return null;
  const trimmed = raw.trim();
  if (!trimmed) return null;
  const origin = getApiOrigin();
  if (trimmed.startsWith('/uploads/')) {
    return origin ? `${origin}${trimmed}` : trimmed;
  }
  try {
    const parsed = new URL(trimmed);
    if (
      (parsed.hostname === 'localhost' || parsed.hostname === '127.0.0.1') &&
      parsed.pathname.startsWith('/uploads/')
    ) {
      return origin ? `${origin}${parsed.pathname}` : parsed.pathname;
    }
  } catch {
    // Not an absolute URL; return as-is.
  }
  return trimmed;
}
