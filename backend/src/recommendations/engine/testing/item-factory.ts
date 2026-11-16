import type { EngineItem } from '../types.js';

let counter = 0;

/** Builds an EngineItem with sensible defaults. Test-only helper. */
export function makeItem(overrides: Partial<EngineItem> = {}): EngineItem {
  counter += 1;

  return {
    id: overrides.id ?? `item-${counter}`,
    name: overrides.name ?? `Item ${counter}`,
    category: 'TOPS',
    subcategory: null,
    primaryColor: 'black',
    secondaryColor: null,
    pattern: 'SOLID',
    material: null,
    style: null,
    formality: null,
    seasons: [],
    occasions: [],
    isFavorite: false,
    wearCount: 0,
    lastWornAt: null,
    ...overrides,
  };
}

/**
 * The demo wardrobe from the product brief: lots of casual tops, neutral
 * cargo pants, white sneakers and casual jackets, with no smart-casual shoes.
 */
export function demoWardrobe(): EngineItem[] {
  const tee = (id: string, color: string) =>
    makeItem({
      id,
      name: `${color} T-shirt`,
      category: 'TOPS',
      subcategory: 'T-shirt',
      primaryColor: color,
      style: 'CASUAL',
      formality: 1,
      seasons: ['SUMMER', 'SPRING'],
      occasions: ['CASUAL', 'CAMPUS', 'DAILY'],
    });

  const cargo = (id: string, color: string) =>
    makeItem({
      id,
      name: `${color} cargo pants`,
      category: 'BOTTOMS',
      subcategory: 'Cargo pants',
      primaryColor: color,
      style: 'STREETWEAR',
      formality: 2,
      seasons: ['ALL_SEASON'],
      occasions: ['CASUAL', 'CAMPUS', 'DAILY'],
    });

  return [
    tee('tee-black-1', 'black'),
    tee('tee-black-2', 'black'),
    tee('tee-black-3', 'black'),
    tee('tee-black-4', 'black'),
    cargo('cargo-black', 'black'),
    cargo('cargo-beige', 'beige'),
    cargo('cargo-olive', 'olive'),
    makeItem({
      id: 'sneaker-white-1',
      name: 'White sneakers',
      category: 'FOOTWEAR',
      subcategory: 'Sneakers',
      primaryColor: 'white',
      style: 'CASUAL',
      formality: 2,
      seasons: ['ALL_SEASON'],
      occasions: ['CASUAL', 'CAMPUS', 'DAILY'],
    }),
    makeItem({
      id: 'sneaker-white-2',
      name: 'White low sneakers',
      category: 'FOOTWEAR',
      subcategory: 'Sneakers',
      primaryColor: 'white',
      style: 'MINIMAL',
      formality: 2,
      seasons: ['ALL_SEASON'],
      occasions: ['CASUAL', 'CAMPUS', 'DAILY'],
    }),
    makeItem({
      id: 'jacket-bomber',
      name: 'Black bomber jacket',
      category: 'OUTERWEAR',
      subcategory: 'Bomber',
      primaryColor: 'black',
      style: 'STREETWEAR',
      formality: 2,
      seasons: ['AUTUMN', 'WINTER'],
      occasions: ['CASUAL', 'DAILY'],
    }),
    makeItem({
      id: 'jacket-denim',
      name: 'Denim jacket',
      category: 'OUTERWEAR',
      subcategory: 'Denim jacket',
      primaryColor: 'blue',
      style: 'CASUAL',
      formality: 2,
      seasons: ['SPRING', 'AUTUMN'],
      occasions: ['CASUAL', 'DAILY'],
    }),
  ];
}
