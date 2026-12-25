import 'package:freezed_annotation/freezed_annotation.dart';
import 'shipping_quote_model.dart';

part 'checkout_quote_model.freezed.dart';
part 'checkout_quote_model.g.dart';

@freezed
abstract class CheckoutQuoteModel with _$CheckoutQuoteModel {
  const CheckoutQuoteModel._();

  const factory CheckoutQuoteModel({
    String? quoteId,
    DateTime? expiresAt,
    int? totalWeightGrams,
    int? billableWeightKg,
    @Default(true) bool isSimulated,
    @Default('MOCK') String shippingProvider,
    required num subtotal,
    required num shippingFee,
    required ShippingQuoteModel shippingOption,
    @Default(0) num discountAmount,
    required num totalAmount,
    @Default('IDR') String currency,
  }) = _CheckoutQuoteModel;

  factory CheckoutQuoteModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutQuoteModelFromJson(json);

  double get subtotalDouble => subtotal.toDouble();
  double get shippingFeeDouble => shippingFee.toDouble();
  double get totalAmountDouble => totalAmount.toDouble();
}
