export type ShippingProviderCode = 'MOCK';

export interface ShippingOrigin {
  city: string;
  province: string;
  postalCode: string;
}

export interface ShippingDestination {
  city: string;
  province: string;
  postalCode: string;
  country?: string;
}

export interface ShippingRateOption {
  courierCode: string;
  courierName: string;
  serviceCode: string;
  serviceName: string;
  cost: number;
  etd: string;
  description: string;
  provider: string;
  isSimulated: boolean;
  zone: string;
  totalWeightGrams: number;
  billableWeightKg: number;
}

export interface ShippingRatesRequest {
  origin: ShippingOrigin;
  destination: ShippingDestination;
  totalWeightGrams: number;
}

export class ShippingProviderError extends Error {
  constructor(
    public readonly provider: string,
    public readonly code: string,
    message: string,
    public readonly statusCode = 502,
    public readonly retryable = false,
  ) {
    super(message);
    this.name = 'ShippingProviderError';
  }
}

export interface ShippingProviderAdapter {
  readonly providerCode: string;
  readonly isSimulated: boolean;
  getAvailableRates(input: ShippingRatesRequest): Promise<ShippingRateOption[]>;
}
