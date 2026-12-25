import { useMemo, useState } from 'react';
import {
  LayoutDashboard,
  LogOut,
  Menu,
  Package,
  ShoppingBag,
  Star,
  Tags,
  TicketPercent,
  Users,
  X,
} from 'lucide-react';
import { adminApi, loadSession, saveSession } from './lib/api';
import { ThemeToggleButton } from './lib/theme';
import { ALLOWED_ADMIN_ROLES, type AuthSession } from './lib/types';
import { LoginPage } from './pages/LoginPage';
import { OverviewPage } from './pages/OverviewPage';
import { OrdersPage } from './pages/OrdersPage';
import { CatalogPage } from './pages/CatalogPage';
import { TaxonomyPage } from './pages/TaxonomyPage';
import { VouchersPage } from './pages/VouchersPage';
import { ReviewsPage } from './pages/ReviewsPage';
import { UsersPage } from './pages/UsersPage';

type NavKey = 'overview' | 'orders' | 'catalog' | 'taxonomy' | 'vouchers' | 'reviews' | 'users';

export default function App() {
  const [session, setSession] = useState<AuthSession | null>(() => {
    const existing = loadSession();
    if (existing && !ALLOWED_ADMIN_ROLES.includes(existing.user.role)) {
      saveSession(null);
      return null;
    }
    return existing;
  });
  const [activePage, setActivePage] = useState<NavKey>('overview');
  const [mobileNavOpen, setMobileNavOpen] = useState(false);
  const [deepLinkOrderId, setDeepLinkOrderId] = useState<string | null>(null);

  const navItems = useMemo(() => {
    if (!session) return [];
    const role = session.user.role;
    return [
      {
        key: 'overview' as const,
        label: 'Overview',
        icon: LayoutDashboard,
        visible: true,
      },
      {
        key: 'orders' as const,
        label: 'Orders',
        icon: Package,
        visible:
          role === 'ADMIN' ||
          role === 'FULFILLMENT_MANAGER' ||
          role === 'SUPPORT',
      },
      {
        key: 'catalog' as const,
        label: 'Catalog',
        icon: ShoppingBag,
        visible:
          role === 'ADMIN' || role === 'CATALOG_MANAGER' || role === 'SUPPORT',
      },
      {
        key: 'taxonomy' as const,
        label: 'Brands & Categories',
        icon: Tags,
        visible:
          role === 'ADMIN' || role === 'CATALOG_MANAGER' || role === 'SUPPORT',
      },
      {
        key: 'vouchers' as const,
        label: 'Vouchers',
        icon: TicketPercent,
        visible:
          role === 'ADMIN' || role === 'CATALOG_MANAGER' || role === 'SUPPORT',
      },
      {
        key: 'reviews' as const,
        label: 'Reviews',
        icon: Star,
        visible:
          role === 'ADMIN' || role === 'CATALOG_MANAGER' || role === 'SUPPORT',
      },
      {
        key: 'users' as const,
        label: 'Users',
        icon: Users,
        visible: role === 'ADMIN' || role === 'SUPPORT',
      },
    ].filter((item) => item.visible);
  }, [session]);

  function handleLogin(next: AuthSession) {
    saveSession(next);
    setSession(next);
    setActivePage('overview');
  }

  async function handleLogout() {
    if (session) {
      await adminApi.logout(session.refreshToken, session.accessToken);
    }
    saveSession(null);
    setSession(null);
    setDeepLinkOrderId(null);
  }

  function handleUnauthorized() {
    saveSession(null);
    setSession(null);
  }

  if (!session) {
    return <LoginPage onAuthenticated={handleLogin} />;
  }

  const sidebarContent = (
    <div className="flex flex-col h-full">
      <div className="px-6 py-6 border-b border-hairline flex items-center gap-3">
        <img
          src="/logo.png"
          alt="Wardrobe Sense"
          className="w-10 h-10 rounded border border-hairline shrink-0 object-cover"
        />
        <div className="min-w-0">
          <p className="font-mono-meta text-[9px] uppercase text-ink-muted">
            Wardrobe Sense
          </p>
          <h2 className="mt-0.5 text-xl font-semibold text-ink truncate">
            Admin Atelier
          </h2>
        </div>
      </div>

      <nav className="flex-1 p-4 space-y-1">
        {navItems.map((item) => {
          const Icon = item.icon;
          const active = activePage === item.key;
          return (
            <button
              key={item.key}
              type="button"
              onClick={() => {
                setActivePage(item.key);
                setMobileNavOpen(false);
              }}
              className={`w-full flex items-center gap-3 px-3.5 py-2.5 rounded text-sm font-medium cursor-pointer transition-colors ${
                active
                  ? 'bg-cta text-cta-ink'
                  : 'text-ink-muted hover:bg-sage-tint hover:text-ink'
              }`}
            >
              <Icon className="w-4 h-4" />
              {item.label}
            </button>
          );
        })}
      </nav>

      <div className="p-4 border-t border-hairline space-y-3">
        <div className="px-2">
          <div className="text-xs font-medium text-ink truncate">
            {session.user.displayName ?? session.user.email}
          </div>
          <div className="font-mono-meta text-[10px] text-sage-ink uppercase">
            {session.user.role}
          </div>
        </div>
        <ThemeToggleButton />
        <button
          type="button"
          onClick={() => void handleLogout()}
          className="w-full flex items-center gap-2.5 px-3 py-2 rounded border border-hairline text-xs font-mono-meta uppercase text-ink-muted hover:bg-danger-tint hover:text-danger hover:border-danger/40 cursor-pointer transition-colors"
        >
          <LogOut className="w-3.5 h-3.5" />
          Sign Out
        </button>
      </div>
    </div>
  );

  return (
    <div className="min-h-screen bg-canvas flex">
      {/* Desktop Sidebar */}
      <aside className="hidden lg:block w-60 shrink-0 bg-surface border-r border-hairline sticky top-0 h-screen">
        {sidebarContent}
      </aside>

      {/* Mobile Drawer Sidebar */}
      {mobileNavOpen && (
        <div className="fixed inset-0 z-40 lg:hidden flex bg-backdrop">
          <aside className="w-64 h-full bg-surface border-r border-hairline">
            {sidebarContent}
          </aside>
          <button
            type="button"
            aria-label="Close menu"
            className="flex-1"
            onClick={() => setMobileNavOpen(false)}
          />
        </div>
      )}

      {/* Main Content */}
      <div className="flex-1 min-w-0 flex flex-col">
        <header className="lg:hidden sticky top-0 z-30 flex items-center justify-between px-4 py-3 bg-canvas/95 border-b border-hairline">
          <button
            type="button"
            aria-label="Toggle navigation"
            onClick={() => setMobileNavOpen((v) => !v)}
            className="p-2 rounded text-ink hover:bg-surface"
          >
            {mobileNavOpen ? (
              <X className="w-5 h-5" />
            ) : (
              <Menu className="w-5 h-5" />
            )}
          </button>
          <span className="font-mono-meta text-[11px] uppercase text-ink">
            WS Admin
          </span>
          <ThemeToggleButton compact />
        </header>

        <main className="flex-1 p-5 md:p-8 max-w-7xl w-full mx-auto">
          {activePage === 'overview' && (
            <OverviewPage
              token={session.accessToken}
              onUnauthorized={handleUnauthorized}
              onOpenOrder={(orderId) => {
                setDeepLinkOrderId(orderId);
                setActivePage('orders');
              }}
            />
          )}
          {activePage === 'orders' && (
            <OrdersPage
              token={session.accessToken}
              userRole={session.user.role}
              initialOrderId={deepLinkOrderId}
              onClearInitialOrder={() => setDeepLinkOrderId(null)}
              onUnauthorized={handleUnauthorized}
            />
          )}
          {activePage === 'catalog' && (
            <CatalogPage
              token={session.accessToken}
              userRole={session.user.role}
              onUnauthorized={handleUnauthorized}
            />
          )}
          {activePage === 'taxonomy' && (
            <TaxonomyPage
              token={session.accessToken}
              userRole={session.user.role}
              onUnauthorized={handleUnauthorized}
            />
          )}
          {activePage === 'vouchers' && (
            <VouchersPage
              token={session.accessToken}
              userRole={session.user.role}
              onUnauthorized={handleUnauthorized}
            />
          )}
          {activePage === 'reviews' && (
            <ReviewsPage
              token={session.accessToken}
              userRole={session.user.role}
              onUnauthorized={handleUnauthorized}
            />
          )}
          {activePage === 'users' && (
            <UsersPage
              token={session.accessToken}
              onUnauthorized={handleUnauthorized}
            />
          )}
        </main>
      </div>
    </div>
  );
}
