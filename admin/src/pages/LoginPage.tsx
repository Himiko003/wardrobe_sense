import { useState, type FormEvent } from 'react';
import { adminApi } from '../lib/api';
import { ALLOWED_ADMIN_ROLES, type AuthSession } from '../lib/types';
import { Button, ErrorBanner } from '../components/ui';
import { ThemeToggleButton } from '../lib/theme';

export function LoginPage({
  onAuthenticated,
}: {
  onAuthenticated: (session: AuthSession) => void;
}) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      const session = await adminApi.login(email.trim(), password);
      if (!ALLOWED_ADMIN_ROLES.includes(session.user.role)) {
        await adminApi.logout(session.refreshToken, session.accessToken);
        setError(
          `Access denied. Account role "${session.user.role}" is not authorized for the Wardrobe Sense Admin CMS.`,
        );
        return;
      }
      onAuthenticated(session);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Unable to sign in.');
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="min-h-screen bg-canvas flex flex-col md:flex-row">
      <div className="hidden md:flex md:w-[44%] bg-olive text-[#F5F7F5] p-12 flex-col justify-between border-r border-hairline">
        <div>
          <p className="font-mono-meta text-[11px] uppercase text-[#8FA395]">
            Wardrobe Sense • Atelier Console
          </p>
          <h1 className="mt-6 text-5xl font-semibold leading-[1.05]">
            Editorial Commerce & Fulfillment
          </h1>
          <p className="mt-5 text-sm text-[#E6ECE8]/80 max-w-sm leading-relaxed">
            Internal management studio for catalog curation, variant inventory, order dispatch, and customer directory oversight.
          </p>
        </div>
        <div className="pt-8 border-t border-[#E6ECE8]/15">
          <p className="font-mono-meta text-[10px] uppercase text-[#8FA395]">
            Authorized Roles Only
          </p>
          <p className="mt-2 text-xs text-[#E6ECE8]/75">
            ADMIN • CATALOG_MANAGER • FULFILLMENT_MANAGER • SUPPORT
          </p>
        </div>
      </div>

      <div className="relative flex-1 flex items-center justify-center p-6 md:p-12">
        <div className="absolute top-5 right-5">
          <ThemeToggleButton compact />
        </div>
        <div className="w-full max-w-md">
          <p className="font-mono-meta text-[10px] uppercase text-sage-ink md:hidden mb-2">
            Wardrobe Sense • Admin CMS
          </p>
          <h2 className="text-4xl font-semibold text-ink">Sign In</h2>
          <p className="mt-2 text-sm text-ink-muted">
            Use your operator credentials to access the dashboard.
          </p>

          {error && (
            <div className="mt-6">
              <ErrorBanner message={error} />
            </div>
          )}

          <form onSubmit={handleSubmit} className="mt-8 space-y-5">
            <div>
              <label
                htmlFor="admin-email"
                className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-2"
              >
                Email Address
              </label>
              <input
                id="admin-email"
                type="email"
                required
                autoComplete="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="admin@wardrobesense.com"
                className="w-full px-3.5 py-2.5 rounded bg-surface border border-hairline text-sm text-ink focus:outline-none focus:border-cta"
              />
            </div>

            <div>
              <label
                htmlFor="admin-password"
                className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-2"
              >
                Password
              </label>
              <input
                id="admin-password"
                type="password"
                required
                autoComplete="current-password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Enter password"
                className="w-full px-3.5 py-2.5 rounded bg-surface border border-hairline text-sm text-ink focus:outline-none focus:border-cta"
              />
            </div>

            <Button type="submit" disabled={loading} className="w-full py-3">
              {loading ? 'Authenticating...' : 'Enter Console'}
            </Button>
          </form>

          <p className="mt-6 text-xs text-ink-muted">
            Sessions are stored in browser tab storage (<span className="font-mono-meta">sessionStorage</span>) and cleared on sign out or tab close.
          </p>
        </div>
      </div>
    </div>
  );
}
