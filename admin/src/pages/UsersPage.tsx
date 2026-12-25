import { useCallback, useEffect, useState } from 'react';
import { RefreshCw, Search } from 'lucide-react';
import { adminApi, ApiError } from '../lib/api';
import { formatDateTime } from '../lib/format';
import type { AdminUser, UserRole } from '../lib/types';
import {
  Button,
  EmptyState,
  ErrorBanner,
  SkeletonRows,
  StatusBadge,
} from '../components/ui';

const ROLE_FILTERS: Array<'' | UserRole> = [
  '',
  'CUSTOMER',
  'ADMIN',
  'CATALOG_MANAGER',
  'FULFILLMENT_MANAGER',
  'SUPPORT',
];

export function UsersPage({
  token,
  onUnauthorized,
}: {
  token: string;
  onUnauthorized: () => void;
}) {
  const [roleFilter, setRoleFilter] = useState<'' | UserRole>('');
  const [query, setQuery] = useState('');
  const [users, setUsers] = useState<AdminUser[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const data = await adminApi.listUsers(token, {
        role: roleFilter || undefined,
        q: query,
      });
      setUsers(data);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) {
        onUnauthorized();
        return;
      }
      setError(err instanceof Error ? err.message : 'Unable to load users.');
    } finally {
      setLoading(false);
    }
  }, [token, roleFilter, query, onUnauthorized]);

  useEffect(() => {
    void load();
  }, [load]);

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-hairline pb-5">
        <div>
          <p className="font-mono-meta text-[10px] uppercase text-ink-muted">
            Directory • Read-Only
          </p>
          <h1 className="mt-1 text-4xl font-semibold text-ink">
            Users & Roles
          </h1>
        </div>
        <Button variant="secondary" size="sm" onClick={() => void load()}>
          <RefreshCw className="w-3.5 h-3.5" />
          Refresh
        </Button>
      </div>

      <div className="flex flex-col md:flex-row gap-3 md:items-center md:justify-between">
        <div className="flex flex-wrap gap-1.5">
          {ROLE_FILTERS.map((role) => (
            <button
              key={role || 'ALL'}
              type="button"
              onClick={() => setRoleFilter(role)}
              className={`px-3 py-1.5 rounded border text-[11px] font-mono-meta uppercase cursor-pointer transition-colors ${
                roleFilter === role
                  ? 'bg-cta text-cta-ink border-cta'
                  : 'bg-surface text-ink-muted border-hairline hover:border-control-border'
              }`}
            >
              {role || 'All'}
            </button>
          ))}
        </div>

        <div className="relative w-full md:w-72">
          <Search className="w-4 h-4 text-ink-muted absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search email or display name"
            className="w-full pl-9 pr-3 py-2 rounded bg-surface border border-hairline text-sm focus:outline-none focus:border-cta"
          />
        </div>
      </div>

      {error && <ErrorBanner message={error} onRetry={() => void load()} />}

      {loading ? (
        <SkeletonRows rows={6} />
      ) : users.length === 0 ? (
        <EmptyState
          title="No Users Found"
          description="No accounts match the current role filter or search query."
        />
      ) : (
        <div className="bg-surface border border-hairline rounded overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b border-hairline font-mono-meta text-[10px] uppercase text-ink-muted">
                <th className="py-3 px-4 font-medium">Account</th>
                <th className="py-3 px-4 font-medium">Role</th>
                <th className="py-3 px-4 font-medium">Status</th>
                <th className="py-3 px-4 font-medium text-right">Orders</th>
                <th className="py-3 px-4 font-medium text-right">Wardrobe</th>
                <th className="py-3 px-4 font-medium text-right">Joined</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-hairline text-sm">
              {users.map((user) => (
                <tr key={user.id} className="hover:bg-sage-tint/45">
                  <td className="py-3.5 px-4">
                    <div className="font-medium text-ink">
                      {user.displayName ?? user.email}
                    </div>
                    <div className="text-xs text-ink-muted">{user.email}</div>
                  </td>
                  <td className="py-3.5 px-4 font-mono-meta text-[11px] text-sage-ink">
                    {user.role}
                  </td>
                  <td className="py-3.5 px-4">
                    <div className="flex flex-wrap gap-1.5">
                      <StatusBadge status={user.status} />
                      {user.emailVerified && <StatusBadge status="VERIFIED" />}
                    </div>
                  </td>
                  <td className="py-3.5 px-4 text-right font-mono-meta text-xs">
                    {user.ordersCount}
                  </td>
                  <td className="py-3.5 px-4 text-right font-mono-meta text-xs">
                    {user.wardrobeItemsCount}
                  </td>
                  <td className="py-3.5 px-4 text-right text-xs text-ink-muted whitespace-nowrap">
                    {formatDateTime(user.createdAt)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
