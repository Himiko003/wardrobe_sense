import 'package:flutter/services.dart';

import '../models/local_catalog_item.dart';

/// Asynchronously loads and decodes catalog items from a bundled JSON asset.
class LocalCatalogLoader {
  const LocalCatalogLoader({
    this.assetPath = defaultAssetPath,
    this.bundle,
  });

  static const String defaultAssetPath = 'assets/data/catalog.json';

  final String assetPath;
  final AssetBundle? bundle;

  /// Reads [assetPath] asynchronously via [AssetBundle] and parses it into
  /// a list of [LocalCatalogItem].
  Future<List<LocalCatalogItem>> loadCatalog() async {
    final activeBundle = bundle ?? rootBundle;
    final rawJson = await activeBundle.loadString(assetPath);
    if (rawJson.trim().isEmpty) {
      return const [];
    }
    return LocalCatalogItem.listFromJsonString(rawJson);
  }
}
