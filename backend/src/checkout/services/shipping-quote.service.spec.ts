import { ShippingQuoteService } from './shipping-quote.service.js';

describe('ShippingQuoteService', () => {
  let service: ShippingQuoteService;

  beforeEach(() => {
    service = new ShippingQuoteService();
  });

  it('provides instant courier option for Jabodetabek cities', () => {
    const rates = service.getAvailableRates('Jakarta Selatan', 1000);
    const hasInstant = rates.some((r) => r.serviceCode === 'INSTANT');

    expect(hasInstant).toBe(true);
  });

  it('does not offer instant courier for non-Jabodetabek cities', () => {
    const rates = service.getAvailableRates('Surabaya', 1000);
    const hasInstant = rates.some((r) => r.serviceCode === 'INSTANT');

    expect(hasInstant).toBe(false);
  });

  it('calculates shipping cost correctly for selected courier', () => {
    const rate = service.calculateShippingCost('Jakarta', 'JNE', 'REG', 1500);

    // weightKg ceil(1500/1000) = 2. Cost: 12000 * 2 = 24000
    expect(rate.cost).toBe(24000);
    expect(rate.courierCode).toBe('JNE');
  });
});

