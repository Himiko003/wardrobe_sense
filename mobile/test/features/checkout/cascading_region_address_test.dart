import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/checkout/data/models/checkout_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/order_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/shipping_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/user_address_model.dart';
import 'package:wardrobe_sense/features/checkout/data/repositories/checkout_repository.dart';
import 'package:wardrobe_sense/features/checkout/data/repositories/region_repository.dart';
import 'package:wardrobe_sense/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:wardrobe_sense/features/checkout/presentation/widgets/add_address_sheet.dart';

class _TestAuth extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'user-1',
        email: 'user1@mailinator.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );
}

class _FakeRegionRepo implements RegionRepository {
  @override
  Future<List<RegionItem>> getProvinces() async => const [
        RegionItem(id: '31', name: 'DKI Jakarta'),
        RegionItem(id: '32', name: 'Jawa Barat'),
      ];

  @override
  Future<List<RegionItem>> getRegencies(String provinceId) async {
    if (provinceId == '31') {
      return const [
        RegionItem(id: '3174', name: 'Kota Jakarta Selatan'),
        RegionItem(id: '3171', name: 'Kota Jakarta Pusat'),
      ];
    }
    return const [
      RegionItem(id: '3273', name: 'Kota Bandung'),
    ];
  }

  @override
  Future<List<RegionItem>> getDistricts(String regencyId) async {
    if (regencyId == '3174') {
      return const [
        RegionItem(id: '317406', name: 'Kebayoran Baru'),
      ];
    }
    return const [
      RegionItem(id: '327301', name: 'Sukasari'),
    ];
  }

  @override
  Future<List<RegionItem>> getVillages(String districtId) async {
    if (districtId == '317406') {
      return const [
        RegionItem(id: '3174061001', name: 'Senayan'),
      ];
    }
    return const [
      RegionItem(id: '3273011001', name: 'Isola'),
    ];
  }
}

class _CapturingCheckoutRepo implements CheckoutRepository {
  Map<String, dynamic>? createdPayload;

  @override
  Future<List<UserAddressModel>> getAddresses() async => const [];

  @override
  Future<UserAddressModel> createAddress(Map<String, dynamic> data) async {
    createdPayload = data;
    return UserAddressModel(
      id: 'addr-new',
      userId: 'user-1',
      label: (data['label'] as String?) ?? 'Home',
      recipientName: (data['recipientName'] as String?) ?? '',
      phoneNumber: (data['phoneNumber'] as String?) ?? '',
      streetAddress: (data['streetAddress'] as String?) ?? '',
      subdistrict: data['subdistrict'] as String?,
      district: data['district'] as String?,
      city: (data['city'] as String?) ?? '',
      province: (data['province'] as String?) ?? '',
      postalCode: (data['postalCode'] as String?) ?? '',
    );
  }

  @override
  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) =>
      throw UnimplementedError();

  @override
  Future<UserAddressModel> setDefaultAddress(String addressId) =>
      throw UnimplementedError();

  @override
  Future<void> deleteAddress(String addressId) => throw UnimplementedError();

  @override
  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId) =>
      throw UnimplementedError();

  @override
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? voucherCode,
  }) =>
      throw UnimplementedError();

  @override
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? quoteId,
    String? notes,
    String? voucherCode,
  }) =>
      throw UnimplementedError();

  @override
  Future<List<OrderModel>> getOrders() => throw UnimplementedError();

  @override
  Future<OrderModel> getOrderById(String orderId) => throw UnimplementedError();

  @override
  Future<OrderModel> cancelOrder(String orderId) => throw UnimplementedError();
}

void main() {
  testWidgets(
    'AddAddressSheet cascades Province -> City -> District -> Subdistrict and submits all region fields',
    (tester) async {
      final checkoutRepo = _CapturingCheckoutRepo();

      await tester.binding.setSurfaceSize(const Size(430, 960));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_TestAuth.new),
            checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
            regionRepositoryProvider.overrideWithValue(_FakeRegionRepo()),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: AddAddressSheet(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fill recipient & phone
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Febriyan pratama'),
        'Razan User',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. 08123456789'),
        '081234567890',
      );

      Future<void> tapPicker(String text) async {
        final field = find.text(text).first;
        await tester.ensureVisible(field);
        await tester.tap(field);
        await tester.pumpAndSettle();
      }

      // 1. Open Province picker, search "DKI Jakarta" -> filters out Jawa Barat
      await tapPicker('Select Province');
      expect(find.text('DKI Jakarta'), findsOneWidget);
      expect(find.text('Jawa Barat'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(BottomSheet).last,
          matching: find.byType(TextField),
        ),
        'DKI Jakarta',
      );
      await tester.pumpAndSettle();
      final dkiOption = find.descendant(
        of: find.byType(ListTile),
        matching: find.text('DKI Jakarta'),
      );
      expect(dkiOption, findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.text('Jawa Barat'),
        ),
        findsNothing,
      );
      await tester.tap(dkiOption);
      await tester.pumpAndSettle();

      // 2. City picker now shows Kota Jakarta Selatan & Kota Jakarta Pusat
      await tapPicker('Select City / Regency');
      expect(find.text('Kota Jakarta Selatan'), findsOneWidget);
      expect(find.text('Kota Jakarta Pusat'), findsOneWidget);
      await tester.tap(find.text('Kota Jakarta Selatan'));
      await tester.pumpAndSettle();

      // 3. District picker loads Kebayoran Baru
      await tapPicker('Select District (Kecamatan)');
      expect(find.text('Kebayoran Baru'), findsOneWidget);
      await tester.tap(find.text('Kebayoran Baru'));
      await tester.pumpAndSettle();

      // 4. Village/Subdistrict picker loads Senayan
      await tapPicker('Select Subdistrict (Kelurahan)');
      expect(find.text('Senayan'), findsOneWidget);
      await tester.tap(find.text('Senayan'));
      await tester.pumpAndSettle();

      // 5. Switch province to Jawa Barat -> resets City/District/Subdistrict
      await tapPicker('DKI Jakarta');
      await tester.tap(find.text('Jawa Barat'));
      await tester.pumpAndSettle();

      await tapPicker('Select City / Regency');
      expect(find.text('Kota Bandung'), findsOneWidget);
      await tester.tap(find.text('Kota Bandung'));
      await tester.pumpAndSettle();

      await tapPicker('Select District (Kecamatan)');
      await tester.tap(find.text('Sukasari'));
      await tester.pumpAndSettle();

      await tapPicker('Select Subdistrict (Kelurahan)');
      await tester.tap(find.text('Isola'));
      await tester.pumpAndSettle();

      // Fill Street & Postal Code
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Jl. Senopati No. 45, RT 01/RW 02'),
        'Jl. Setiabudhi No. 12',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. 12190'),
        '40154',
      );

      final saveBtn = find.text('SAVE ADDRESS');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(checkoutRepo.createdPayload, isNotNull);
      expect(checkoutRepo.createdPayload!['province'], 'Jawa Barat');
      expect(checkoutRepo.createdPayload!['city'], 'Kota Bandung');
      expect(checkoutRepo.createdPayload!['district'], 'Sukasari');
      expect(checkoutRepo.createdPayload!['subdistrict'], 'Isola');
      expect(
        checkoutRepo.createdPayload!['streetAddress'],
        'Jl. Setiabudhi No. 12',
      );
      expect(checkoutRepo.createdPayload!['postalCode'], '40154');
    },
  );
}
