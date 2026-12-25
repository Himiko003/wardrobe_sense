import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/home/presentation/widgets/home_wardrobe_summary.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';

WardrobeItemModel _buildWardrobeItem({
  required String id,
  String? purchasePrice,
  int wearCount = 0,
}) {
  final now = DateTime(2026, 12, 7);
  return WardrobeItemModel(
    id: id,
    userId: 'user-1',
    name: 'Garment $id',
    category: WardrobeCategory.tops,
    primaryColor: 'Cream',
    pattern: WardrobePattern.solid,
    currency: 'IDR',
    purchasePrice: purchasePrice,
    status: WardrobeItemStatus.active,
    wearCount: wearCount,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('HomeWardrobeSummary.computeAverageCpw Unit Tests (AAA)', () {
    test(
        'returns placeholder when list is empty or items lack valid price and wear count',
        () {
      // Arrange
      final items = <WardrobeItemModel>[
        _buildWardrobeItem(id: 'no-price', purchasePrice: null, wearCount: 4),
        _buildWardrobeItem(id: 'zero-wear', purchasePrice: '450000', wearCount: 0),
      ];

      // Act
      final result = HomeWardrobeSummary.computeAverageCpw(items);

      // Assert
      expect(result.value, '—');
      expect(result.hint, 'Add price & wears');
    });

    test(
        'calculates accurate arithmetic average Cost Per Wear across multiple items in thousands',
        () {
      // Arrange
      final items = <WardrobeItemModel>[
        _buildWardrobeItem(id: 'overshirt', purchasePrice: '300000', wearCount: 3),
        _buildWardrobeItem(id: 'trousers', purchasePrice: '500000', wearCount: 2),
        _buildWardrobeItem(id: 'untracked', purchasePrice: null, wearCount: 5),
      ];

      // Act
      final result = HomeWardrobeSummary.computeAverageCpw(items);

      // Assert
      expect(result.value, 'Rp 175k');
      expect(result.hint, '2 items tracked');
    });

    test('formats Cost Per Wear in millions for high-value single-wear item',
        () {
      // Arrange
      final items = <WardrobeItemModel>[
        _buildWardrobeItem(
          id: 'tailored-coat',
          purchasePrice: '3000000',
          wearCount: 2,
        ),
      ];

      // Act
      final result = HomeWardrobeSummary.computeAverageCpw(items);

      // Assert
      expect(result.value, 'Rp 1.5M');
      expect(result.hint, '1 item tracked');
    });
  });
}
