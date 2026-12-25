class WardrobeAnalyticsDistribution {
  const WardrobeAnalyticsDistribution({
    required this.label,
    required this.count,
    required this.percentage,
  });

  final String label;
  final int count;
  final int percentage;

  factory WardrobeAnalyticsDistribution.fromJson(Map<String, dynamic> json) {
    return WardrobeAnalyticsDistribution(
      label: (json['label'] ?? '').toString(),
      count: (json['count'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toInt() ?? 0,
    );
  }
}

class WardrobeAnalyticsItemSummary {
  const WardrobeAnalyticsItemSummary({
    required this.id,
    required this.name,
    required this.category,
    required this.primaryColor,
    required this.wearCount,
    this.purchasePrice,
    this.currency = 'IDR',
    this.costPerWear,
    this.imageUrl,
    this.lastWornAt,
    this.createdAt,
  });

  final String id;
  final String name;
  final String category;
  final String primaryColor;
  final int wearCount;
  final num? purchasePrice;
  final String currency;
  final num? costPerWear;
  final String? imageUrl;
  final DateTime? lastWornAt;
  final DateTime? createdAt;

  factory WardrobeAnalyticsItemSummary.fromJson(Map<String, dynamic> json) {
    return WardrobeAnalyticsItemSummary(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      primaryColor: (json['primaryColor'] ?? '').toString(),
      wearCount: (json['wearCount'] as num?)?.toInt() ?? 0,
      purchasePrice: json['purchasePrice'] as num?,
      currency: (json['currency'] ?? 'IDR').toString(),
      costPerWear: json['costPerWear'] as num?,
      imageUrl: json['imageUrl'] as String?,
      lastWornAt: json['lastWornAt'] is String
          ? DateTime.tryParse(json['lastWornAt'] as String)
          : null,
      createdAt: json['createdAt'] is String
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}

class WardrobeAnalyticsModel {
  const WardrobeAnalyticsModel({
    required this.totalItems,
    required this.wornItemsCount,
    required this.unusedItemsCount,
    required this.utilizationPercent,
    required this.totalEstimatedValue,
    required this.valuedItemsCount,
    this.averageCostPerWear,
    required this.trackedCpwItemsCount,
    this.currency = 'IDR',
    this.categoryDistribution = const [],
    this.colorDistribution = const [],
    this.unusedItems = const [],
    this.bestCpwItems = const [],
    this.needsMoreWearItems = const [],
  });

  final int totalItems;
  final int wornItemsCount;
  final int unusedItemsCount;
  final int utilizationPercent;
  final num totalEstimatedValue;
  final int valuedItemsCount;
  final num? averageCostPerWear;
  final int trackedCpwItemsCount;
  final String currency;
  final List<WardrobeAnalyticsDistribution> categoryDistribution;
  final List<WardrobeAnalyticsDistribution> colorDistribution;
  final List<WardrobeAnalyticsItemSummary> unusedItems;
  final List<WardrobeAnalyticsItemSummary> bestCpwItems;
  final List<WardrobeAnalyticsItemSummary> needsMoreWearItems;

  factory WardrobeAnalyticsModel.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(
      dynamic raw,
      T Function(Map<String, dynamic>) mapper,
    ) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => mapper(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }

    return WardrobeAnalyticsModel(
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      wornItemsCount: (json['wornItemsCount'] as num?)?.toInt() ?? 0,
      unusedItemsCount: (json['unusedItemsCount'] as num?)?.toInt() ?? 0,
      utilizationPercent: (json['utilizationPercent'] as num?)?.toInt() ?? 0,
      totalEstimatedValue: (json['totalEstimatedValue'] as num?) ?? 0,
      valuedItemsCount: (json['valuedItemsCount'] as num?)?.toInt() ?? 0,
      averageCostPerWear: json['averageCostPerWear'] as num?,
      trackedCpwItemsCount:
          (json['trackedCpwItemsCount'] as num?)?.toInt() ?? 0,
      currency: (json['currency'] ?? 'IDR').toString(),
      categoryDistribution: parseList(
        json['categoryDistribution'],
        WardrobeAnalyticsDistribution.fromJson,
      ),
      colorDistribution: parseList(
        json['colorDistribution'],
        WardrobeAnalyticsDistribution.fromJson,
      ),
      unusedItems: parseList(
        json['unusedItems'],
        WardrobeAnalyticsItemSummary.fromJson,
      ),
      bestCpwItems: parseList(
        json['bestCpwItems'],
        WardrobeAnalyticsItemSummary.fromJson,
      ),
      needsMoreWearItems: parseList(
        json['needsMoreWearItems'],
        WardrobeAnalyticsItemSummary.fromJson,
      ),
    );
  }
}
