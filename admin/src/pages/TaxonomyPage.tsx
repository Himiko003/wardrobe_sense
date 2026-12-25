import { useCallback, useEffect, useMemo, useState, type FormEvent } from 'react';
import { Pencil, Plus, RefreshCw, Search, Trash2 } from 'lucide-react';
import { adminApi, ApiError } from '../lib/api';
import type {
  AdminBrand,
  AdminCategory,
  UserRole,
  WardrobeCategory,
} from '../lib/types';
import {
  Button,
  ConfirmDialog,
  EmptyState,
  ErrorBanner,
  Modal,
  SkeletonRows,
} from '../components/ui';

type TabKey = 'brands' | 'categories';

const WARDROBE_SLOTS: WardrobeCategory[] = [
  'TOPS',
  'BOTTOMS',
  'OUTERWEAR',
  'FOOTWEAR',
  'ACCESSORIES',
];

export function TaxonomyPage({
  token,
  userRole,
  onUnauthorized,
}: {
  token: string;
  userRole: UserRole;
  onUnauthorized: () => void;
}) {
  const canEdit = userRole === 'ADMIN' || userRole === 'CATALOG_MANAGER';

  const [tab, setTab] = useState<TabKey>('brands');
  const [brands, setBrands] = useState<AdminBrand[]>([]);
  const [categories, setCategories] = useState<AdminCategory[]>([]);
  const [query, setQuery] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [feedback, setFeedback] = useState<string | null>(null);

  const [brandModalOpen, setBrandModalOpen] = useState(false);
  const [editingBrand, setEditingBrand] = useState<AdminBrand | null>(null);
  const [brandName, setBrandName] = useState('');
  const [brandDescription, setBrandDescription] = useState('');
  const [brandWebsiteUrl, setBrandWebsiteUrl] = useState('');
  const [savingBrand, setSavingBrand] = useState(false);
  const [brandFormError, setBrandFormError] = useState<string | null>(null);
  const [deleteBrandTarget, setDeleteBrandTarget] = useState<AdminBrand | null>(
    null,
  );

  const [categoryModalOpen, setCategoryModalOpen] = useState(false);
  const [editingCategory, setEditingCategory] = useState<AdminCategory | null>(
    null,
  );
  const [categoryName, setCategoryName] = useState('');
  const [categorySlot, setCategorySlot] = useState<'' | WardrobeCategory>('');
  const [categoryDescription, setCategoryDescription] = useState('');
  const [categoryOrder, setCategoryOrder] = useState('0');
  const [savingCategory, setSavingCategory] = useState(false);
  const [categoryFormError, setCategoryFormError] = useState<string | null>(
    null,
  );
  const [deleteCategoryTarget, setDeleteCategoryTarget] =
    useState<AdminCategory | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const [brs, cats] = await Promise.all([
        adminApi.listAdminBrands(token),
        adminApi.listAdminCategories(token),
      ]);
      setBrands(brs);
      setCategories(cats);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) {
        onUnauthorized();
        return;
      }
      setError(
        err instanceof Error
          ? err.message
          : 'Unable to load brands and categories.',
      );
    } finally {
      setLoading(false);
    }
  }, [token, onUnauthorized]);

  useEffect(() => {
    void load();
  }, [load]);

  const filteredBrands = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return brands;
    return brands.filter(
      (b) =>
        b.name.toLowerCase().includes(q) || b.slug.toLowerCase().includes(q),
    );
  }, [brands, query]);

  const filteredCategories = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return categories;
    return categories.filter(
      (c) =>
        c.name.toLowerCase().includes(q) ||
        c.slug.toLowerCase().includes(q) ||
        (c.wardrobeCategory?.toLowerCase().includes(q) ?? false),
    );
  }, [categories, query]);

  function openCreateBrand() {
    setEditingBrand(null);
    setBrandName('');
    setBrandDescription('');
    setBrandWebsiteUrl('');
    setBrandFormError(null);
    setBrandModalOpen(true);
  }

  function openEditBrand(brand: AdminBrand) {
    setEditingBrand(brand);
    setBrandName(brand.name);
    setBrandDescription(brand.description ?? '');
    setBrandWebsiteUrl(brand.websiteUrl ?? '');
    setBrandFormError(null);
    setBrandModalOpen(true);
  }

  function openCreateCategory() {
    setEditingCategory(null);
    setCategoryName('');
    setCategorySlot('TOPS');
    setCategoryDescription('');
    setCategoryOrder(String(categories.length + 1));
    setCategoryFormError(null);
    setCategoryModalOpen(true);
  }

  function openEditCategory(category: AdminCategory) {
    setEditingCategory(category);
    setCategoryName(category.name);
    setCategorySlot(category.wardrobeCategory ?? '');
    setCategoryDescription(category.description ?? '');
    setCategoryOrder(String(category.displayOrder));
    setCategoryFormError(null);
    setCategoryModalOpen(true);
  }

  async function handleSaveBrand(e: FormEvent) {
    e.preventDefault();
    const trimmedName = brandName.trim();
    if (!trimmedName) {
      setBrandFormError('Brand name is required.');
      return;
    }
    setSavingBrand(true);
    setBrandFormError(null);
    setFeedback(null);
    try {
      if (editingBrand) {
        await adminApi.updateBrand(token, editingBrand.id, {
          name: trimmedName,
          description: brandDescription.trim() || null,
          websiteUrl: brandWebsiteUrl.trim() || null,
        });
        setFeedback(`Updated brand "${trimmedName}".`);
      } else {
        await adminApi.createBrand(token, {
          name: trimmedName,
          description: brandDescription.trim() || undefined,
          websiteUrl: brandWebsiteUrl.trim() || undefined,
        });
        setFeedback(`Added brand "${trimmedName}".`);
      }
      setBrandModalOpen(false);
      await load();
    } catch (err) {
      setBrandFormError(
        err instanceof Error ? err.message : 'Unable to save brand.',
      );
    } finally {
      setSavingBrand(false);
    }
  }

  async function handleDeleteBrand(brand: AdminBrand) {
    setError(null);
    setFeedback(null);
    try {
      await adminApi.deleteBrand(token, brand.id);
      setDeleteBrandTarget(null);
      setFeedback(`Deleted brand "${brand.name}".`);
      await load();
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Unable to delete brand.',
      );
      setDeleteBrandTarget(null);
    }
  }

  async function handleSaveCategory(e: FormEvent) {
    e.preventDefault();
    const trimmedName = categoryName.trim();
    if (!trimmedName) {
      setCategoryFormError('Category name is required.');
      return;
    }
    setSavingCategory(true);
    setCategoryFormError(null);
    setFeedback(null);
    try {
      const orderNum = Math.max(0, Math.floor(Number(categoryOrder) || 0));
      if (editingCategory) {
        await adminApi.updateCategory(token, editingCategory.id, {
          name: trimmedName,
          wardrobeCategory: categorySlot || null,
          description: categoryDescription.trim() || null,
          displayOrder: orderNum,
        });
        setFeedback(`Updated category "${trimmedName}".`);
      } else {
        await adminApi.createCategory(token, {
          name: trimmedName,
          wardrobeCategory: categorySlot || null,
          description: categoryDescription.trim() || undefined,
          displayOrder: orderNum,
        });
        setFeedback(`Added category "${trimmedName}".`);
      }
      setCategoryModalOpen(false);
      await load();
    } catch (err) {
      setCategoryFormError(
        err instanceof Error ? err.message : 'Unable to save category.',
      );
    } finally {
      setSavingCategory(false);
    }
  }

  async function handleDeleteCategory(category: AdminCategory) {
    setError(null);
    setFeedback(null);
    try {
      await adminApi.deleteCategory(token, category.id);
      setDeleteCategoryTarget(null);
      setFeedback(`Deleted category "${category.name}".`);
      await load();
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Unable to delete category.',
      );
      setDeleteCategoryTarget(null);
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-hairline pb-5">
        <div>
          <p className="font-mono-meta text-[10px] uppercase text-ink-muted">
            Catalog Taxonomy
          </p>
          <h1 className="mt-1 text-4xl font-semibold text-ink">
            Brands & Categories
          </h1>
        </div>
        <div className="flex gap-2">
          <Button variant="secondary" size="sm" onClick={() => void load()}>
            <RefreshCw className="w-3.5 h-3.5" />
            Refresh
          </Button>
          {canEdit && (
            <Button
              size="sm"
              onClick={tab === 'brands' ? openCreateBrand : openCreateCategory}
            >
              <Plus className="w-3.5 h-3.5" />
              {tab === 'brands' ? 'New Brand' : 'New Category'}
            </Button>
          )}
        </div>
      </div>

      <div className="flex flex-col md:flex-row gap-3 md:items-center md:justify-between">
        <div className="flex flex-wrap gap-1.5">
          <button
            type="button"
            onClick={() => {
              setTab('brands');
              setFeedback(null);
            }}
            className={`px-3 py-1.5 rounded border text-[11px] font-mono-meta uppercase cursor-pointer transition-colors ${
              tab === 'brands'
                ? 'bg-cta text-cta-ink border-cta'
                : 'bg-surface text-ink-muted border-hairline hover:border-control-border'
            }`}
          >
            Brands ({brands.length})
          </button>
          <button
            type="button"
            onClick={() => {
              setTab('categories');
              setFeedback(null);
            }}
            className={`px-3 py-1.5 rounded border text-[11px] font-mono-meta uppercase cursor-pointer transition-colors ${
              tab === 'categories'
                ? 'bg-cta text-cta-ink border-cta'
                : 'bg-surface text-ink-muted border-hairline hover:border-control-border'
            }`}
          >
            Categories ({categories.length})
          </button>
        </div>

        <div className="relative w-full md:w-72">
          <Search className="w-4 h-4 text-ink-muted absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={
              tab === 'brands'
                ? 'Search brand name or slug'
                : 'Search category or slot'
            }
            className="w-full pl-9 pr-3 py-2 rounded bg-surface border border-hairline text-sm focus:outline-none focus:border-cta"
          />
        </div>
      </div>

      {feedback && (
        <div className="p-3 rounded bg-sage-tint border border-sage/60 text-xs text-sage-ink">
          {feedback}
        </div>
      )}
      {error && <ErrorBanner message={error} onRetry={() => void load()} />}

      {loading ? (
        <SkeletonRows rows={5} />
      ) : tab === 'brands' ? (
        filteredBrands.length === 0 ? (
          <EmptyState
            title="No Brands Found"
            description="Add fashion labels here so they appear in the product form and storefront filters."
            action={
              canEdit ? (
                <Button onClick={openCreateBrand}>Add First Brand</Button>
              ) : undefined
            }
          />
        ) : (
          <div className="bg-surface border border-hairline rounded overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="border-b border-hairline font-mono-meta text-[10px] uppercase text-ink-muted whitespace-nowrap">
                  <th className="py-3 pl-5 pr-3 font-medium">Brand</th>
                  <th className="py-3 px-3 font-medium">Description / Website</th>
                  <th className="py-3 px-3 font-medium text-right">Products</th>
                  {canEdit && (
                    <th className="py-3 pl-3 pr-5 font-medium text-right">
                      Actions
                    </th>
                  )}
                </tr>
              </thead>
              <tbody className="divide-y divide-hairline text-sm">
                {filteredBrands.map((brand) => (
                  <tr key={brand.id} className="hover:bg-sage-tint/45">
                    <td className="py-3.5 pl-5 pr-3 whitespace-nowrap">
                      <div className="font-medium text-ink">{brand.name}</div>
                      <div className="font-mono-meta text-[10px] text-ink-muted">
                        {brand.slug}
                      </div>
                    </td>
                    <td className="py-3.5 px-3 text-xs text-ink-muted max-w-md">
                      {brand.description ? (
                        <div className="truncate">{brand.description}</div>
                      ) : (
                        <span>—</span>
                      )}
                      {brand.websiteUrl && (
                        <div className="font-mono-meta text-[10px] text-sage-ink truncate mt-0.5">
                          {brand.websiteUrl}
                        </div>
                      )}
                    </td>
                    <td className="py-3.5 px-3 text-right font-mono-meta text-xs text-ink whitespace-nowrap">
                      {brand.productsCount}
                    </td>
                    {canEdit && (
                      <td className="py-3.5 pl-3 pr-5 text-right whitespace-nowrap">
                        <div className="inline-flex items-center justify-end gap-1.5">
                          <Button
                            variant="ghost"
                            size="xs"
                            aria-label={`Edit ${brand.name}`}
                            onClick={() => openEditBrand(brand)}
                          >
                            <Pencil className="w-3.5 h-3.5" />
                            Edit
                          </Button>
                          <Button
                            variant="danger"
                            size="xs"
                            disabled={brand.productsCount > 0}
                            title={
                              brand.productsCount > 0
                                ? `Used by ${brand.productsCount} product(s)`
                                : `Delete ${brand.name}`
                            }
                            aria-label={`Delete ${brand.name}`}
                            onClick={() => setDeleteBrandTarget(brand)}
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                            Delete
                          </Button>
                        </div>
                      </td>
                    )}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )
      ) : filteredCategories.length === 0 ? (
        <EmptyState
          title="No Categories Found"
          description="Create catalog categories to organize products in the storefront and admin forms."
          action={
            canEdit ? (
              <Button onClick={openCreateCategory}>Add First Category</Button>
            ) : undefined
          }
        />
      ) : (
        <div className="bg-surface border border-hairline rounded overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b border-hairline font-mono-meta text-[10px] uppercase text-ink-muted whitespace-nowrap">
                <th className="py-3 pl-5 pr-3 font-medium">Category</th>
                <th className="py-3 px-3 font-medium">Wardrobe Slot</th>
                <th className="py-3 px-3 font-medium text-right">Order</th>
                <th className="py-3 px-3 font-medium text-right">Products</th>
                {canEdit && (
                  <th className="py-3 pl-3 pr-5 font-medium text-right">
                    Actions
                  </th>
                )}
              </tr>
            </thead>
            <tbody className="divide-y divide-hairline text-sm">
              {filteredCategories.map((cat) => (
                <tr key={cat.id} className="hover:bg-sage-tint/45">
                  <td className="py-3.5 pl-5 pr-3">
                    <div className="font-medium text-ink">{cat.name}</div>
                    <div className="font-mono-meta text-[10px] text-ink-muted">
                      {cat.slug}
                    </div>
                  </td>
                  <td className="py-3.5 px-3 whitespace-nowrap">
                    {cat.wardrobeCategory ? (
                      <span className="inline-flex items-center px-2 py-0.5 rounded border border-hairline bg-canvas font-mono-meta text-[10px] uppercase text-ink">
                        {cat.wardrobeCategory}
                      </span>
                    ) : (
                      <span className="text-xs text-ink-muted">—</span>
                    )}
                  </td>
                  <td className="py-3.5 px-3 text-right font-mono-meta text-xs text-ink-muted whitespace-nowrap">
                    {cat.displayOrder}
                  </td>
                  <td className="py-3.5 px-3 text-right font-mono-meta text-xs text-ink whitespace-nowrap">
                    {cat.productsCount}
                  </td>
                  {canEdit && (
                    <td className="py-3.5 pl-3 pr-5 text-right whitespace-nowrap">
                      <div className="inline-flex items-center justify-end gap-1.5">
                        <Button
                          variant="ghost"
                          size="xs"
                          aria-label={`Edit ${cat.name}`}
                          onClick={() => openEditCategory(cat)}
                        >
                          <Pencil className="w-3.5 h-3.5" />
                          Edit
                        </Button>
                        <Button
                          variant="danger"
                          size="xs"
                          disabled={cat.productsCount > 0 || cat.childrenCount > 0}
                          title={
                            cat.productsCount > 0
                              ? `Used by ${cat.productsCount} product(s)`
                              : cat.childrenCount > 0
                                ? `Has ${cat.childrenCount} sub-categorie(s)`
                                : `Delete ${cat.name}`
                          }
                          aria-label={`Delete ${cat.name}`}
                          onClick={() => setDeleteCategoryTarget(cat)}
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                          Delete
                        </Button>
                      </div>
                    </td>
                  )}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      <Modal
        open={brandModalOpen}
        title={editingBrand ? 'Edit Brand' : 'New Brand'}
        subtitle="Slug is generated automatically from the brand name"
        onClose={() => setBrandModalOpen(false)}
      >
        <form onSubmit={handleSaveBrand} className="space-y-4">
          {brandFormError && <ErrorBanner message={brandFormError} />}
          <div>
            <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
              Brand Name
            </label>
            <input
              required
              value={brandName}
              onChange={(e) => setBrandName(e.target.value)}
              placeholder="e.g. Atelier Nusantara"
              className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
            />
          </div>
          <div>
            <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
              Description (optional)
            </label>
            <textarea
              rows={3}
              value={brandDescription}
              onChange={(e) => setBrandDescription(e.target.value)}
              className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
            />
          </div>
          <div>
            <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
              Website URL (optional)
            </label>
            <input
              type="url"
              value={brandWebsiteUrl}
              onChange={(e) => setBrandWebsiteUrl(e.target.value)}
              placeholder="https://..."
              className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
            />
          </div>
          <div className="pt-2 flex justify-end gap-2">
            <Button
              type="button"
              variant="secondary"
              onClick={() => setBrandModalOpen(false)}
            >
              Cancel
            </Button>
            <Button type="submit" disabled={savingBrand}>
              {savingBrand
                ? 'Saving...'
                : editingBrand
                  ? 'Save Changes'
                  : 'Create Brand'}
            </Button>
          </div>
        </form>
      </Modal>

      <Modal
        open={categoryModalOpen}
        title={editingCategory ? 'Edit Category' : 'New Category'}
        subtitle="Map each catalog category to a wardrobe slot for outfit recommendations"
        onClose={() => setCategoryModalOpen(false)}
      >
        <form onSubmit={handleSaveCategory} className="space-y-4">
          {categoryFormError && <ErrorBanner message={categoryFormError} />}
          <div>
            <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
              Category Name
            </label>
            <input
              required
              value={categoryName}
              onChange={(e) => setCategoryName(e.target.value)}
              placeholder="e.g. Dresses & Jumpsuits"
              className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
            />
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Wardrobe Slot
              </label>
              <select
                value={categorySlot}
                onChange={(e) =>
                  setCategorySlot(e.target.value as '' | WardrobeCategory)
                }
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              >
                <option value="">None</option>
                {WARDROBE_SLOTS.map((slot) => (
                  <option key={slot} value={slot}>
                    {slot}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Display Order
              </label>
              <input
                type="number"
                min={0}
                value={categoryOrder}
                onChange={(e) => setCategoryOrder(e.target.value)}
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
              />
            </div>
          </div>
          <div>
            <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
              Description (optional)
            </label>
            <textarea
              rows={3}
              value={categoryDescription}
              onChange={(e) => setCategoryDescription(e.target.value)}
              className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
            />
          </div>
          <div className="pt-2 flex justify-end gap-2">
            <Button
              type="button"
              variant="secondary"
              onClick={() => setCategoryModalOpen(false)}
            >
              Cancel
            </Button>
            <Button type="submit" disabled={savingCategory}>
              {savingCategory
                ? 'Saving...'
                : editingCategory
                  ? 'Save Changes'
                  : 'Create Category'}
            </Button>
          </div>
        </form>
      </Modal>

      <ConfirmDialog
        open={Boolean(deleteBrandTarget)}
        title="Delete Brand?"
        description={`Permanently delete brand "${deleteBrandTarget?.name}"? Only unused brands can be deleted.`}
        confirmLabel="Delete Brand"
        onCancel={() => setDeleteBrandTarget(null)}
        onConfirm={() => {
          if (deleteBrandTarget) {
            void handleDeleteBrand(deleteBrandTarget);
          }
        }}
      />

      <ConfirmDialog
        open={Boolean(deleteCategoryTarget)}
        title="Delete Category?"
        description={`Permanently delete category "${deleteCategoryTarget?.name}"? Only unused categories without sub-categories can be deleted.`}
        confirmLabel="Delete Category"
        onCancel={() => setDeleteCategoryTarget(null)}
        onConfirm={() => {
          if (deleteCategoryTarget) {
            void handleDeleteCategory(deleteCategoryTarget);
          }
        }}
      />
    </div>
  );
}
