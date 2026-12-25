import { BadRequestException, Injectable, Optional } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import {
  type ShippingDestination,
  type ShippingOrigin,
  type ShippingProviderAdapter,
  type ShippingRateOption,
  type ShippingRatesRequest,
} from './shipping-provider.interface.js';

export type SimulatedZone =
  | 'JABODETABEK'
  | 'JAVA'
  | 'SUMATERA_BALI'
  | 'KALIMANTAN_SULAWESI_NT'
  | 'EAST_INDONESIA';

interface ZonePricing {
  zone: SimulatedZone;
  jneRegPerKg: number;
  jneYesPerKg: number;
  sicepatBestPerKg: number;
  sicepatHaluPerKg: number;
  regEtd: string;
  haluEtd: string;
  yesEtd: string;
  bestEtd: string;
  supportsInstant: boolean;
}

const ZONE_PRICING_TABLE: Readonly<Record<SimulatedZone, ZonePricing>> = {
  JABODETABEK: {
    zone: 'JABODETABEK',
    jneRegPerKg: 12000,
    jneYesPerKg: 24000,
    sicepatBestPerKg: 20000,
    sicepatHaluPerKg: 10000,
    regEtd: '1-2 Days',
    haluEtd: '2-3 Days',
    yesEtd: 'Next Day',
    bestEtd: '1 Day',
    supportsInstant: true,
  },
  JAVA: {
    zone: 'JAVA',
    jneRegPerKg: 22000,
    jneYesPerKg: 38000,
    sicepatBestPerKg: 32000,
    sicepatHaluPerKg: 18000,
    regEtd: '2-4 Days',
    haluEtd: '3-5 Days',
    yesEtd: '1-2 Days',
    bestEtd: '1-2 Days',
    supportsInstant: false,
  },
  SUMATERA_BALI: {
    zone: 'SUMATERA_BALI',
    jneRegPerKg: 30000,
    jneYesPerKg: 48000,
    sicepatBestPerKg: 42000,
    sicepatHaluPerKg: 24000,
    regEtd: '3-5 Days',
    haluEtd: '4-6 Days',
    yesEtd: '2-3 Days',
    bestEtd: '2-3 Days',
    supportsInstant: false,
  },
  KALIMANTAN_SULAWESI_NT: {
    zone: 'KALIMANTAN_SULAWESI_NT',
    jneRegPerKg: 42000,
    jneYesPerKg: 65000,
    sicepatBestPerKg: 58000,
    sicepatHaluPerKg: 35000,
    regEtd: '4-7 Days',
    haluEtd: '5-8 Days',
    yesEtd: '2-4 Days',
    bestEtd: '2-4 Days',
    supportsInstant: false,
  },
  EAST_INDONESIA: {
    zone: 'EAST_INDONESIA',
    jneRegPerKg: 58000,
    jneYesPerKg: 85000,
    sicepatBestPerKg: 76000,
    sicepatHaluPerKg: 48000,
    regEtd: '6-10 Days',
    haluEtd: '7-12 Days',
    yesEtd: '3-5 Days',
    bestEtd: '3-5 Days',
    supportsInstant: false,
  },
};

@Injectable()
export class MockShippingProviderService implements ShippingProviderAdapter {
  readonly providerCode = 'MOCK';
  readonly isSimulated = true;

  constructor(@Optional() private readonly configService?: ConfigService) {}

  getConfiguredOrigin(): ShippingOrigin {
    return {
      city:
        this.configService?.get<string>('SHIPPING_ORIGIN_CITY')?.trim() ||
        'Jakarta Selatan',
      province:
        this.configService?.get<string>('SHIPPING_ORIGIN_PROVINCE')?.trim() ||
        'DKI Jakarta',
      postalCode:
        this.configService?.get<string>('SHIPPING_ORIGIN_POSTAL_CODE')?.trim() ||
        '12190',
    };
  }

  classifyDestinationZone(destination: ShippingDestination): SimulatedZone {
    const city = (destination.city || '').trim();
    const province = (destination.province || '').trim();
    const combined = `${city} ${province}`;

    if (!city) {
      throw new BadRequestException('Destination city is required for shipping calculation.');
    }

    if (/(jakarta|bogor|depok|tangerang|bekasi)/i.test(combined)) {
      return 'JABODETABEK';
    }
    if (/(jawa|bandung|surabaya|semarang|yogyakarta|jogja|banten|malang|solo|cirebon)/i.test(combined)) {
      return 'JAVA';
    }
    if (/(bali|denpasar|sumatera|medan|palembang|lampung|padang|pekanbaru|aceh|jambi|bengkulu|riau|batam|bangka)/i.test(combined)) {
      return 'SUMATERA_BALI';
    }
    if (/(kalimantan|sulawesi|banjarmasin|balikpapan|samarinda|pontianak|makassar|manado|palu|kendari|lombok|mataram|ntb|ntt|kupang)/i.test(combined)) {
      return 'KALIMANTAN_SULAWESI_NT';
    }
    if (/(papua|maluku|ambon|jayapura|sorong|ternate|merauke|manokwari)/i.test(combined)) {
      return 'EAST_INDONESIA';
    }
    return 'JAVA';
  }

  computeBillableWeightKg(totalWeightGrams: number): number {
    if (!Number.isFinite(totalWeightGrams) || totalWeightGrams <= 0) {
      throw new BadRequestException('Total shipment weight must be a positive number.');
    }
    return Math.max(1, Math.ceil(totalWeightGrams / 1000));
  }

  async getAvailableRates(
    input: ShippingRatesRequest,
  ): Promise<ShippingRateOption[]> {
    const zone = this.classifyDestinationZone(input.destination);
    const pricing = ZONE_PRICING_TABLE[zone];
    const billableWeightKg = this.computeBillableWeightKg(input.totalWeightGrams);

    const rates: ShippingRateOption[] = [
      {
        courierCode: 'JNE',
        courierName: 'JNE Express',
        serviceCode: 'REG',
        serviceName: 'Reguler Service',
        cost: pricing.jneRegPerKg * billableWeightKg,
        etd: pricing.regEtd,
        description: 'Simulated standard nationwide delivery',
        provider: this.providerCode,
        isSimulated: true,
        zone: pricing.zone,
        totalWeightGrams: input.totalWeightGrams,
        billableWeightKg,
      },
      {
        courierCode: 'JNE',
        courierName: 'JNE Express',
        serviceCode: 'YES',
        serviceName: 'Yakin Esok Sampai',
        cost: pricing.jneYesPerKg * billableWeightKg,
        etd: pricing.yesEtd,
        description: 'Simulated next-day priority air express',
        provider: this.providerCode,
        isSimulated: true,
        zone: pricing.zone,
        totalWeightGrams: input.totalWeightGrams,
        billableWeightKg,
      },
      {
        courierCode: 'SICEPAT',
        courierName: 'SiCepat Ekspres',
        serviceCode: 'BEST',
        serviceName: 'Besok Sampai Tujuan',
        cost: pricing.sicepatBestPerKg * billableWeightKg,
        etd: pricing.bestEtd,
        description: 'Simulated fast parcel service',
        provider: this.providerCode,
        isSimulated: true,
        zone: pricing.zone,
        totalWeightGrams: input.totalWeightGrams,
        billableWeightKg,
      },
      {
        courierCode: 'SICEPAT',
        courierName: 'SiCepat Ekspres',
        serviceCode: 'HALU',
        serviceName: 'Harga Mulai Lima Ribu',
        cost: pricing.sicepatHaluPerKg * billableWeightKg,
        etd: pricing.haluEtd,
        description: 'Simulated economy ground cargo delivery',
        provider: this.providerCode,
        isSimulated: true,
        zone: pricing.zone,
        totalWeightGrams: input.totalWeightGrams,
        billableWeightKg,
      },
    ];

    if (pricing.supportsInstant && billableWeightKg <= 20) {
      rates.push({
        courierCode: 'GOSEND',
        courierName: 'GoSend Instant',
        serviceCode: 'INSTANT',
        serviceName: 'Instant Courier',
        cost: 35000 + Math.max(0, billableWeightKg - 5) * 3000,
        etd: '2-3 Hours',
        description: 'Simulated local Jabodetabek on-demand courier',
        provider: this.providerCode,
        isSimulated: true,
        zone: pricing.zone,
        totalWeightGrams: input.totalWeightGrams,
        billableWeightKg,
      });
    }

    return rates;
  }
}
