import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type ChangeEvent,
  type FormEvent,
} from 'react';
import {
  ImagePlus,
  Pencil,
  Plus,
  RefreshCw,
  Search,
  Trash2,
  Upload,
} from 'lucide-react';
import { adminApi, ApiError } from '../lib/api';
import {
  formatCurrency,
  formatLabel,
  formatPriceInput,
  parsePriceInput,
  resolveAssetUrl,
} from '../lib/format';
import type {
  AdminProduct,
  AdminVariant,
  CatalogRefItem,
  ProductStatus,
  UserRole,
  WardrobeCategory,
  WardrobeOccasion,
  WardrobePattern,
  WardrobeSeason,
  WardrobeStyle,
} from '../lib/types';
import {
  Button,
  ConfirmDialog,
  EmptyState,
  ErrorBanner,
  Modal,
  SkeletonRows,
  StatusBadge,
} from '../components/ui';

const CATEGORIES: WardrobeCategory[] = [
  'TOPS',
  'BOTTOMS',
  'OUTERWEAR',
  'FOOTWEAR',
  'ACCESSORIES',
];

const PRESET_SIZES = ['S', 'M', 'L', 'XL', 'One Size'] as const;

const PATTERNS: WardrobePattern[] = [
  'SOLID',
  'STRIPED',
  'CHECKED',
  'PLAID',
  'GRAPHIC',
  'FLORAL',
  'CAMOUFLAGE',
  'ABSTRACT',
  'COLORBLOCK',
  'OTHER',
];

const STYLES: WardrobeStyle[] = [
  'CASUAL',
  'SMART_CASUAL',
  'FORMAL',
  'STREETWEAR',
  'SPORTY',
  'MINIMAL',
  'VINTAGE',
  'WORKWEAR',
  'PREPPY',
  'OTHER',
];

const SEASONS: WardrobeSeason[] = [
  'ALL_SEASON',
  'SPRING',
  'SUMMER',
  'AUTUMN',
  'WINTER',
];

const OCCASIONS: WardrobeOccasion[] = [
  'CAMPUS',
  'CASUAL',
  'WORK',
  'DINNER',
  'FORMAL_EVENT',
  'PARTY',
  'SPORT',
  'TRAVEL',
  'OUTDOOR',
  'DAILY',
  'OTHER',
];

const FORMALITY_OPTIONS = [
  { value: '1', label: '1 — Ultra Casual' },
  { value: '2', label: '2 — Casual' },
  { value: '3', label: '3 — Smart Casual' },
  { value: '4', label: '4 — Semi-Formal' },
  { value: '5', label: '5 — Formal / Black Tie' },
] as const;

export function CatalogPage({
  token,
  userRole,
  onUnauthorized,
}: {
  token: string;
  userRole: UserRole;
  onUnauthorized: () => void;
}) {
  const canEdit = userRole === 'ADMIN' || userRole === 'CATALOG_MANAGER';
  const fileInputRef = useRef<HTMLInputElement | null>(null);

  const [products, setProducts] = useState<AdminProduct[]>([]);
  const [categories, setCategories] = useState<CatalogRefItem[]>([]);
  const [brands, setBrands] = useState<CatalogRefItem[]>([]);
  const [statusFilter, setStatusFilter] = useState<'' | ProductStatus>('');
  const [query, setQuery] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<AdminProduct | null>(null);
  const [saving, setSaving] = useState(false);
  const [uploadingImages, setUploadingImages] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);

  const [name, setName] = useState('');
  const [description, setDescription] = useState('');
  const [brandId, setBrandId] = useState('');
  const [categoryId, setCategoryId] = useState('');
  const [wardrobeCategory, setWardrobeCategory] =
    useState<WardrobeCategory>('TOPS');
  const [subcategory, setSubcategory] = useState('');
  const [primaryColor, setPrimaryColor] = useState('Ivory');
  const [secondaryColor, setSecondaryColor] = useState('');
  const [pattern, setPattern] = useState<WardrobePattern>('SOLID');
  const [material, setMaterial] = useState('');
  const [style, setStyle] = useState<'' | WardrobeStyle>('');
  const [formality, setFormality] = useState('');
  const [seasons, setSeasons] = useState<WardrobeSeason[]>(['ALL_SEASON']);
  const [occasions, setOccasions] = useState<WardrobeOccasion[]>([]);
  const [weightGrams, setWeightGrams] = useState('450');
  const [price, setPrice] = useState('450.000');
  const [status, setStatus] = useState<ProductStatus>('DRAFT');
  const [imageUrls, setImageUrls] = useState<string[]>([]);
  const [newImageUrl, setNewImageUrl] = useState('');
  const [initialSku, setInitialSku] = useState('');
  const [initialSize, setInitialSize] = useState('M');
  const [initialStock, setInitialStock] = useState('10');

  const [stockTarget, setStockTarget] = useState<AdminProduct | null>(null);
  const [stockDrafts, setStockDrafts] = useState<Record<string, number>>({});
  const [stockSavingId, setStockSavingId] = useState<string | null>(null);
  const [stockFeedback, setStockFeedback] = useState<string | null>(null);
  const [variantError, setVariantError] = useState<string | null>(null);
  const [variantSku, setVariantSku] = useState('');
  const [variantSize, setVariantSize] = useState('M');
  const [variantColor, setVariantColor] = useState('');
  const [variantStock, setVariantStock] = useState('10');
  const [variantPriceOverride, setVariantPriceOverride] = useState('');
  const [addingVariant, setAddingVariant] = useState(false);
  const [statusActionTarget, setStatusActionTarget] = useState<{
    product: AdminProduct;
    nextStatus: ProductStatus;
  } | null>(null);
  const [deleteProductTarget, setDeleteProductTarget] =
    useState<AdminProduct | null>(null);
  const [deleteVariantTarget, setDeleteVariantTarget] = useState<{
    productId: string;
    variant: AdminVariant;
  } | null>(null);
  const [quickAddKind, setQuickAddKind] = useState<
    'brand' | 'category' | null
  >(null);
  const [quickAddName, setQuickAddName] = useState('');
  const [quickAddSlot, setQuickAddSlot] = useState<WardrobeCategory>('TOPS');
  const [quickAddError, setQuickAddError] = useState<string | null>(null);
  const [quickAddSaving, setQuickAddSaving] = useState(false);

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const [prods, cats, brs] = await Promise.all([
        adminApi.listProducts(token, {
          status: statusFilter || undefined,
          q: query,
        }),
        adminApi.listCategories(token),
        adminApi.listBrands(token),
      ]);
      setProducts(prods);
      setCategories(cats);
      setBrands(brs);
    } catch (err) {
      if (err instanceof ApiError && err.status === 401) {
        onUnauthorized();
        return;
      }
      setError(err instanceof Error ? err.message : 'Unable to load catalog.');
    } finally {
      setLoading(false);
    }
  }, [token, statusFilter, query, onUnauthorized]);

  useEffect(() => {
    void load();
  }, [load]);

  function openCreateModal() {
    setEditing(null);
    setName('');
    setDescription('');
    setBrandId(brands[0]?.id ?? '');
    setCategoryId(categories[0]?.id ?? '');
    setWardrobeCategory('TOPS');
    setSubcategory('');
    setPrimaryColor('Ivory');
    setSecondaryColor('');
    setPattern('SOLID');
    setMaterial('');
    setStyle('');
    setFormality('');
    setSeasons(['ALL_SEASON']);
    setOccasions([]);
    setWeightGrams('450');
    setPrice('450.000');
    setStatus('DRAFT');
    setImageUrls([]);
    setNewImageUrl('');
    setInitialSku('');
    setInitialSize('M');
    setInitialStock('10');
    setFormError(null);
    setModalOpen(true);
  }

  function openEditModal(product: AdminProduct) {
    setEditing(product);
    setName(product.name);
    setDescription(product.description);
    setBrandId(product.brandId);
    setCategoryId(product.categoryId);
    setWardrobeCategory(product.wardrobeCategory);
    setSubcategory(product.subcategory ?? '');
    setPrimaryColor(product.primaryColor);
    setSecondaryColor(product.secondaryColor ?? '');
    setPattern(product.pattern ?? 'SOLID');
    setMaterial(product.material ?? '');
    setStyle(product.style ?? '');
    setFormality(product.formality ? String(product.formality) : '');
    setSeasons(product.seasons ?? []);
    setOccasions(product.occasions ?? []);
    setWeightGrams(String(product.weightGrams || 450));
    setPrice(formatPriceInput(product.price));
    setStatus(product.status);
    setImageUrls(
      product.images?.length > 0
        ? product.images.map((img) => img.imageUrl)
        : product.primaryImageUrl
          ? [product.primaryImageUrl]
          : [],
    );
    setNewImageUrl('');
    setFormError(null);
    setModalOpen(true);
  }

  function buildSuggestedSku(productName: string, size: string): string {
    const prefix = productName
      .trim()
      .toUpperCase()
      .replace(/[^A-Z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '')
      .slice(0, 10);
    const cleanSize = size
      .trim()
      .toUpperCase()
      .replace(/[^A-Z0-9]+/g, '')
      .slice(0, 6);
    const suffix = Math.random().toString(36).slice(2, 5).toUpperCase();
    return `${prefix || 'WS'}-${cleanSize || 'M'}-${suffix}`;
  }

  function findDuplicateVariant(
    variants: AdminVariant[],
    sizeValue: string,
    colorValue: string | null,
  ): AdminVariant | undefined {
    const normalizedSize = sizeValue.trim().toLowerCase();
    const normalizedColor = colorValue?.trim().toLowerCase() || null;
    if (!normalizedSize) return undefined;
    return variants.find(
      (v) =>
        v.size.trim().toLowerCase() === normalizedSize &&
        (v.color?.trim().toLowerCase() || null) === normalizedColor,
    );
  }

  function openStockModal(product: AdminProduct) {
    const drafts: Record<string, number> = {};
    for (const v of product.variants) {
      drafts[v.id] = v.inventoryQuantity;
    }
    const defaultColor = product.primaryColor;
    const nextSize =
      PRESET_SIZES.find(
        (sz) => !findDuplicateVariant(product.variants, sz, defaultColor),
      ) ?? 'M';
    setStockDrafts(drafts);
    setStockFeedback(null);
    setVariantError(null);
    setVariantSize(nextSize);
    setVariantColor(defaultColor);
    setVariantStock('10');
    setVariantPriceOverride('');
    setVariantSku(buildSuggestedSku(product.name, nextSize));
    setStockTarget(product);
  }

  function handleAddImageUrl() {
    const trimmed = newImageUrl.trim();
    if (!trimmed) return;
    if (imageUrls.length >= 10) {
      setFormError('Maximum 10 images per product.');
      return;
    }
    if (!imageUrls.includes(trimmed)) {
      setImageUrls((prev) => [...prev, trimmed]);
    }
    setNewImageUrl('');
    setFormError(null);
  }

  async function handleFileUpload(e: ChangeEvent<HTMLInputElement>) {
    const files = Array.from(e.target.files ?? []);
    e.target.value = '';
    if (files.length === 0) return;

    const remaining = 10 - imageUrls.length;
    if (remaining <= 0) {
      setFormError('Maximum 10 images per product.');
      return;
    }

    setUploadingImages(true);
    setFormError(null);
    try {
      const uploadedUrls: string[] = [];
      for (const file of files.slice(0, remaining)) {
        const result = await adminApi.uploadProductImage(token, file);
        uploadedUrls.push(result.imageUrl);
      }
      setImageUrls((prev) => [...prev, ...uploadedUrls]);
    } catch (err) {
      setFormError(
        err instanceof Error ? err.message : 'Unable to upload image.',
      );
    } finally {
      setUploadingImages(false);
    }
  }

  async function handleQuickAdd(e: FormEvent) {
    e.preventDefault();
    if (!quickAddKind) return;
    const trimmed = quickAddName.trim();
    if (!trimmed) {
      setQuickAddError('Name is required.');
      return;
    }
    setQuickAddSaving(true);
    setQuickAddError(null);
    try {
      if (quickAddKind === 'brand') {
        const created = await adminApi.createBrand(token, { name: trimmed });
        setBrands((prev) =>
          [...prev, { id: created.id, name: created.name, slug: created.slug }].sort(
            (a, b) => a.name.localeCompare(b.name),
          ),
        );
        setBrandId(created.id);
      } else {
        const created = await adminApi.createCategory(token, {
          name: trimmed,
          wardrobeCategory: quickAddSlot,
          displayOrder: categories.length + 1,
        });
        setCategories((prev) => [
          ...prev,
          { id: created.id, name: created.name, slug: created.slug },
        ]);
        setCategoryId(created.id);
        setWardrobeCategory(quickAddSlot);
      }
      setQuickAddKind(null);
      setQuickAddName('');
    } catch (err) {
      setQuickAddError(
        err instanceof Error
          ? err.message
          : `Unable to add ${quickAddKind}.`,
      );
    } finally {
      setQuickAddSaving(false);
    }
  }

  function makePrimaryImage(index: number) {
    if (index <= 0 || index >= imageUrls.length) return;
    setImageUrls((prev) => {
      const chosen = prev[index];
      return [chosen, ...prev.filter((_, i) => i !== index)];
    });
  }

  function removeImageAt(index: number) {
    setImageUrls((prev) => prev.filter((_, i) => i !== index));
  }

  async function handleSaveProduct(e: FormEvent) {
    e.preventDefault();
    setSaving(true);
    setFormError(null);
    try {
      const parsedWeight = Math.max(1, Math.floor(Number(weightGrams) || 450));
      const parsedFormality = formality ? Number(formality) : null;
      if (editing) {
        await adminApi.updateProduct(token, editing.id, {
          name,
          description,
          brandId,
          categoryId,
          wardrobeCategory,
          subcategory: subcategory.trim() || null,
          primaryColor,
          secondaryColor: secondaryColor.trim() || null,
          pattern,
          material: material.trim() || null,
          style: style || null,
          formality: parsedFormality,
          seasons,
          occasions,
          weightGrams: parsedWeight,
          price: parsePriceInput(price),
          status,
          imageUrls,
        });
      } else {
        await adminApi.createProduct(token, {
          name,
          description,
          brandId,
          categoryId,
          wardrobeCategory,
          subcategory: subcategory.trim() || undefined,
          primaryColor,
          secondaryColor: secondaryColor.trim() || undefined,
          pattern,
          material: material.trim() || undefined,
          style: style || null,
          formality: parsedFormality,
          seasons,
          occasions,
          weightGrams: parsedWeight,
          price: parsePriceInput(price),
          status,
          imageUrls,
          initialSku: initialSku.trim() || undefined,
          initialSize: initialSize.trim() || undefined,
          initialStock: Number(initialStock) || 0,
        });
      }
      setModalOpen(false);
      await load();
    } catch (err) {
      setFormError(
        err instanceof Error ? err.message : 'Unable to save product.',
      );
    } finally {
      setSaving(false);
    }
  }

  async function handleChangeProductStatus(
    product: AdminProduct,
    nextStatus: ProductStatus,
  ) {
    try {
      await adminApi.updateProduct(token, product.id, { status: nextStatus });
      setStatusActionTarget(null);
      await load();
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Unable to update product status.',
      );
      setStatusActionTarget(null);
    }
  }

  async function handleDeleteProduct(product: AdminProduct) {
    setError(null);
    try {
      await adminApi.deleteProduct(token, product.id);
      setDeleteProductTarget(null);
      if (stockTarget?.id === product.id) {
        setStockTarget(null);
      }
      await load();
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Unable to delete product.',
      );
      setDeleteProductTarget(null);
    }
  }

  async function handleDeleteVariant(
    productId: string,
    variant: AdminVariant,
  ) {
    setVariantError(null);
    setStockFeedback(null);
    try {
      await adminApi.deleteVariant(token, productId, variant.id);
      setDeleteVariantTarget(null);
      setStockTarget((prev) =>
        prev && prev.id === productId
          ? {
              ...prev,
              variants: prev.variants.filter((v) => v.id !== variant.id),
            }
          : prev,
      );
      setStockDrafts((prev) => {
        const next = { ...prev };
        delete next[variant.id];
        return next;
      });
      setStockFeedback(`Deleted variant ${variant.sku} (${variant.size}).`);
      await load();
    } catch (err) {
      setVariantError(
        err instanceof Error ? err.message : 'Unable to delete variant.',
      );
      setDeleteVariantTarget(null);
    }
  }

  async function handleSaveVariantStock(
    productId: string,
    variantId: string,
    inventoryQuantity: number,
    isAvailable: boolean,
  ) {
    const safeQty = Math.max(0, Math.floor(inventoryQuantity));
    setStockSavingId(variantId);
    setStockFeedback(null);
    try {
      await adminApi.updateVariant(token, productId, variantId, {
        inventoryQuantity: safeQty,
        isAvailable,
      });
      await load();
      setStockDrafts((prev) => ({ ...prev, [variantId]: safeQty }));
      setStockTarget((prev) =>
        prev
          ? {
              ...prev,
              variants: prev.variants.map((v) =>
                v.id === variantId
                  ? {
                      ...v,
                      inventoryQuantity: safeQty,
                      availableStock: Math.max(0, safeQty - v.reservedQuantity),
                      isAvailable,
                    }
                  : v,
              ),
            }
          : null,
      );
      setStockFeedback(`Saved stock: ${safeQty} physical units.`);
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Unable to update variant stock.',
      );
    } finally {
      setStockSavingId(null);
    }
  }

  async function handleAddVariant(e: FormEvent) {
    e.preventDefault();
    if (!stockTarget) return;
    const sku = variantSku.trim().toUpperCase();
    const size = variantSize.trim();
    const color = variantColor.trim() || null;
    if (!sku || !size) {
      setVariantError('SKU and size are required.');
      return;
    }

    const duplicate = findDuplicateVariant(stockTarget.variants, size, color);
    if (duplicate) {
      setVariantError(
        `Size "${size}"${color ? ` (${color})` : ''} already exists on this product (${duplicate.sku}). Disable and delete it first or choose another size.`,
      );
      return;
    }

    setAddingVariant(true);
    setVariantError(null);
    setStockFeedback(null);
    try {
      const qty = Math.max(0, Math.floor(Number(variantStock) || 0));
      const overrideDigits = variantPriceOverride.replace(/\D/g, '');
      const created = (await adminApi.createVariant(token, stockTarget.id, {
        sku,
        size,
        color: color ?? undefined,
        priceOverride: overrideDigits ? Number(overrideDigits) : null,
        inventoryQuantity: qty,
        isAvailable: true,
      })) as {
        id: string;
        sku: string;
        size: string;
        color: string | null;
        priceOverride: number | null;
        inventoryQuantity: number;
        reservedQuantity: number;
        isAvailable: boolean;
      };

      const nextVariant = {
        ...created,
        availableStock: Math.max(
          0,
          created.inventoryQuantity - (created.reservedQuantity ?? 0),
        ),
        reservedQuantity: created.reservedQuantity ?? 0,
      };
      const updatedVariants = [...stockTarget.variants, nextVariant];
      setStockDrafts((prev) => ({
        ...prev,
        [nextVariant.id]: nextVariant.inventoryQuantity,
      }));
      setStockTarget((prev) =>
        prev
          ? {
              ...prev,
              variants: updatedVariants,
            }
          : null,
      );
      const nextSuggestedSize =
        PRESET_SIZES.find(
          (sz) => !findDuplicateVariant(updatedVariants, sz, color),
        ) ?? size;
      setVariantSize(nextSuggestedSize);
      setVariantSku(buildSuggestedSku(stockTarget.name, nextSuggestedSize));
      setVariantPriceOverride('');
      setStockFeedback(`Added variant ${nextVariant.sku} (${nextVariant.size}).`);
      await load();
    } catch (err) {
      setVariantError(
        err instanceof Error ? err.message : 'Unable to add variant.',
      );
    } finally {
      setAddingVariant(false);
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-hairline pb-5">
        <div>
          <p className="font-mono-meta text-[10px] uppercase text-ink-muted">
            Catalog & Inventory
          </p>
          <h1 className="mt-1 text-4xl font-semibold text-ink">
            Products & Variants
          </h1>
        </div>
        <div className="flex gap-2">
          <Button variant="secondary" size="sm" onClick={() => void load()}>
            <RefreshCw className="w-3.5 h-3.5" />
            Refresh
          </Button>
          {canEdit && (
            <Button size="sm" onClick={openCreateModal}>
              <Plus className="w-3.5 h-3.5" />
              New Product
            </Button>
          )}
        </div>
      </div>

      <div className="flex flex-col md:flex-row gap-3 md:items-center md:justify-between">
        <div className="flex flex-wrap gap-1.5">
          {(['', 'PUBLISHED', 'DRAFT', 'ARCHIVED'] as const).map((s) => (
            <button
              key={s || 'ALL'}
              type="button"
              onClick={() => setStatusFilter(s)}
              className={`px-3 py-1.5 rounded border text-[11px] font-mono-meta uppercase cursor-pointer transition-colors ${
                statusFilter === s
                  ? 'bg-cta text-cta-ink border-cta'
                  : 'bg-surface text-ink-muted border-hairline hover:border-control-border'
              }`}
            >
              {s || 'All'}
            </button>
          ))}
        </div>

        <div className="relative w-full md:w-72">
          <Search className="w-4 h-4 text-ink-muted absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search name, slug, brand"
            className="w-full pl-9 pr-3 py-2 rounded bg-surface border border-hairline text-sm focus:outline-none focus:border-cta"
          />
        </div>
      </div>

      {error && <ErrorBanner message={error} onRetry={() => void load()} />}

      {loading ? (
        <SkeletonRows rows={6} />
      ) : products.length === 0 ? (
        <EmptyState
          title="No Products Found"
          description="Adjust your filters or add a new editorial product to the catalog."
          action={
            canEdit ? (
              <Button onClick={openCreateModal}>Add First Product</Button>
            ) : undefined
          }
        />
      ) : (
        <div className="bg-surface border border-hairline rounded overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b border-hairline font-mono-meta text-[10px] uppercase text-ink-muted whitespace-nowrap">
                <th className="py-3 pl-5 pr-3 font-medium">Product</th>
                <th className="py-3 px-2.5 font-medium">Brand / Category</th>
                <th className="py-3 px-2.5 font-medium">Status</th>
                <th className="py-3 px-2.5 font-medium text-right">Price</th>
                <th className="py-3 px-2.5 font-medium text-right">Stock</th>
                {canEdit && (
                  <th className="py-3 pl-3 pr-5 font-medium text-right">
                    Actions
                  </th>
                )}
              </tr>
            </thead>
            <tbody className="divide-y divide-hairline text-sm">
              {products.map((product) => {
                const totalAvail = product.variants.reduce(
                  (sum, v) => sum + v.availableStock,
                  0,
                );
                const thumb = resolveAssetUrl(
                  product.primaryImageUrl ?? product.images?.[0]?.imageUrl,
                );
                const extraCount = Math.max(
                  0,
                  (product.images?.length ?? 0) - 1,
                );
                return (
                  <tr key={product.id} className="hover:bg-sage-tint/45">
                    <td className="py-3 pl-5 pr-3 max-w-[230px]">
                      <div className="flex items-center gap-3">
                        <div className="relative w-11 h-13 shrink-0 rounded overflow-hidden bg-canvas border border-hairline flex items-center justify-center">
                          {thumb ? (
                            <img
                              src={thumb}
                              alt={product.name}
                              className="w-full h-full object-cover"
                            />
                          ) : (
                            <ImagePlus className="w-4 h-4 text-control-border" />
                          )}
                          {extraCount > 0 && (
                            <span className="absolute bottom-0.5 right-0.5 px-1 rounded bg-cta/85 text-cta-ink font-mono-meta text-[8px]">
                              +{extraCount}
                            </span>
                          )}
                        </div>
                        <div className="min-w-0">
                          <div className="font-medium text-ink truncate">
                            {product.name}
                          </div>
                          <div className="font-mono-meta text-[10px] text-ink-muted whitespace-nowrap">
                            {product.primaryColor} • {product.variants.length}{' '}
                            variant{product.variants.length === 1 ? '' : 's'}
                          </div>
                        </div>
                      </div>
                    </td>
                    <td className="py-3.5 px-2.5 text-xs text-ink-muted whitespace-nowrap">
                      <div className="text-ink">{product.brandName}</div>
                      <div>{product.categoryName}</div>
                    </td>
                    <td className="py-3.5 px-2.5 whitespace-nowrap">
                      <StatusBadge status={product.status} />
                    </td>
                    <td className="py-3.5 px-2.5 text-right font-mono-meta text-xs text-ink whitespace-nowrap">
                      {formatCurrency(product.price, product.currency)}
                    </td>
                    <td className="py-3.5 px-2.5 text-right font-mono-meta text-xs whitespace-nowrap">
                      <span
                        className={
                          totalAvail <= 5
                            ? 'text-warning font-medium'
                            : 'text-ink'
                        }
                      >
                        {totalAvail} avail
                      </span>
                    </td>
                    {canEdit && (
                      <td className="py-3.5 pl-3 pr-5 text-right whitespace-nowrap">
                        <div className="inline-flex items-center justify-end gap-1.5">
                          <Button
                            variant="secondary"
                            size="xs"
                            onClick={() => openStockModal(product)}
                          >
                            Stock
                          </Button>
                          <Button
                            variant="ghost"
                            size="xs"
                            aria-label={`Edit ${product.name}`}
                            title="Edit product"
                            onClick={() => openEditModal(product)}
                          >
                            <Pencil className="w-3.5 h-3.5" />
                          </Button>
                          {(product.status === 'DRAFT' ||
                            product.status === 'ARCHIVED') && (
                            <Button
                              variant="secondary"
                              size="xs"
                              onClick={() =>
                                setStatusActionTarget({
                                  product,
                                  nextStatus: 'PUBLISHED',
                                })
                              }
                            >
                              Publish
                            </Button>
                          )}
                          {product.status !== 'ARCHIVED' && (
                            <Button
                              variant="danger"
                              size="xs"
                              onClick={() =>
                                setStatusActionTarget({
                                  product,
                                  nextStatus: 'ARCHIVED',
                                })
                              }
                            >
                              Archive
                            </Button>
                          )}
                          {product.status === 'ARCHIVED' && (
                            <Button
                              variant="danger"
                              size="xs"
                              aria-label={`Delete ${product.name}`}
                              onClick={() => setDeleteProductTarget(product)}
                            >
                              <Trash2 className="w-3.5 h-3.5" />
                              Delete
                            </Button>
                          )}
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
        title={editing ? 'Edit Product' : 'New Product'}
        subtitle={
          editing
            ? editing.slug
            : 'Create a catalog item with multiple images and optional initial variant'
        }
        onClose={() => setModalOpen(false)}
        wide
      >
        <form onSubmit={handleSaveProduct} className="space-y-5">
          {formError && <ErrorBanner message={formError} />}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Product Name
              </label>
              <input
                required
                value={name}
                onChange={(e) => setName(e.target.value)}
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              />
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Price (IDR)
              </label>
              <input
                required
                type="text"
                inputMode="numeric"
                value={price}
                onChange={(e) => setPrice(formatPriceInput(e.target.value))}
                placeholder="300.000"
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
              />
            </div>
            <div>
              <div className="flex items-center justify-between mb-1">
                <label className="font-mono-meta text-[10px] uppercase text-ink-muted">
                  Brand
                </label>
                <button
                  type="button"
                  onClick={() => {
                    setQuickAddName('');
                    setQuickAddError(null);
                    setQuickAddKind('brand');
                  }}
                  className="font-mono-meta text-[9.5px] uppercase text-sage-ink hover:underline cursor-pointer"
                >
                  + New
                </button>
              </div>
              <select
                required
                value={brandId}
                onChange={(e) => setBrandId(e.target.value)}
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              >
                {brands.map((b) => (
                  <option key={b.id} value={b.id}>
                    {b.name}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <div className="flex items-center justify-between mb-1">
                <label className="font-mono-meta text-[10px] uppercase text-ink-muted">
                  Category
                </label>
                <button
                  type="button"
                  onClick={() => {
                    setQuickAddName('');
                    setQuickAddSlot(wardrobeCategory);
                    setQuickAddError(null);
                    setQuickAddKind('category');
                  }}
                  className="font-mono-meta text-[9.5px] uppercase text-sage-ink hover:underline cursor-pointer"
                >
                  + New
                </button>
              </div>
              <select
                required
                value={categoryId}
                onChange={(e) => setCategoryId(e.target.value)}
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              >
                {categories.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.name}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Wardrobe Slot
              </label>
              <select
                value={wardrobeCategory}
                onChange={(e) =>
                  setWardrobeCategory(e.target.value as WardrobeCategory)
                }
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              >
                {CATEGORIES.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Primary Color
              </label>
              <input
                required
                value={primaryColor}
                onChange={(e) => setPrimaryColor(e.target.value)}
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              />
            </div>
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Status
              </label>
              <select
                value={status}
                onChange={(e) => setStatus(e.target.value as ProductStatus)}
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              >
                <option value="DRAFT">DRAFT</option>
                <option value="PUBLISHED">PUBLISHED</option>
                <option value="ARCHIVED">ARCHIVED</option>
              </select>
            </div>
          </div>

          <div>
            <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
              Description
            </label>
            <textarea
              required
              rows={3}
              value={description}
              onChange={(e) => setDescription(e.target.value)}
              className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
            />
          </div>

          <div className="pt-4 border-t border-hairline space-y-4">
            <h3 className="font-mono-meta text-[10px] uppercase text-ink-muted">
              Garment Details &amp; Styling Metadata
            </h3>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Subcategory
                </label>
                <input
                  value={subcategory}
                  onChange={(e) => setSubcategory(e.target.value)}
                  placeholder="e.g. Utility Jacket"
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
                />
              </div>
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Material
                </label>
                <input
                  value={material}
                  onChange={(e) => setMaterial(e.target.value)}
                  placeholder="e.g. 100% Ripstop Cotton"
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
                />
              </div>
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Secondary Color
                </label>
                <input
                  value={secondaryColor}
                  onChange={(e) => setSecondaryColor(e.target.value)}
                  placeholder="Optional"
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
                />
              </div>
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Style
                </label>
                <select
                  value={style}
                  onChange={(e) =>
                    setStyle(e.target.value as '' | WardrobeStyle)
                  }
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
                >
                  <option value="">Not specified</option>
                  {STYLES.map((s) => (
                    <option key={s} value={s}>
                      {formatLabel(s)}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Pattern
                </label>
                <select
                  value={pattern}
                  onChange={(e) =>
                    setPattern(e.target.value as WardrobePattern)
                  }
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
                >
                  {PATTERNS.map((p) => (
                    <option key={p} value={p}>
                      {formatLabel(p)}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Formality
                </label>
                <select
                  value={formality}
                  onChange={(e) => setFormality(e.target.value)}
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
                >
                  <option value="">Not specified</option>
                  {FORMALITY_OPTIONS.map((opt) => (
                    <option key={opt.value} value={opt.value}>
                      {opt.label}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Weight (grams)
                </label>
                <input
                  type="number"
                  min={1}
                  value={weightGrams}
                  onChange={(e) => setWeightGrams(e.target.value)}
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
                />
              </div>
            </div>

            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1.5">
                Seasons
              </label>
              <div className="flex flex-wrap gap-1.5">
                {SEASONS.map((s) => {
                  const active = seasons.includes(s);
                  return (
                    <button
                      key={s}
                      type="button"
                      onClick={() =>
                        setSeasons((prev) =>
                          active ? prev.filter((x) => x !== s) : [...prev, s],
                        )
                      }
                      className={`px-2.5 py-1 rounded border font-mono-meta text-[10px] uppercase cursor-pointer transition-colors ${
                        active
                          ? 'bg-cta text-cta-ink border-cta'
                          : 'bg-surface text-ink-muted border-hairline hover:border-control-border'
                      }`}
                    >
                      {formatLabel(s)}
                    </button>
                  );
                })}
              </div>
            </div>

            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1.5">
                Occasions
              </label>
              <div className="flex flex-wrap gap-1.5">
                {OCCASIONS.map((o) => {
                  const active = occasions.includes(o);
                  return (
                    <button
                      key={o}
                      type="button"
                      onClick={() =>
                        setOccasions((prev) =>
                          active ? prev.filter((x) => x !== o) : [...prev, o],
                        )
                      }
                      className={`px-2.5 py-1 rounded border font-mono-meta text-[10px] uppercase cursor-pointer transition-colors ${
                        active
                          ? 'bg-cta text-cta-ink border-cta'
                          : 'bg-surface text-ink-muted border-hairline hover:border-control-border'
                      }`}
                    >
                      {formatLabel(o)}
                    </button>
                  );
                })}
              </div>
            </div>
          </div>

          <div className="pt-4 border-t border-hairline space-y-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <label className="font-mono-meta text-[10px] uppercase text-ink-muted">
                Product Images ({imageUrls.length}/10)
              </label>
              <div>
                <input
                  ref={fileInputRef}
                  type="file"
                  accept="image/jpeg,image/png,image/webp"
                  multiple
                  className="hidden"
                  onChange={handleFileUpload}
                />
                <Button
                  type="button"
                  variant="secondary"
                  size="sm"
                  disabled={uploadingImages || imageUrls.length >= 10}
                  onClick={() => fileInputRef.current?.click()}
                >
                  <Upload className="w-3.5 h-3.5" />
                  {uploadingImages ? 'Uploading...' : 'Upload Images'}
                </Button>
              </div>
            </div>

            <div className="flex gap-2">
              <input
                type="url"
                value={newImageUrl}
                onChange={(e) => setNewImageUrl(e.target.value)}
                placeholder="Paste image URL (https://...) and click Add"
                className="flex-1 px-3 py-2 rounded bg-surface border border-hairline text-xs"
              />
              <Button
                type="button"
                variant="secondary"
                size="sm"
                onClick={handleAddImageUrl}
              >
                Add URL
              </Button>
            </div>

            {imageUrls.length > 0 && (
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 pt-1">
                {imageUrls.map((url, idx) => {
                  const preview = resolveAssetUrl(url) ?? url;
                  return (
                    <div
                      key={`${url}-${idx}`}
                      className="rounded border border-hairline bg-surface overflow-hidden flex flex-col"
                    >
                      <div className="relative aspect-[4/5] bg-canvas">
                        <img
                          src={preview}
                          alt={`Product ${idx + 1}`}
                          className="w-full h-full object-cover"
                        />
                        {idx === 0 && (
                          <span className="absolute top-1.5 left-1.5 px-1.5 py-0.5 rounded bg-cta text-cta-ink font-mono-meta text-[8px] uppercase">
                            Primary
                          </span>
                        )}
                      </div>
                      <div className="p-1.5 flex items-center justify-between gap-1">
                        {idx > 0 ? (
                          <button
                            type="button"
                            onClick={() => makePrimaryImage(idx)}
                            className="font-mono-meta text-[9px] uppercase text-sage-ink hover:underline cursor-pointer"
                          >
                            Set Primary
                          </button>
                        ) : (
                          <span className="font-mono-meta text-[9px] uppercase text-ink-muted">
                            Cover
                          </span>
                        )}
                        <button
                          type="button"
                          aria-label={`Remove image ${idx + 1}`}
                          onClick={() => removeImageAt(idx)}
                          className="p-1 rounded text-danger hover:bg-danger-tint cursor-pointer"
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                        </button>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </div>

          {!editing && (
            <div className="pt-3 border-t border-hairline grid grid-cols-1 md:grid-cols-3 gap-4">
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Initial SKU (optional)
                </label>
                <input
                  value={initialSku}
                  onChange={(e) => setInitialSku(e.target.value)}
                  placeholder="WS-SHIRT-001"
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
                />
              </div>
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Initial Size
                </label>
                <input
                  value={initialSize}
                  onChange={(e) => setInitialSize(e.target.value)}
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
                />
              </div>
              <div>
                <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                  Initial Stock
                </label>
                <input
                  type="number"
                  min="0"
                  value={initialStock}
                  onChange={(e) => setInitialStock(e.target.value)}
                  className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm font-mono-meta"
                />
              </div>
            </div>
          )}

          <div className="pt-4 flex justify-end gap-2">
            <Button
              type="button"
              variant="secondary"
              onClick={() => setModalOpen(false)}
            >
              Cancel
            </Button>
            <Button type="submit" disabled={saving || uploadingImages}>
              {saving
                ? 'Saving...'
                : editing
                  ? 'Save Changes'
                  : 'Create Product'}
            </Button>
          </div>
        </form>
      </Modal>

      <Modal
        open={Boolean(stockTarget)}
        title={stockTarget?.name ?? 'Variant Stock'}
        subtitle="Set exact physical inventory (Available = Physical − Reserved)"
        onClose={() => setStockTarget(null)}
        wide
      >
        {stockTarget && (() => {
          const duplicateVariant = findDuplicateVariant(
            stockTarget.variants,
            variantSize,
            variantColor,
          );
          return (
            <div className="space-y-3">
              {stockFeedback && (
                <div className="p-3 rounded bg-sage-tint border border-sage/60 text-xs text-sage-ink">
                  {stockFeedback}
                </div>
              )}
              {stockTarget.variants.length === 0 ? (
                <p className="text-sm text-ink-muted">
                  No variants configured yet. Use the form below to add your first variant.
                </p>
              ) : (
                stockTarget.variants.map((variant) => {
                  const draftQty =
                    stockDrafts[variant.id] ?? variant.inventoryQuantity;
                  const previewAvail = Math.max(
                    0,
                    draftQty - variant.reservedQuantity,
                  );
                  const isSaving = stockSavingId === variant.id;
                  return (
                    <div
                      key={variant.id}
                      className={`p-4 rounded bg-surface border border-hairline flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 ${
                        variant.isAvailable ? '' : 'opacity-75'
                      }`}
                    >
                      <div>
                        <div className="flex flex-wrap items-center gap-2 font-mono-meta text-xs text-ink">
                          <span>
                            {variant.sku} • Size {variant.size}
                            {variant.color ? ` • ${variant.color}` : ''}
                          </span>
                          {!variant.isAvailable && (
                            <span className="px-1.5 py-0.5 rounded bg-danger-tint border border-danger/35 text-danger text-[9px] uppercase">
                              Disabled
                            </span>
                          )}
                        </div>
                        <div className="mt-1 text-xs text-ink-muted flex flex-wrap gap-3">
                          <span>
                            Physical:{' '}
                            <strong className="text-ink">
                              {variant.inventoryQuantity}
                            </strong>
                          </span>
                          <span>
                            Reserved:{' '}
                            <strong className="text-ink">
                              {variant.reservedQuantity}
                            </strong>
                          </span>
                          <span>
                            Available:{' '}
                            <strong
                              className={
                                previewAvail <= 5
                                  ? 'text-warning'
                                  : 'text-sage-ink'
                              }
                            >
                              {previewAvail}
                            </strong>
                          </span>
                        </div>
                      </div>

                      <div className="flex flex-wrap items-center gap-1.5">
                        <Button
                          variant="secondary"
                          size="sm"
                          onClick={() =>
                            setStockDrafts((prev) => ({
                              ...prev,
                              [variant.id]: Math.max(0, draftQty - 1),
                            }))
                          }
                        >
                          -1
                        </Button>
                        <input
                          type="number"
                          min={0}
                          value={draftQty}
                          onChange={(e) => {
                            const parsed = Number(e.target.value);
                            setStockDrafts((prev) => ({
                              ...prev,
                              [variant.id]: Number.isFinite(parsed)
                                ? Math.max(0, Math.floor(parsed))
                                : 0,
                            }));
                          }}
                          className="w-16 px-2 py-1.5 rounded bg-canvas border border-hairline text-center font-mono-meta text-xs text-ink"
                        />
                        <Button
                          variant="secondary"
                          size="sm"
                          onClick={() =>
                            setStockDrafts((prev) => ({
                              ...prev,
                              [variant.id]: draftQty + 1,
                            }))
                          }
                        >
                          +1
                        </Button>
                        <Button
                          variant="secondary"
                          size="sm"
                          onClick={() =>
                            setStockDrafts((prev) => ({
                              ...prev,
                              [variant.id]: draftQty + 5,
                            }))
                          }
                        >
                          +5
                        </Button>
                        <Button
                          size="sm"
                          disabled={isSaving}
                          onClick={() =>
                            void handleSaveVariantStock(
                              stockTarget.id,
                              variant.id,
                              draftQty,
                              variant.isAvailable,
                            )
                          }
                        >
                          {isSaving ? 'Saving...' : 'Save'}
                        </Button>
                        <Button
                          variant={variant.isAvailable ? 'ghost' : 'secondary'}
                          size="sm"
                          disabled={isSaving}
                          onClick={() =>
                            void handleSaveVariantStock(
                              stockTarget.id,
                              variant.id,
                              draftQty,
                              !variant.isAvailable,
                            )
                          }
                        >
                          {variant.isAvailable ? 'Disable' : 'Enable'}
                        </Button>
                        {!variant.isAvailable && (
                          <Button
                            variant="danger"
                            size="sm"
                            disabled={isSaving}
                            aria-label={`Delete variant ${variant.sku}`}
                            onClick={() =>
                              setDeleteVariantTarget({
                                productId: stockTarget.id,
                                variant,
                              })
                            }
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                            Delete
                          </Button>
                        )}
                      </div>
                    </div>
                  );
                })
              )}

              <form
                onSubmit={handleAddVariant}
                className="mt-4 pt-4 border-t border-hairline space-y-3"
              >
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <h3 className="font-mono-meta text-[10px] uppercase text-ink-muted">
                    + Add New Variant
                  </h3>
                  <div className="flex flex-wrap gap-1">
                    {PRESET_SIZES.map((sz) => {
                      const exists = Boolean(
                        findDuplicateVariant(
                          stockTarget.variants,
                          sz,
                          variantColor,
                        ),
                      );
                      const isSelected =
                        variantSize.trim().toLowerCase() === sz.toLowerCase();
                      return (
                        <button
                          key={sz}
                          type="button"
                          disabled={exists}
                          title={
                            exists
                              ? `Size ${sz} already exists for ${variantColor.trim() || 'this product'}`
                              : `Use size ${sz}`
                          }
                          onClick={() => {
                            setVariantSize(sz);
                            setVariantError(null);
                            setVariantSku(
                              buildSuggestedSku(stockTarget.name, sz),
                            );
                          }}
                          className={`px-2 py-0.5 rounded border font-mono-meta text-[10px] ${
                            exists
                              ? 'bg-canvas text-ink-muted border-hairline opacity-45 line-through cursor-not-allowed'
                              : isSelected
                                ? 'bg-cta text-cta-ink border-cta cursor-pointer'
                                : 'bg-surface text-ink-muted border-hairline hover:border-control-border cursor-pointer'
                          }`}
                        >
                          {sz}
                        </button>
                      );
                    })}
                  </div>
                </div>

                {variantError && <ErrorBanner message={variantError} />}
                {!variantError && duplicateVariant && (
                  <p className="text-xs text-warning">
                    Size &ldquo;{variantSize.trim()}&rdquo;
                    {variantColor.trim() ? ` (${variantColor.trim()})` : ''} already exists (
                    {duplicateVariant.sku}). Disable &amp; delete it first or pick another size.
                  </p>
                )}

                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-2.5">
                  <div className="lg:col-span-2">
                    <div className="flex items-center justify-between mb-1">
                      <label className="font-mono-meta text-[9.5px] uppercase text-ink-muted">
                        SKU
                      </label>
                      <button
                        type="button"
                        onClick={() =>
                          setVariantSku(
                            buildSuggestedSku(stockTarget.name, variantSize),
                          )
                        }
                        className="font-mono-meta text-[9px] uppercase text-sage-ink underline cursor-pointer"
                      >
                        Auto
                      </button>
                    </div>
                    <input
                      required
                      value={variantSku}
                      onChange={(e) => setVariantSku(e.target.value)}
                      placeholder="WS-ITEM-M"
                      className="w-full px-2.5 py-2 rounded bg-surface border border-hairline text-xs font-mono-meta"
                    />
                  </div>
                  <div>
                    <label className="block font-mono-meta text-[9.5px] uppercase text-ink-muted mb-1">
                      Size
                    </label>
                    <input
                      required
                      value={variantSize}
                      onChange={(e) => {
                        setVariantSize(e.target.value);
                        setVariantError(null);
                      }}
                      placeholder="M / 42"
                      className="w-full px-2.5 py-2 rounded bg-surface border border-hairline text-xs"
                    />
                  </div>
                  <div>
                    <label className="block font-mono-meta text-[9.5px] uppercase text-ink-muted mb-1">
                      Color
                    </label>
                    <input
                      value={variantColor}
                      onChange={(e) => {
                        setVariantColor(e.target.value);
                        setVariantError(null);
                      }}
                      placeholder={stockTarget.primaryColor}
                      className="w-full px-2.5 py-2 rounded bg-surface border border-hairline text-xs"
                    />
                  </div>
                  <div>
                    <label className="block font-mono-meta text-[9.5px] uppercase text-ink-muted mb-1">
                      Initial Stock
                    </label>
                    <input
                      type="number"
                      min={0}
                      required
                      value={variantStock}
                      onChange={(e) => setVariantStock(e.target.value)}
                      className="w-full px-2.5 py-2 rounded bg-surface border border-hairline text-xs font-mono-meta"
                    />
                  </div>
                </div>

                <div className="flex flex-wrap items-end justify-between gap-3">
                  <div className="w-full sm:w-52">
                    <label className="block font-mono-meta text-[9.5px] uppercase text-ink-muted mb-1">
                      Price Override (optional)
                    </label>
                    <input
                      type="text"
                      inputMode="numeric"
                      value={variantPriceOverride}
                      onChange={(e) =>
                        setVariantPriceOverride(
                          formatPriceInput(e.target.value),
                        )
                      }
                      placeholder={`Default ${formatPriceInput(stockTarget.price)}`}
                      className="w-full px-2.5 py-2 rounded bg-surface border border-hairline text-xs font-mono-meta"
                    />
                  </div>
                  <Button
                    type="submit"
                    size="sm"
                    disabled={addingVariant || Boolean(duplicateVariant)}
                  >
                    <Plus className="w-3.5 h-3.5" />
                    {addingVariant ? 'Adding...' : 'Add Variant'}
                  </Button>
                </div>
              </form>
            </div>
          );
        })()}
      </Modal>

      <ConfirmDialog
        open={Boolean(statusActionTarget)}
        title={
          statusActionTarget?.nextStatus === 'PUBLISHED'
            ? 'Publish Product?'
            : 'Archive Product?'
        }
        description={
          statusActionTarget?.nextStatus === 'PUBLISHED'
            ? `Make "${statusActionTarget.product.name}" visible in the storefront catalog?`
            : `Archive "${statusActionTarget?.product.name}"? It will be hidden from the customer storefront and blocked from new checkouts.`
        }
        confirmLabel={
          statusActionTarget?.nextStatus === 'PUBLISHED' ? 'Publish' : 'Archive'
        }
        confirmVariant={
          statusActionTarget?.nextStatus === 'PUBLISHED' ? 'primary' : 'danger'
        }
        onCancel={() => setStatusActionTarget(null)}
        onConfirm={() => {
          if (statusActionTarget) {
            void handleChangeProductStatus(
              statusActionTarget.product,
              statusActionTarget.nextStatus,
            );
          }
        }}
      />

      <ConfirmDialog
        open={Boolean(deleteProductTarget)}
        title="Delete Archived Product?"
        description={`Permanently delete "${deleteProductTarget?.name}" and its unused variants? Products referenced by existing orders cannot be deleted.`}
        confirmLabel="Delete Product"
        onCancel={() => setDeleteProductTarget(null)}
        onConfirm={() => {
          if (deleteProductTarget) {
            void handleDeleteProduct(deleteProductTarget);
          }
        }}
      />

      <ConfirmDialog
        open={Boolean(deleteVariantTarget)}
        title="Delete Disabled Variant?"
        description={`Permanently delete variant "${deleteVariantTarget?.variant.sku}" (Size ${deleteVariantTarget?.variant.size})? Variants referenced by existing orders cannot be deleted.`}
        confirmLabel="Delete Variant"
        onCancel={() => setDeleteVariantTarget(null)}
        onConfirm={() => {
          if (deleteVariantTarget) {
            void handleDeleteVariant(
              deleteVariantTarget.productId,
              deleteVariantTarget.variant,
            );
          }
        }}
      />

      <Modal
        open={Boolean(quickAddKind)}
        title={quickAddKind === 'brand' ? 'Quick Add Brand' : 'Quick Add Category'}
        subtitle="Added immediately and selected in the product form"
        onClose={() => setQuickAddKind(null)}
      >
        <form onSubmit={handleQuickAdd} className="space-y-4">
          {quickAddError && <ErrorBanner message={quickAddError} />}
          <div>
            <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
              {quickAddKind === 'brand' ? 'Brand Name' : 'Category Name'}
            </label>
            <input
              required
              autoFocus
              value={quickAddName}
              onChange={(e) => setQuickAddName(e.target.value)}
              placeholder={
                quickAddKind === 'brand'
                  ? 'e.g. Atelier Nusantara'
                  : 'e.g. Dresses & Jumpsuits'
              }
              className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
            />
          </div>
          {quickAddKind === 'category' && (
            <div>
              <label className="block font-mono-meta text-[10px] uppercase text-ink-muted mb-1">
                Wardrobe Slot
              </label>
              <select
                value={quickAddSlot}
                onChange={(e) =>
                  setQuickAddSlot(e.target.value as WardrobeCategory)
                }
                className="w-full px-3 py-2 rounded bg-surface border border-hairline text-sm"
              >
                {CATEGORIES.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            </div>
          )}
          <div className="pt-2 flex justify-end gap-2">
            <Button
              type="button"
              variant="secondary"
              onClick={() => setQuickAddKind(null)}
            >
              Cancel
            </Button>
            <Button type="submit" disabled={quickAddSaving}>
              {quickAddSaving
                ? 'Saving...'
                : quickAddKind === 'brand'
                  ? 'Add Brand'
                  : 'Add Category'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  );
}
