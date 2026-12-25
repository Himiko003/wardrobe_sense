import {
  BadRequestException,
  Injectable,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'node:crypto';

import { MockShippingProviderService } from '../providers/mock-shipping-provider.service.js';
import type {
  ShippingDestination,
  ShippingOrigin,
  ShippingRateOption,
} from '../providers/shipping-provider.interface.js';
import { ShippingProviderRegistry } from '../providers/shipping-provider.registry.js';

export type { ShippingRateOption } from '../providers/shipping-provider.interface.js';

export const DEFAULT_SIMULATED_ITEM_WEIGHT_GRAMS = 450;

export interface CartWeightItemInput {
  variantId: string;
  quantity: number;
  unitPrice: number;
  productWeightGrams?: number | null;
  variantWeightGrams?: number | null;
}

export interface CartWeightAndHashResult {
  totalWeightGrams: number;
  billableWeightKg: number;
  cartHash: string;
}

@Injectable()
export class ShippingQuoteService {
  private readonly fallbackMock: MockShippingProviderService;

  constructor(
    @Optional() private readonly registry?: ShippingProviderRegistry,
    @Optional() private readonly configService?: ConfigService,
  ) {
    this.fallbackMock = new MockShippingProviderService(configService);
  }

  getConfiguredOrigin(): ShippingOrigin {
    return this.fallbackMock.getConfiguredOrigin();
  }

  getQuoteTtlMinutes(): number {
    const raw =
      this.configService?.get<string>('SHIPPING_QUOTE_TTL_MINUTES') ??
      process.env.SHIPPING_QUOTE_TTL_MINUTES;
    const parsed = raw ? Number(raw) : 15;
    if (!Number.isFinite(parsed) || parsed <= 0) {
      return 15;
    }
    return Math.min(120, Math.max(1, Math.floor(parsed)));
  }

  computeCartWeightAndHash(
    items: CartWeightItemInput[],
  ): CartWeightAndHashResult {
    if (!items || items.length === 0) {
      throw new BadRequestException(
        'Cart is empty. Cannot calculate shipment weight.',
      );
    }

    let totalWeightGrams = 0;
    const normalizedEntries: Array<{
      variantId: string;
      quantity: number;
      unitPrice: number;
      effectiveWeightGrams: number;
    }> = [];

    for (const item of items) {
      if (!Number.isInteger(item.quantity) || item.quantity <= 0) {
        throw new BadRequestException(
          `Invalid item quantity for variant ${item.variantId}.`,
        );
      }

      const rawWeight =
        item.variantWeightGrams ??
        item.productWeightGrams ??
        DEFAULT_SIMULATED_ITEM_WEIGHT_GRAMS;

      if (!Number.isFinite(rawWeight) || rawWeight <= 0) {
        throw new BadRequestException(
          `Invalid product weight (${rawWeight}) for variant ${item.variantId}.`,
        );
      }

      const effectiveWeightGrams = Math.round(rawWeight);
      totalWeightGrams += effectiveWeightGrams * item.quantity;

      normalizedEntries.push({
        variantId: item.variantId,
        quantity: item.quantity,
        unitPrice: Number(item.unitPrice.toFixed(2)),
        effectiveWeightGrams,
      });
    }

    normalizedEntries.sort((a, b) => a.variantId.localeCompare(b.variantId));
    const cartHash = crypto
      .createHash('sha256')
      .update(JSON.stringify(normalizedEntries))
      .digest('hex');

    const billableWeightKg = Math.max(1, Math.ceil(totalWeightGrams / 1000));

    return {
      totalWeightGrams,
      billableWeightKg,
      cartHash,
    };
  }

  private normalizeDestination(
    destination: string | ShippingDestination,
  ): ShippingDestination {
    if (typeof destination === 'string') {
      return {
        city: destination,
        province: '',
        postalCode: '',
        country: 'ID',
      };
    }
    return destination;
  }

  getAvailableRates(
    destination: string | ShippingDestination,
    totalWeightGrams = 1000,
  ): ShippingRateOption[] {
    const dest = this.normalizeDestination(destination);
    const zone = this.fallbackMock.classifyDestinationZone(dest);
    const billableWeightKg =
      this.fallbackMock.computeBillableWeightKg(totalWeightGrams);
    // Sync helper delegates to deterministic MOCK rules for unit-test compatibility
    const ratesPromise = this.fallbackMock.getAvailableRates({
      origin: this.getConfiguredOrigin(),
      destination: dest,
      totalWeightGrams,
    });
    // FallbackMock.getAvailableRates has no actual async I/O; build synchronously via zone/weight
    void ratesPromise;
    return this.buildRatesSync(dest, totalWeightGrams, zone, billableWeightKg);
  }

  private buildRatesSync(
    destination: ShippingDestination,
    totalWeightGrams: number,
    _zone: string,
    _billableWeightKg: number,
  ): ShippingRateOption[] {
    let resolved: ShippingRateOption[] = [];
    // getAvailableRates on MockShippingProviderService resolves immediately in microtask,
    // but for synchronous callers we compute via the exact same pricing logic.
    const zone = this.fallbackMock.classifyDestinationZone(destination);
    const billableWeightKg =
      this.fallbackMock.computeBillableWeightKg(totalWeightGrams);
    const isJabodetabek = zone === 'JABODETABEK';
    const jneRegMap: Record<string, number> = {
      JABODETABEK: 12000,
      JAVA: 22000,
      SUMATERA_BALI: 30000,
      KALIMANTAN_SULAWESI_NT: 42000,
      EAST_INDONESIA: 58000,
    };
    const jneYesMap: Record<string, number> = {
      JABODETABEK: 24000,
      JAVA: 38000,
      SUMATERA_BALI: 48000,
      KALIMANTAN_SULAWESI_NT: 65000,
      EAST_INDONESIA: 85000,
    };
    const sicepatBestMap: Record<string, number> = {
      JABODETABEK: 20000,
      JAVA: 32000,
      SUMATERA_BALI: 42000,
      KALIMANTAN_SULAWESI_NT: 58000,
      EAST_INDONESIA: 76000,
    };
    const sicepatHaluMap: Record<string, number> = {
      JABODETABEK: 10000,
      JAVA: 18000,
      SUMATERA_BALI: 24000,
      KALIMANTAN_SULAWESI_NT: 35000,
      EAST_INDONESIA: 48000,
    };
    const regEtdMap: Record<string, string> = {
      JABODETABEK: '1-2 Days',
      JAVA: '2-4 Days',
      SUMATERA_BALI: '3-5 Days',
      KALIMANTAN_SULAWESI_NT: '4-7 Days',
      EAST_INDONESIA: '6-10 Days',
    };
    const haluEtdMap: Record<string, string> = {
      JABODETABEK: '2-3 Days',
      JAVA: '3-5 Days',
      SUMATERA_BALI: '4-6 Days',
      KALIMANTAN_SULAWESI_NT: '5-8 Days',
      EAST_INDONESIA: '7-12 Days',
    };
    const fastEtdMap: Record<string, string> = {
      JABODETABEK: 'Next Day',
      JAVA: '1-2 Days',
      SUMATERA_BALI: '2-3 Days',
      KALIMANTAN_SULAWESI_NT: '2-4 Days',
      EAST_INDONESIA: '3-5 Days',
    };

    resolved = [
      {
        courierCode: 'JNE',
        courierName: 'JNE Express',
        serviceCode: 'REG',
        serviceName: 'Reguler Service',
        cost: jneRegMap[zone] * billableWeightKg,
        etd: regEtdMap[zone],
        description: 'Simulated standard nationwide delivery',
        provider: 'MOCK',
        isSimulated: true,
        zone,
        totalWeightGrams,
        billableWeightKg,
      },
      {
        courierCode: 'JNE',
        courierName: 'JNE Express',
        serviceCode: 'YES',
        serviceName: 'Yakin Esok Sampai',
        cost: jneYesMap[zone] * billableWeightKg,
        etd: fastEtdMap[zone],
        description: 'Simulated next-day priority air express',
        provider: 'MOCK',
        isSimulated: true,
        zone,
        totalWeightGrams,
        billableWeightKg,
      },
      {
        courierCode: 'SICEPAT',
        courierName: 'SiCepat Ekspres',
        serviceCode: 'BEST',
        serviceName: 'Besok Sampai Tujuan',
        cost: sicepatBestMap[zone] * billableWeightKg,
        etd: zone === 'JABODETABEK' ? '1 Day' : fastEtdMap[zone],
        description: 'Simulated fast parcel service',
        provider: 'MOCK',
        isSimulated: true,
        zone,
        totalWeightGrams,
        billableWeightKg,
      },
      {
        courierCode: 'SICEPAT',
        courierName: 'SiCepat Ekspres',
        serviceCode: 'HALU',
        serviceName: 'Harga Mulai Lima Ribu',
        cost: sicepatHaluMap[zone] * billableWeightKg,
        etd: haluEtdMap[zone],
        description: 'Simulated economy ground cargo delivery',
        provider: 'MOCK',
        isSimulated: true,
        zone,
        totalWeightGrams,
        billableWeightKg,
      },
    ];

    if (isJabodetabek && billableWeightKg <= 20) {
      resolved.push({
        courierCode: 'GOSEND',
        courierName: 'GoSend Instant',
        serviceCode: 'INSTANT',
        serviceName: 'Instant Courier',
        cost: 35000 + Math.max(0, billableWeightKg - 5) * 3000,
        etd: '2-3 Hours',
        description: 'Simulated local Jabodetabek on-demand courier',
        provider: 'MOCK',
        isSimulated: true,
        zone,
        totalWeightGrams,
        billableWeightKg,
      });
    }

    return resolved;
  }

  async getAvailableRatesAsync(
    destination: string | ShippingDestination,
    totalWeightGrams = 1000,
  ): Promise<ShippingRateOption[]> {
    const dest = this.normalizeDestination(destination);
    const adapter = this.registry
      ? this.registry.getAdapter()
      : this.fallbackMock;
    return adapter.getAvailableRates({
      origin: this.getConfiguredOrigin(),
      destination: dest,
      totalWeightGrams,
    });
  }

  calculateShippingCost(
    destination: string | ShippingDestination,
    courierCode: string,
    serviceCode: string,
    totalWeightGrams = 1000,
  ): ShippingRateOption {
    const dest = this.normalizeDestination(destination);
    const available = this.getAvailableRates(dest, totalWeightGrams);
    const selected = available.find(
      (r) =>
        r.courierCode.toUpperCase() === courierCode.toUpperCase() &&
        r.serviceCode.toUpperCase() === serviceCode.toUpperCase(),
    );

    if (!selected) {
      throw new NotFoundException(
        `Courier service ${courierCode} ${serviceCode} is not available for destination: ${dest.city}.`,
      );
    }

    return selected;
  }

  async calculateShippingCostAsync(
    destination: string | ShippingDestination,
    courierCode: string,
    serviceCode: string,
    totalWeightGrams = 1000,
  ): Promise<ShippingRateOption> {
    const dest = this.normalizeDestination(destination);
    const available = await this.getAvailableRatesAsync(dest, totalWeightGrams);
    const selected = available.find(
      (r) =>
        r.courierCode.toUpperCase() === courierCode.toUpperCase() &&
        r.serviceCode.toUpperCase() === serviceCode.toUpperCase(),
    );

    if (!selected) {
      throw new NotFoundException(
        `Courier service ${courierCode} ${serviceCode} is not available for destination: ${dest.city}.`,
      );
    }

    return selected;
  }
}
