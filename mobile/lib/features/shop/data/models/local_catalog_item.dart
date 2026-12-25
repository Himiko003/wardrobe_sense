import 'dart:convert';

import 'package:intl/intl.dart';

/// Data model representing a single fashion catalog item loaded from
/// `assets/data/catalog.json`.
class LocalCatalogItem {
  const LocalCatalogItem({
    required this.id,
    required this.name,
    required this.slug,
    required this.brand,
    required this.category,
    required this.price,
    this.compareAtPrice,
    this.currency = 'IDR',
    required this.primaryColor,
    required this.material,
    required this.style,
    required this.compatibilityScore,
    required this.imageUrl,
    required this.description,
    this.sizes = const [],
    this.inStock = true,
  });

  final String id;
  final String name;
  final String slug;
  final String brand;
  final String category;
  final double price;
  final double? compareAtPrice;
  final String currency;
  final String primaryColor;
  final String material;
  final String style;
  final int compatibilityScore;
  final String imageUrl;
  final String description;
  final List<String> sizes;
  final bool inStock;

  factory LocalCatalogItem.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final rawCompareAt = json['compareAtPrice'];
    final rawSizes = json['sizes'];

    return LocalCatalogItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Untitled Piece',
      slug: json['slug']?.toString() ?? '',
      brand: json['brand']?.toString() ?? 'WARDROBE SENSE',
      category: json['category']?.toString() ?? 'All',
      price: rawPrice is num
          ? rawPrice.toDouble()
          : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0,
      compareAtPrice: rawCompareAt is num
          ? rawCompareAt.toDouble()
          : double.tryParse(rawCompareAt?.toString() ?? ''),
      currency: json['currency']?.toString() ?? 'IDR',
      primaryColor: json['primaryColor']?.toString() ?? '-',
      material: json['material']?.toString() ?? '-',
      style: json['style']?.toString() ?? 'CASUAL',
      compatibilityScore: (json['compatibilityScore'] as num?)?.toInt() ?? 85,
      imageUrl: json['imageUrl']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      sizes: rawSizes is List
          ? rawSizes.map((e) => e.toString()).toList()
          : const [],
      inStock: json['inStock'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'brand': brand,
      'category': category,
      'price': price,
      'compareAtPrice': compareAtPrice,
      'currency': currency,
      'primaryColor': primaryColor,
      'material': material,
      'style': style,
      'compatibilityScore': compatibilityScore,
      'imageUrl': imageUrl,
      'description': description,
      'sizes': sizes,
      'inStock': inStock,
    };
  }

  /// Parses a raw JSON array string into a typed list of [LocalCatalogItem].
  /// Throws a [FormatException] if the JSON is malformed or not a JSON array.
  static List<LocalCatalogItem> listFromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      throw const FormatException('Expected a JSON array for catalog data.');
    }
    return decoded
        .map((entry) => LocalCatalogItem.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  String get formattedPrice {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(price);
  }

  String? get formattedCompareAtPrice {
    final comp = compareAtPrice;
    if (comp == null || comp <= price) return null;
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(comp);
  }
}
