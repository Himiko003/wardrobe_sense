import { Injectable, NotFoundException } from '@nestjs/common';

export interface ShippingRateOption {
  courierCode: string;
  courierName: string;
  serviceCode: string;
  serviceName: string;
  cost: number;
  etd: string;
  description: string;
}

@Injectable()
export class ShippingQuoteService {
  getAvailableRates(city: string, totalWeightGrams = 1000): ShippingRateOption[] {
    const weightKg = Math.max(1, Math.ceil(totalWeightGrams / 1000));
    const isJabodetabek = /(jakarta|bogor|depok|tangerang|bekasi)/i.test(city);

    const rates: ShippingRateOption[] = [
      {
        courierCode: 'JNE',
        courierName: 'JNE Express',
        serviceCode: 'REG',
        serviceName: 'Reguler Service',
        cost: (isJabodetabek ? 12000 : 22000) * weightKg,
        etd: isJabodetabek ? '1-2 Days' : '2-4 Days',
        description: 'Standard reliable nationwide delivery',
      },
      {
        courierCode: 'JNE',
        courierName: 'JNE Express',
        serviceCode: 'YES',
        serviceName: 'Yakin Esok Sampai',
        cost: (isJabodetabek ? 24000 : 38000) * weightKg,
        etd: 'Next Day',
        description: 'Guaranteed next-day priority air express',
      },
      {
        courierCode: 'SICEPAT',
        courierName: 'SiCepat Ekspres',
        serviceCode: 'BEST',
        serviceName: 'Besok Sampai Tujuan',
        cost: (isJabodetabek ? 20000 : 32000) * weightKg,
        etd: '1 Day',
        description: 'Premium fast parcel service',
      },
      {
        courierCode: 'SICEPAT',
        courierName: 'SiCepat Ekspres',
        serviceCode: 'HALU',
        serviceName: 'Harga Mulai Lima Ribu',
        cost: (isJabodetabek ? 10000 : 18000) * weightKg,
        etd: isJabodetabek ? '2-3 Days' : '3-5 Days',
        description: 'Economy ground cargo delivery',
      },
    ];

    if (isJabodetabek) {
      rates.push({
        courierCode: 'GOSEND',
        courierName: 'GoSend Instant',
        serviceCode: 'INSTANT',
        serviceName: 'Instant Courier',
        cost: 35000,
        etd: '2-3 Hours',
        description: 'Direct on-demand courier to your doorstep',
      });
    }

    return rates;
  }

  calculateShippingCost(
    city: string,
    courierCode: string,
    serviceCode: string,
    totalWeightGrams = 1000,
  ): ShippingRateOption {
    const available = this.getAvailableRates(city, totalWeightGrams);
    const selected = available.find(
      (r) =>
        r.courierCode.toUpperCase() === courierCode.toUpperCase() &&
        r.serviceCode.toUpperCase() === serviceCode.toUpperCase(),
    );

    if (!selected) {
      throw new NotFoundException(
        `Courier service ${courierCode} ${serviceCode} is not available for destination: ${city}.`,
      );
    }

    return selected;
  }
}

