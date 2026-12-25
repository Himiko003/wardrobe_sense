import 'dotenv/config';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/client.js';

const connectionString =
  process.env.DATABASE_URL ||
  'postgresql://wardrobe:wardrobe_dev_password@localhost:5433/wardrobe_sense';
const adapter = new PrismaPg({ connectionString });
const prisma = new PrismaClient({ adapter });

export async function seedCatalog() {
  console.log('Seeding editorial commerce catalog (Brands, Categories, Products, Variants)...');

  // 1. Brands
  const brandsData = [
    {
      name: 'Studio Minimal',
      slug: 'studio-minimal',
      description: 'Elevated contemporary basics with relaxed silhouettes and organic cotton fabrications.',
      logoUrl: 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?auto=format&fit=crop&w=200&q=80',
      websiteUrl: 'https://studiominimal.example.com',
    },
    {
      name: 'Aesthetic Works',
      slug: 'aesthetic-works',
      description: 'Modern menswear balancing structured tailoring with relaxed streetwear proportions.',
      logoUrl: 'https://images.unsplash.com/photo-1507679799987-c73779587ccf?auto=format&fit=crop&w=200&q=80',
      websiteUrl: 'https://aestheticworks.example.com',
    },
    {
      name: 'Atelier Footwear',
      slug: 'atelier-footwear',
      description: 'Architectural footwear crafted with full-grain leathers and ergonomic Italian lasts.',
      logoUrl: 'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=200&q=80',
      websiteUrl: 'https://atelierfootwear.example.com',
    },
    {
      name: 'Tactical Division',
      slug: 'tactical-division',
      description: 'Utilitarian outerwear, ripstop cargo garments, and technical weather-ready modular apparel.',
      logoUrl: 'https://images.unsplash.com/photo-1551028719-00167b16eac5?auto=format&fit=crop&w=200&q=80',
      websiteUrl: 'https://tacticaldivision.example.com',
    },
    {
      name: 'Heritage Goods',
      slug: 'heritage-goods',
      description: 'Timeless artisanal accessories created from vegetable-tanned leathers and solid brass hardware.',
      logoUrl: 'https://images.unsplash.com/photo-1524805444758-089113d48a6d?auto=format&fit=crop&w=200&q=80',
      websiteUrl: 'https://heritagegoods.example.com',
    },
  ];

  const brandMap = new Map<string, string>();
  for (const b of brandsData) {
    const brand = await prisma.brand.upsert({
      where: { slug: b.slug },
      update: b,
      create: b,
    });
    brandMap.set(b.slug, brand.id);
  }

  // 2. Categories
  const categoriesData = [
    {
      name: 'Tops & Shirts',
      slug: 'tops',
      description: 'Relaxed overshirts, structured heavyweight tees, and refined knitwear.',
      imageUrl: 'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?auto=format&fit=crop&w=800&q=80',
      wardrobeCategory: 'TOPS' as const,
      displayOrder: 1,
    },
    {
      name: 'Pants & Trousers',
      slug: 'bottoms',
      description: 'Pleated trousers, casual chinos, and wide-leg utility trousers.',
      imageUrl: 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?auto=format&fit=crop&w=800&q=80',
      wardrobeCategory: 'BOTTOMS' as const,
      displayOrder: 2,
    },
    {
      name: 'Outerwear & Jackets',
      slug: 'outerwear',
      description: 'Minimalist blousons, utility jackets, and tailored overcoats.',
      imageUrl: 'https://images.unsplash.com/photo-1544441893-675973e31985?auto=format&fit=crop&w=800&q=80',
      wardrobeCategory: 'OUTERWEAR' as const,
      displayOrder: 3,
    },
    {
      name: 'Footwear',
      slug: 'footwear',
      description: 'Minimal court sneakers, Chelsea boots, and leather penny loafers.',
      imageUrl: 'https://images.unsplash.com/photo-1560769629-975ec94e6a86?auto=format&fit=crop&w=800&q=80',
      wardrobeCategory: 'FOOTWEAR' as const,
      displayOrder: 4,
    },
    {
      name: 'Accessories',
      slug: 'accessories',
      description: 'Full-grain belts, minimal everyday watches, caps, and leather goods.',
      imageUrl: 'https://images.unsplash.com/photo-1627123424574-724758594e93?auto=format&fit=crop&w=800&q=80',
      wardrobeCategory: 'ACCESSORIES' as const,
      displayOrder: 5,
    },
  ];

  const categoryMap = new Map<string, string>();
  for (const c of categoriesData) {
    const cat = await prisma.category.upsert({
      where: { slug: c.slug },
      update: c,
      create: c,
    });
    categoryMap.set(c.slug, cat.id);
  }

  // 3. Products
  const products = [
    {
      name: 'Cream Heavyweight Overshirt',
      slug: 'cream-heavyweight-overshirt',
      description: 'A versatile layer constructed from 10oz brushed organic cotton twill. Features dropped shoulders, dual chest patch pockets, and matte horn buttons. Functions seamlessly as a light jacket over t-shirts or buttoned as a structured shirt.',
      brandSlug: 'studio-minimal',
      categorySlug: 'tops',
      wardrobeCategory: 'TOPS' as const,
      subcategory: 'Overshirt',
      primaryColor: 'cream',
      secondaryColor: 'white',
      pattern: 'SOLID' as const,
      material: '100% Brushed Cotton Twill',
      style: 'SMART_CASUAL' as const,
      formality: 2,
      seasons: ['SPRING', 'AUTUMN', 'ALL_SEASON'] as const,
      occasions: ['CASUAL', 'CAMPUS', 'DAILY', 'DINNER'] as const,
      price: 499000,
      compareAtPrice: 649000,
      rating: 4.9,
      reviewCount: 38,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?auto=format&fit=crop&w=1000&q=85',
          altText: 'Cream Heavyweight Overshirt Front View',
          isPrimary: true,
          sortOrder: 0,
        },
        {
          imageUrl: 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?auto=format&fit=crop&w=1000&q=85',
          altText: 'Cream Overshirt Fabric Detail',
          isPrimary: false,
          sortOrder: 1,
        },
      ],
      sizes: ['S', 'M', 'L', 'XL'],
      variantColors: ['Cream'],
    },
    {
      name: 'Navy Relaxed Pleated Trousers',
      slug: 'navy-relaxed-pleated-trousers',
      description: 'Tailored trousers cut with a relaxed drape and single front pleat. Crafted from a breathable tropical wool blend with a hint of stretch for day-to-evening versatility. Features side slant pockets and concealed zip fly.',
      brandSlug: 'aesthetic-works',
      categorySlug: 'bottoms',
      wardrobeCategory: 'BOTTOMS' as const,
      subcategory: 'Relaxed Trousers',
      primaryColor: 'navy',
      secondaryColor: null,
      pattern: 'SOLID' as const,
      material: 'Wool & Lycra Blend',
      style: 'SMART_CASUAL' as const,
      formality: 3,
      seasons: ['ALL_SEASON', 'SPRING', 'AUTUMN'] as const,
      occasions: ['WORK', 'DINNER', 'CASUAL', 'DAILY'] as const,
      price: 589000,
      compareAtPrice: 699000,
      rating: 4.8,
      reviewCount: 52,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?auto=format&fit=crop&w=1000&q=85',
          altText: 'Navy Relaxed Pleated Trousers Front',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['28', '30', '32', '34'],
      variantColors: ['Navy'],
    },
    {
      name: 'Minimal White Leather Court Sneakers',
      slug: 'minimal-white-leather-court-sneakers',
      description: 'Iconic low-top sneakers constructed in soft nappa calfskin with a stitched margom rubber cupsole. Fully lined in calf leather with a cushioned memory-foam footbed for all-day comfort. Clean silhouette devoid of exterior logos.',
      brandSlug: 'atelier-footwear',
      categorySlug: 'footwear',
      wardrobeCategory: 'FOOTWEAR' as const,
      subcategory: 'Court Sneakers',
      primaryColor: 'white',
      secondaryColor: null,
      pattern: 'SOLID' as const,
      material: 'Nappa Calfskin Leather',
      style: 'MINIMAL' as const,
      formality: 2,
      seasons: ['ALL_SEASON', 'SUMMER', 'SPRING'] as const,
      occasions: ['CASUAL', 'CAMPUS', 'DAILY', 'TRAVEL'] as const,
      price: 899000,
      compareAtPrice: 1099000,
      rating: 4.95,
      reviewCount: 84,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1560769629-975ec94e6a86?auto=format&fit=crop&w=1000&q=85',
          altText: 'Minimal White Leather Court Sneakers Profile',
          isPrimary: true,
          sortOrder: 0,
        },
        {
          imageUrl: 'https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?auto=format&fit=crop&w=1000&q=85',
          altText: 'Minimal White Sneakers Top Angle',
          isPrimary: false,
          sortOrder: 1,
        },
      ],
      sizes: ['40', '41', '42', '43', '44'],
      variantColors: ['White'],
    },
    {
      name: 'Olive Multi-Pocket Utility Jacket',
      slug: 'olive-multi-pocket-utility-jacket',
      description: 'Military-inspired tactical field jacket crafted from durable ripstop cotton with water-repellent coating. Features 4 bellows cargo pockets, reinforced elbow patches, and adjustable drawstrings at waist and hem.',
      brandSlug: 'tactical-division',
      categorySlug: 'outerwear',
      wardrobeCategory: 'OUTERWEAR' as const,
      subcategory: 'Utility Jacket',
      primaryColor: 'olive',
      secondaryColor: 'black',
      pattern: 'SOLID' as const,
      material: '100% Ripstop Cotton',
      style: 'STREETWEAR' as const,
      formality: 1,
      seasons: ['AUTUMN', 'WINTER', 'SPRING'] as const,
      occasions: ['CASUAL', 'OUTDOOR', 'TRAVEL', 'CAMPUS'] as const,
      price: 749000,
      compareAtPrice: 899000,
      rating: 4.75,
      reviewCount: 29,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1544441893-675973e31985?auto=format&fit=crop&w=1000&q=85',
          altText: 'Olive Utility Jacket Full Fit',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['S', 'M', 'L', 'XL'],
      variantColors: ['Olive'],
    },
    {
      name: 'Brown Vegetable-Tanned Leather Belt',
      slug: 'brown-vegetable-tanned-leather-belt',
      description: 'Classic 32mm dress belt handmade from 3.5mm thick English bridle leather. Finished with hand-beveled burnished edges and an antique solid brass buckle. Designed to develop an incredible rich patina over decades of wear.',
      brandSlug: 'heritage-goods',
      categorySlug: 'accessories',
      wardrobeCategory: 'ACCESSORIES' as const,
      subcategory: 'Leather Belt',
      primaryColor: 'brown',
      secondaryColor: null,
      pattern: 'SOLID' as const,
      material: 'Vegetable-Tanned Bridle Leather',
      style: 'SMART_CASUAL' as const,
      formality: 3,
      seasons: ['ALL_SEASON'] as const,
      occasions: ['DAILY', 'WORK', 'DINNER', 'CASUAL'] as const,
      price: 299000,
      compareAtPrice: 359000,
      rating: 4.85,
      reviewCount: 46,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1627123424574-724758594e93?auto=format&fit=crop&w=1000&q=85',
          altText: 'Brown Leather Belt Hardware Detail',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['85cm', '90cm', '95cm', '100cm'],
      variantColors: ['Rich Brown'],
    },
    {
      name: 'Charcoal Fine-Knit Merino Polo',
      slug: 'charcoal-fine-knit-merino-polo',
      description: 'Luxurious long-sleeve polo knit in extra-fine 16-gauge Australian merino wool. Ribbed cuffs and hem with a seamless open collar that pairs effortlessly under casual jackets or tailored blazers.',
      brandSlug: 'studio-minimal',
      categorySlug: 'tops',
      wardrobeCategory: 'TOPS' as const,
      subcategory: 'Knit Polo',
      primaryColor: 'charcoal',
      secondaryColor: 'black',
      pattern: 'SOLID' as const,
      material: '100% Extra-Fine Merino Wool',
      style: 'SMART_CASUAL' as const,
      formality: 2,
      seasons: ['SPRING', 'AUTUMN', 'WINTER'] as const,
      occasions: ['WORK', 'DINNER', 'CASUAL', 'CAMPUS'] as const,
      price: 449000,
      compareAtPrice: 549000,
      rating: 4.9,
      reviewCount: 22,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1598033129183-c4f50c736f10?auto=format&fit=crop&w=1000&q=85',
          altText: 'Charcoal Knit Polo Front',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['S', 'M', 'L', 'XL'],
      variantColors: ['Charcoal'],
    },
    {
      name: 'Beige Relaxed Wide Chinos',
      slug: 'beige-relaxed-wide-chinos',
      description: 'Modern relaxed-leg chinos engineered with high-density Japanese cotton twill. Double front coin pocket, bar-tacked stress points, and a subtle taper at the ankle to rest cleanly atop sneakers or boots.',
      brandSlug: 'aesthetic-works',
      categorySlug: 'bottoms',
      wardrobeCategory: 'BOTTOMS' as const,
      subcategory: 'Pleated Chinos',
      primaryColor: 'beige',
      secondaryColor: null,
      pattern: 'SOLID' as const,
      material: '100% Japanese Twill Cotton',
      style: 'CASUAL' as const,
      formality: 2,
      seasons: ['ALL_SEASON', 'SPRING', 'SUMMER'] as const,
      occasions: ['CASUAL', 'CAMPUS', 'DAILY', 'TRAVEL'] as const,
      price: 529000,
      compareAtPrice: 629000,
      rating: 4.7,
      reviewCount: 39,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?auto=format&fit=crop&w=1000&q=85',
          altText: 'Beige Relaxed Wide Chinos Side View',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['28', '30', '32', '34'],
      variantColors: ['Warm Beige'],
    },
    {
      name: 'Black Leather Chelsea Boots',
      slug: 'black-leather-chelsea-boots',
      description: 'Sleek architectural Chelsea boots crafted from smooth boxcalf leather with elasticated side gussets and reinforced grosgrain pull tabs. Features Goodyear-welted construction and a lightweight lugged Vibram sole.',
      brandSlug: 'atelier-footwear',
      categorySlug: 'footwear',
      wardrobeCategory: 'FOOTWEAR' as const,
      subcategory: 'Chelsea Boots',
      primaryColor: 'black',
      secondaryColor: null,
      pattern: 'SOLID' as const,
      material: 'Full-Grain Boxcalf Leather',
      style: 'SMART_CASUAL' as const,
      formality: 3,
      seasons: ['AUTUMN', 'WINTER', 'SPRING'] as const,
      occasions: ['DINNER', 'WORK', 'DAILY', 'CASUAL'] as const,
      price: 1099000,
      compareAtPrice: 1299000,
      rating: 4.92,
      reviewCount: 61,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1638247025967-b4e38f787b76?auto=format&fit=crop&w=1000&q=85',
          altText: 'Black Leather Chelsea Boots Side Profile',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['40', '41', '42', '43', '44'],
      variantColors: ['Black'],
    },
    {
      name: 'Raw Indigo Selvedge Denim Jacket',
      slug: 'raw-indigo-selvedge-denim-jacket',
      description: 'Classic Type III trucker jacket woven on vintage shuttle looms using 13.5oz unsanforized Zimbabwean cotton. Features pink selvedge ID line along the front placket, custom zinc buttons, and clean internal pocketing.',
      brandSlug: 'aesthetic-works',
      categorySlug: 'outerwear',
      wardrobeCategory: 'OUTERWEAR' as const,
      subcategory: 'Denim Jacket',
      primaryColor: 'blue',
      secondaryColor: null,
      pattern: 'SOLID' as const,
      material: '13.5oz Raw Selvedge Denim',
      style: 'WORKWEAR' as const,
      formality: 1,
      seasons: ['ALL_SEASON', 'SPRING', 'AUTUMN'] as const,
      occasions: ['CASUAL', 'CAMPUS', 'DAILY', 'OUTDOOR'] as const,
      price: 849000,
      compareAtPrice: 999000,
      rating: 4.88,
      reviewCount: 35,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?auto=format&fit=crop&w=1000&q=85',
          altText: 'Raw Indigo Selvedge Denim Jacket Front',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['S', 'M', 'L', 'XL'],
      variantColors: ['Raw Indigo'],
    },
    {
      name: 'Heavyweight Stone Oversized Tee',
      slug: 'heavyweight-stone-oversized-tee',
      description: 'Ultra-heavyweight 280gsm drop-needle combed cotton t-shirt with a boxy oversized cut, thick 1.25-inch ribbed collar, and blind-stitched cuffs and hem. Pre-shrunk and garment-dyed in muted mineral stone.',
      brandSlug: 'studio-minimal',
      categorySlug: 'tops',
      wardrobeCategory: 'TOPS' as const,
      subcategory: 'T-Shirt',
      primaryColor: 'gray',
      secondaryColor: 'beige',
      pattern: 'SOLID' as const,
      material: '280gsm Combed Cotton',
      style: 'STREETWEAR' as const,
      formality: 1,
      seasons: ['SUMMER', 'SPRING', 'ALL_SEASON'] as const,
      occasions: ['CASUAL', 'CAMPUS', 'DAILY', 'SPORT'] as const,
      price: 289000,
      compareAtPrice: 349000,
      rating: 4.95,
      reviewCount: 110,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1581655353564-df123a1eb820?auto=format&fit=crop&w=1000&q=85',
          altText: 'Heavyweight Stone Oversized Tee Front',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['S', 'M', 'L', 'XL'],
      variantColors: ['Mineral Stone'],
    },
    {
      name: 'Espresso Suede Penny Loafers',
      slug: 'espresso-suede-penny-loafers',
      description: 'Unlined Italian reverse suede penny loafers built with Blake-stitched leather soles and a stacked leather heel. Exceptionally soft and glove-like from day one, effortlessly bridging casual denim and tailored trousers.',
      brandSlug: 'atelier-footwear',
      categorySlug: 'footwear',
      wardrobeCategory: 'FOOTWEAR' as const,
      subcategory: 'Loafers',
      primaryColor: 'brown',
      secondaryColor: null,
      pattern: 'SOLID' as const,
      material: 'Italian Calf Suede',
      style: 'SMART_CASUAL' as const,
      formality: 3,
      seasons: ['SPRING', 'SUMMER', 'AUTUMN'] as const,
      occasions: ['DINNER', 'WORK', 'CASUAL'] as const,
      price: 979000,
      compareAtPrice: 1199000,
      rating: 4.87,
      reviewCount: 19,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1614252235316-8c857d38b5f4?auto=format&fit=crop&w=1000&q=85',
          altText: 'Espresso Suede Penny Loafers Pair',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['40', '41', '42', '43', '44'],
      variantColors: ['Espresso Brown'],
    },
    {
      name: 'Black Minimalist Chrono Watch',
      slug: 'black-minimalist-chrono-watch',
      description: '40mm matte black 316L stainless steel case housing a high-precision Japanese quartz movement. Features an anti-reflective sapphire-coated crystal, subtle sub-dials, and an interchangeable quick-release black Italian leather strap.',
      brandSlug: 'heritage-goods',
      categorySlug: 'accessories',
      wardrobeCategory: 'ACCESSORIES' as const,
      subcategory: 'Watch',
      primaryColor: 'black',
      secondaryColor: 'silver',
      pattern: 'SOLID' as const,
      material: '316L Stainless Steel & Leather',
      style: 'MINIMAL' as const,
      formality: 3,
      seasons: ['ALL_SEASON'] as const,
      occasions: ['WORK', 'DINNER', 'DAILY', 'CASUAL'] as const,
      price: 1249000,
      compareAtPrice: 1499000,
      rating: 4.96,
      reviewCount: 44,
      images: [
        {
          imageUrl: 'https://images.unsplash.com/photo-1524805444758-089113d48a6d?auto=format&fit=crop&w=1000&q=85',
          altText: 'Black Minimalist Chrono Watch Dial Detail',
          isPrimary: true,
          sortOrder: 0,
        },
      ],
      sizes: ['40mm'],
      variantColors: ['Matte Black'],
    },
  ];

  for (const p of products) {
    const brandId = brandMap.get(p.brandSlug)!;
    const categoryId = categoryMap.get(p.categorySlug)!;

    const product = await prisma.product.upsert({
      where: { slug: p.slug },
      update: {
        name: p.name,
        description: p.description,
        brandId,
        categoryId,
        wardrobeCategory: p.wardrobeCategory,
        subcategory: p.subcategory,
        primaryColor: p.primaryColor,
        secondaryColor: p.secondaryColor,
        pattern: p.pattern,
        material: p.material,
        style: p.style,
        formality: p.formality,
        seasons: [...p.seasons],
        occasions: [...p.occasions],
        price: p.price,
        compareAtPrice: p.compareAtPrice,
        rating: p.rating,
        reviewCount: p.reviewCount,
        status: 'PUBLISHED',
        publishedAt: new Date(),
      },
      create: {
        name: p.name,
        slug: p.slug,
        description: p.description,
        brandId,
        categoryId,
        wardrobeCategory: p.wardrobeCategory,
        subcategory: p.subcategory,
        primaryColor: p.primaryColor,
        secondaryColor: p.secondaryColor,
        pattern: p.pattern,
        material: p.material,
        style: p.style,
        formality: p.formality,
        seasons: [...p.seasons],
        occasions: [...p.occasions],
        price: p.price,
        compareAtPrice: p.compareAtPrice,
        currency: 'IDR',
        rating: p.rating,
        reviewCount: p.reviewCount,
        status: 'PUBLISHED',
        publishedAt: new Date(),
      },
    });

    // Seed images idempotently without duplicating existing rows
    const existingImages = await prisma.productImage.findMany({
      where: { productId: product.id },
      select: { imageUrl: true },
    });
    const existingImageUrls = new Set(existingImages.map((img) => img.imageUrl));

    for (const img of p.images) {
      if (!existingImageUrls.has(img.imageUrl)) {
        await prisma.productImage.create({
          data: {
            productId: product.id,
            imageUrl: img.imageUrl,
            altText: img.altText,
            isPrimary: img.isPrimary,
            sortOrder: img.sortOrder,
          },
        });
      }
    }

    // Seed variants idempotently without deleting existing variants or overwriting inventory
    for (const size of p.sizes) {
      for (const color of p.variantColors) {
        const sku = `${p.slug.toUpperCase().slice(0, 8)}-${color.toUpperCase().slice(0, 3)}-${size}`.replace(/[^A-Z0-9-]/g, '');
        await prisma.productVariant.upsert({
          where: { sku },
          update: {
            size,
            color,
          },
          create: {
            productId: product.id,
            sku,
            size,
            color,
            inventoryQuantity: 30,
            reservedQuantity: 0,
            isAvailable: true,
          },
        });
      }
    }
  }

  console.log(`Successfully seeded ${products.length} editorial products with brands, categories, images, and variants.`);
}

if (process.argv[1]?.endsWith('seed-catalog.ts') || process.argv[1]?.endsWith('seed-catalog.js')) {
  seedCatalog()
    .then(async () => {
      await prisma.$disconnect();
    })
    .catch(async (e) => {
      console.error(e);
      await prisma.$disconnect();
      process.exit(1);
    });
}

