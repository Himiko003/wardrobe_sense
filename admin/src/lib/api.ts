import type {
  AdminBrand,
  AdminCategory,
  AdminOrderDetail,
  AdminOrderListItem,
  AdminProduct,
  AdminReview,
  AdminSummary,
  AdminUser,
  AdminVoucher,
  AuthSession,
  CatalogRefItem,
  ProductStatus,
  ShipmentStatus,
  VoucherType,
  WardrobeCategory,
  WardrobeOccasion,
  WardrobePattern,
  WardrobeSeason,
  WardrobeStyle,
} from './types';

const API_BASE = (import.meta.env.VITE_API_BASE_URL as string | undefined)?.replace(/\/+$/, '') || '/api/v1';
const STORAGE_KEY = 'ws_admin_session_v1';

export class ApiError extends Error {
  status: number;

  constructor(message: string, status: number) {
    super(message);
    this.status = status;
  }
}

export function loadSession(): AuthSession | null {
  try {
    const raw = sessionStorage.getItem(STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as AuthSession;
    if (!parsed?.accessToken || !parsed?.user?.role) return null;
    return parsed;
  } catch {
    return null;
  }
}

export function saveSession(session: AuthSession | null): void {
  if (!session) {
    sessionStorage.removeItem(STORAGE_KEY);
    return;
  }
  sessionStorage.setItem(STORAGE_KEY, JSON.stringify(session));
}

async function parseError(res: Response): Promise<string> {
  try {
    const data = (await res.json()) as { message?: string | string[] };
    if (Array.isArray(data?.message)) {
      return data.message.join(', ');
    }
    if (typeof data?.message === 'string' && data.message.trim()) {
      return data.message;
    }
  } catch {
    // Ignore parse error and fall back to status text.
  }
  return `Request failed (${res.status})`;
}

async function request<T>(
  path: string,
  options: RequestInit = {},
  token?: string | null,
): Promise<T> {
  const headers = new Headers(options.headers);
  headers.set('Accept', 'application/json');
  if (options.body !== undefined) {
    headers.set('Content-Type', 'application/json');
  }
  if (token) {
    headers.set('Authorization', `Bearer ${token}`);
  }

  const res = await fetch(`${API_BASE}${path}`, {
    ...options,
    headers,
  });

  if (!res.ok) {
    throw new ApiError(await parseError(res), res.status);
  }
  if (res.status === 204) {
    return undefined as T;
  }
  return (await res.json()) as T;
}

export const adminApi = {
  async login(email: string, password: string): Promise<AuthSession> {
    return request<AuthSession>('/auth/login', {
      method: 'POST',
      body: JSON.stringify({ email, password }),
    });
  },

  async logout(refreshToken: string | null, accessToken: string | null): Promise<void> {
    if (!refreshToken && !accessToken) return;
    try {
      await request<void>(
        '/auth/logout',
        {
          method: 'POST',
          body: JSON.stringify({ refreshToken: refreshToken ?? undefined }),
        },
        accessToken,
      );
    } catch {
      // Clear local session regardless of logout API response.
    }
  },

  async getSummary(token: string): Promise<AdminSummary> {
    return request<AdminSummary>('/admin/summary', {}, token);
  },

  async listOrders(
    token: string,
    params: { status?: string; q?: string },
  ): Promise<AdminOrderListItem[]> {
    const qs = new URLSearchParams();
    if (params.status) qs.set('status', params.status);
    if (params.q?.trim()) qs.set('q', params.q.trim());
    const suffix = qs.toString() ? `?${qs.toString()}` : '';
    return request<AdminOrderListItem[]>(`/admin/orders${suffix}`, {}, token);
  },

  async getOrderDetail(token: string, orderId: string): Promise<AdminOrderDetail> {
    return request<AdminOrderDetail>(`/admin/orders/${orderId}`, {}, token);
  },

  async createShipment(token: string, orderId: string): Promise<unknown> {
    return request(`/orders/${orderId}/shipment`, { method: 'POST' }, token);
  },

  async updateShipmentStatus(
    token: string,
    orderId: string,
    payload: {
      status: ShipmentStatus;
      trackingNumber?: string;
      location?: string;
      note?: string;
    },
  ): Promise<unknown> {
    return request(
      `/orders/${orderId}/shipment/status`,
      {
        method: 'PATCH',
        body: JSON.stringify(payload),
      },
      token,
    );
  },

  async listProducts(
    token: string,
    params: { status?: string; q?: string },
  ): Promise<AdminProduct[]> {
    const qs = new URLSearchParams();
    if (params.status) qs.set('status', params.status);
    if (params.q?.trim()) qs.set('q', params.q.trim());
    const suffix = qs.toString() ? `?${qs.toString()}` : '';
    return request<AdminProduct[]>(`/admin/products${suffix}`, {}, token);
  },

  async listCategories(token: string): Promise<CatalogRefItem[]> {
    const raw = await request<CatalogRefItem[]>('/catalog/categories', {}, token);
    return raw;
  },

  async listBrands(token: string): Promise<CatalogRefItem[]> {
    const raw = await request<CatalogRefItem[]>('/catalog/brands', {}, token);
    return raw;
  },

  async listAdminBrands(token: string): Promise<AdminBrand[]> {
    return request<AdminBrand[]>('/admin/brands', {}, token);
  },

  async createBrand(
    token: string,
    payload: { name: string; description?: string; websiteUrl?: string },
  ): Promise<AdminBrand> {
    return request<AdminBrand>(
      '/admin/brands',
      { method: 'POST', body: JSON.stringify(payload) },
      token,
    );
  },

  async updateBrand(
    token: string,
    brandId: string,
    payload: {
      name?: string;
      description?: string | null;
      websiteUrl?: string | null;
    },
  ): Promise<AdminBrand> {
    return request<AdminBrand>(
      `/admin/brands/${brandId}`,
      { method: 'PATCH', body: JSON.stringify(payload) },
      token,
    );
  },

  async deleteBrand(
    token: string,
    brandId: string,
  ): Promise<{ deleted: boolean; id: string }> {
    return request(
      `/admin/brands/${brandId}`,
      { method: 'DELETE' },
      token,
    );
  },

  async listAdminCategories(token: string): Promise<AdminCategory[]> {
    return request<AdminCategory[]>('/admin/categories', {}, token);
  },

  async createCategory(
    token: string,
    payload: {
      name: string;
      wardrobeCategory?: WardrobeCategory | null;
      description?: string;
      displayOrder?: number;
    },
  ): Promise<AdminCategory> {
    return request<AdminCategory>(
      '/admin/categories',
      { method: 'POST', body: JSON.stringify(payload) },
      token,
    );
  },

  async updateCategory(
    token: string,
    categoryId: string,
    payload: {
      name?: string;
      wardrobeCategory?: WardrobeCategory | null;
      description?: string | null;
      displayOrder?: number;
    },
  ): Promise<AdminCategory> {
    return request<AdminCategory>(
      `/admin/categories/${categoryId}`,
      { method: 'PATCH', body: JSON.stringify(payload) },
      token,
    );
  },

  async deleteCategory(
    token: string,
    categoryId: string,
  ): Promise<{ deleted: boolean; id: string }> {
    return request(
      `/admin/categories/${categoryId}`,
      { method: 'DELETE' },
      token,
    );
  },

  async createProduct(
    token: string,
    payload: {
      name: string;
      description: string;
      brandId: string;
      categoryId: string;
      wardrobeCategory: WardrobeCategory;
      subcategory?: string;
      primaryColor: string;
      secondaryColor?: string;
      pattern?: WardrobePattern;
      material?: string;
      style?: WardrobeStyle | null;
      formality?: number | null;
      seasons?: WardrobeSeason[];
      occasions?: WardrobeOccasion[];
      weightGrams?: number;
      price: number;
      status: ProductStatus;
      imageUrl?: string;
      imageUrls?: string[];
      initialSku?: string;
      initialSize?: string;
      initialStock?: number;
    },
  ): Promise<unknown> {
    return request(
      '/admin/products',
      { method: 'POST', body: JSON.stringify(payload) },
      token,
    );
  },

  async updateProduct(
    token: string,
    productId: string,
    payload: Partial<{
      name: string;
      description: string;
      brandId: string;
      categoryId: string;
      wardrobeCategory: WardrobeCategory;
      subcategory: string | null;
      primaryColor: string;
      secondaryColor: string | null;
      pattern: WardrobePattern;
      material: string | null;
      style: WardrobeStyle | null;
      formality: number | null;
      seasons: WardrobeSeason[];
      occasions: WardrobeOccasion[];
      weightGrams: number;
      price: number;
      status: ProductStatus;
      imageUrls: string[];
    }>,
  ): Promise<unknown> {
    return request(
      `/admin/products/${productId}`,
      { method: 'PATCH', body: JSON.stringify(payload) },
      token,
    );
  },

  async uploadProductImage(
    token: string,
    file: File,
  ): Promise<{ imageUrl: string; objectKey: string }> {
    const formData = new FormData();
    formData.append('file', file);
    const res = await fetch(`${API_BASE}/admin/products/upload-image`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        Accept: 'application/json',
      },
      body: formData,
    });
    if (!res.ok) {
      throw new ApiError(await parseError(res), res.status);
    }
    return (await res.json()) as { imageUrl: string; objectKey: string };
  },

  async createVariant(
    token: string,
    productId: string,
    payload: {
      sku: string;
      size: string;
      color?: string;
      priceOverride?: number | null;
      inventoryQuantity: number;
      isAvailable: boolean;
    },
  ): Promise<unknown> {
    return request(
      `/admin/products/${productId}/variants`,
      { method: 'POST', body: JSON.stringify(payload) },
      token,
    );
  },

  async updateVariant(
    token: string,
    productId: string,
    variantId: string,
    payload: {
      priceOverride?: number | null;
      inventoryQuantity?: number;
      isAvailable?: boolean;
    },
  ): Promise<unknown> {
    return request(
      `/admin/products/${productId}/variants/${variantId}`,
      { method: 'PATCH', body: JSON.stringify(payload) },
      token,
    );
  },

  async deleteVariant(
    token: string,
    productId: string,
    variantId: string,
  ): Promise<{ deleted: boolean; id: string }> {
    return request(
      `/admin/products/${productId}/variants/${variantId}`,
      { method: 'DELETE' },
      token,
    );
  },

  async deleteProduct(
    token: string,
    productId: string,
  ): Promise<{ deleted: boolean; id: string }> {
    return request(
      `/admin/products/${productId}`,
      { method: 'DELETE' },
      token,
    );
  },

  async listAdminVouchers(token: string): Promise<AdminVoucher[]> {
    return request<AdminVoucher[]>('/admin/vouchers', {}, token);
  },

  async createVoucher(
    token: string,
    payload: {
      code: string;
      description?: string;
      type: VoucherType;
      value: number;
      minSpend?: number;
      maxDiscount?: number | null;
      usageLimit?: number | null;
      perUserLimit?: number;
      startsAt?: string | null;
      expiresAt?: string | null;
      isActive?: boolean;
    },
  ): Promise<AdminVoucher> {
    return request<AdminVoucher>(
      '/admin/vouchers',
      { method: 'POST', body: JSON.stringify(payload) },
      token,
    );
  },

  async updateVoucher(
    token: string,
    voucherId: string,
    payload: Partial<{
      description: string | null;
      type: VoucherType;
      value: number;
      minSpend: number;
      maxDiscount: number | null;
      usageLimit: number | null;
      perUserLimit: number;
      startsAt: string | null;
      expiresAt: string | null;
      isActive: boolean;
    }>,
  ): Promise<AdminVoucher> {
    return request<AdminVoucher>(
      `/admin/vouchers/${voucherId}`,
      { method: 'PATCH', body: JSON.stringify(payload) },
      token,
    );
  },

  async deleteVoucher(
    token: string,
    voucherId: string,
  ): Promise<{ deleted: boolean; id: string }> {
    return request(
      `/admin/vouchers/${voucherId}`,
      { method: 'DELETE' },
      token,
    );
  },

  async listUsers(
    token: string,
    params: { role?: string; q?: string },
  ): Promise<AdminUser[]> {
    const qs = new URLSearchParams();
    if (params.role) qs.set('role', params.role);
    if (params.q?.trim()) qs.set('q', params.q.trim());
    const suffix = qs.toString() ? `?${qs.toString()}` : '';
    return request<AdminUser[]>(`/admin/users${suffix}`, {}, token);
  },

  async listReviews(
    token: string,
    params: { rating?: number; q?: string },
  ): Promise<AdminReview[]> {
    const qs = new URLSearchParams();
    if (params.rating) qs.set('rating', String(params.rating));
    if (params.q?.trim()) qs.set('q', params.q.trim());
    const suffix = qs.toString() ? `?${qs.toString()}` : '';
    return request<AdminReview[]>(`/admin/reviews${suffix}`, {}, token);
  },

  async deleteReview(
    token: string,
    reviewId: string,
  ): Promise<{ deleted: boolean; id: string }> {
    return request(`/admin/reviews/${reviewId}`, { method: 'DELETE' }, token);
  },
};
