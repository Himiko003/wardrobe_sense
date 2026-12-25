import { useCallback, useEffect, useState } from 'react';
import { RefreshCw, Search, Star, Trash2 } from 'lucide-react';
import { adminApi, ApiError } from '../lib/api';
import { formatDateTime } from '../lib/format';
import type { AdminReview, UserRole } from '../lib/types';
import {
  Button,
  ConfirmDialog,
  EmptyState,
  ErrorBanner,
  Modal,
  SkeletonRows,
} from '../components/ui';

function resolveMediaUrl(url: string): string {
  const trimmed = url.trim();
  if (!trimmed) return '';
  // Local backend URLs stored with localhost:3000 work directly via Vite proxy when relative
  if (trimmed.startsWith('http://localhost:3000/uploads/')) {
    return trimmed.replace('http://localhost:3000', '');
  }
  if (trimmed.startsWith('http://127.0.0.1:3000/uploads/')) {
    return trimmed.replace('http://127.0.0.1:3000', '');
  }
  return trimmed;
}

export function ReviewsPage({
  token,
  userRole,
  onUnauthorized,
}: {
  token: string;
  userRole: UserRole;
  onUnauthorized: () => void;
}) {
  const [reviews, setReviews] = useState<AdminReview[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const [ratingFilter, setRatingFilter] = useState<number | undefined>(undefined);
  const [previewPhoto, setPreviewPhoto] = useState<string | null>(null);
  const [deleteTarget, setDeleteTarget] = useState<AdminReview | null>(null);
  const [deleting, setDeleting] = useState(false);

  const canManage = userRole === 'ADMIN' || userRole === 'CATALOG_MANAGER';

  const fetchReviews = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const data = await adminApi.listReviews(token, {
        rating: ratingFilter,
        q: search,
      });
      setReviews(data);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) {
        onUnauthorized();
        return;
      }
      setError(err instanceof Error ? err.message : 'Failed to load reviews');
    } finally {
      setLoading(false);
    }
  }, [token, ratingFilter, search, onUnauthorized]);

  useEffect(() => {
    const timer = setTimeout(() => {
      void fetchReviews();
    }, 200);
    return () => clearTimeout(timer);
  }, [fetchReviews]);

  async function handleConfirmDelete() {
    if (!deleteTarget) return;
    setDeleting(true);
    try {
      await adminApi.deleteReview(token, deleteTarget.id);
      setDeleteTarget(null);
      await fetchReviews();
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) {
        onUnauthorized();
        return;
      }
      setError(err instanceof Error ? err.message : 'Failed to delete review');
    } finally {
      setDeleting(false);
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <p className="text-[11px] font-semibold uppercase tracking-[0.22em] text-[var(--ws-ink-muted)]">
            Customer Feedback
          </p>
          <h1 className="mt-1 font-serif text-2xl font-semibold tracking-tight text-[var(--ws-ink)]">
            Product Reviews
          </h1>
          <p className="mt-1 text-sm text-[var(--ws-ink-muted)]">
            Verified ratings, comments, and uploaded photos from delivered orders.
          </p>
        </div>
        <Button
          variant="secondary"
          onClick={() => void fetchReviews()}
          disabled={loading}
        >
          <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
          Refresh
        </Button>
      </div>

      <div className="flex flex-col gap-3 rounded-xl border border-[var(--ws-hairline)] bg-[var(--ws-surface)] p-4 sm:flex-row sm:items-center sm:justify-between">
        <div className="relative flex-1 max-w-md">
          <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[var(--ws-ink-muted)]" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search product, comment, or customer..."
            className="w-full rounded-lg border border-[var(--ws-control-border)] bg-[var(--ws-canvas)] py-2 pl-9 pr-3 text-sm text-[var(--ws-ink)] placeholder:text-[var(--ws-ink-muted)] focus:border-[var(--ws-sage-ink)] focus:outline-none"
          />
        </div>
        <div className="flex flex-wrap items-center gap-1.5">
          {[undefined, 5, 4, 3, 2, 1].map((star) => {
            const active = ratingFilter === star;
            return (
              <button
                key={star ?? 'all'}
                type="button"
                onClick={() => setRatingFilter(star)}
                className={`rounded-full border px-3 py-1.5 text-xs font-medium transition-colors ${
                  active
                    ? 'border-[var(--ws-cta)] bg-[var(--ws-cta)] text-[var(--ws-cta-ink)]'
                    : 'border-[var(--ws-hairline)] bg-[var(--ws-canvas)] text-[var(--ws-ink)] hover:border-[var(--ws-sage-ink)]'
                }`}
              >
                {star ? `${star} ★` : 'All'}
              </button>
            );
          })}
        </div>
      </div>

      {error && <ErrorBanner message={error} onRetry={() => void fetchReviews()} />}

      <div className="overflow-hidden rounded-xl border border-[var(--ws-hairline)] bg-[var(--ws-surface)]">
        {loading ? (
          <div className="p-5">
            <SkeletonRows rows={5} />
          </div>
        ) : reviews.length === 0 ? (
          <EmptyState
            title="No reviews found"
            description="Customer reviews from delivered orders will appear here."
          />
        ) : (
          <div className="divide-y divide-[var(--ws-hairline)]">
            {reviews.map((review) => (
              <div
                key={review.id}
                className="flex flex-col gap-4 p-5 sm:flex-row sm:items-start sm:justify-between"
              >
                <div className="min-w-0 flex-1 space-y-2">
                  <div className="flex flex-wrap items-center gap-2">
                    <span className="font-medium text-[var(--ws-ink)]">
                      {review.productName}
                    </span>
                    {review.variantLabel && (
                      <span className="rounded bg-[var(--ws-sage-tint)] px-2 py-0.5 text-[11px] font-medium text-[var(--ws-sage-ink)]">
                        {review.variantLabel}
                      </span>
                    )}
                    {review.isVerifiedPurchase && (
                      <span className="rounded-full border border-[var(--ws-hairline)] px-2 py-0.5 text-[10px] font-semibold uppercase tracking-wider text-[var(--ws-sage-ink)]">
                        Verified Purchase
                      </span>
                    )}
                  </div>

                  <div className="flex flex-wrap items-center gap-3 text-xs text-[var(--ws-ink-muted)]">
                    <span className="inline-flex items-center gap-0.5 text-[var(--ws-sage-ink)]">
                      {Array.from({ length: 5 }).map((_, idx) => (
                        <Star
                          key={idx}
                          className={`h-3.5 w-3.5 ${
                            idx < review.rating
                              ? 'fill-current'
                              : 'opacity-30'
                          }`}
                        />
                      ))}
                    </span>
                    <span className="font-medium text-[var(--ws-ink)]">
                      {review.authorName}
                    </span>
                    <span>{review.authorEmail}</span>
                    <span>• {formatDateTime(review.createdAt)}</span>
                  </div>

                  {review.comment && (
                    <p className="text-sm leading-relaxed text-[var(--ws-ink)]">
                      {review.comment}
                    </p>
                  )}

                  {review.photoUrls.length > 0 && (
                    <div className="flex flex-wrap gap-2 pt-1">
                      {review.photoUrls.map((url, idx) => {
                        const resolved = resolveMediaUrl(url);
                        return (
                          <button
                            key={`${review.id}-img-${idx}`}
                            type="button"
                            onClick={() => setPreviewPhoto(resolved)}
                            className="overflow-hidden rounded-lg border border-[var(--ws-hairline)] transition hover:opacity-85"
                          >
                            <img
                              src={resolved}
                              alt={`Review attachment ${idx + 1}`}
                              className="h-16 w-16 object-cover"
                            />
                          </button>
                        );
                      })}
                    </div>
                  )}
                </div>

                {canManage && (
                  <div className="shrink-0">
                    <Button
                      variant="ghost"
                      size="sm"
                      onClick={() => setDeleteTarget(review)}
                      title="Delete review"
                    >
                      <Trash2 className="h-4 w-4 text-rose-600" />
                    </Button>
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </div>

      {previewPhoto && (
        <Modal
          open={Boolean(previewPhoto)}
          onClose={() => setPreviewPhoto(null)}
          title="Review Photo"
        >
          <div className="flex justify-center">
            <img
              src={previewPhoto}
              alt="Review photo full preview"
              className="max-h-[70vh] rounded-lg object-contain"
            />
          </div>
        </Modal>
      )}

      <ConfirmDialog
        open={Boolean(deleteTarget)}
        title="Delete Review"
        description={
          deleteTarget
            ? `Delete ${deleteTarget.rating}-star review by ${deleteTarget.authorName} on "${deleteTarget.productName}"? Product rating will be recalculated.`
            : ''
        }
        confirmLabel={deleting ? 'Deleting...' : 'Delete'}
        confirmVariant="danger"
        onCancel={() => setDeleteTarget(null)}
        onConfirm={() => void handleConfirmDelete()}
      />
    </div>
  );
}
