import 'package:freezed_annotation/freezed_annotation.dart';

part 'shipping_quote_model.freezed.dart';
part 'shipping_quote_model.g.dart';

@freezed
abstract class ShippingQuoteModel with _$ShippingQuoteModel {
  const factory ShippingQuoteModel({
    required String courierCode,
    required String courierName,
    required String serviceCode,
    required String serviceName,
    required num cost,
    required String etd,
    required String description,
    @Default('MOCK') String provider,
    @Default(true) bool isSimulated,
    String? zone,
    int? totalWeightGrams,
    int? billableWeightKg,
  }) = _ShippingQuoteModel;

  factory ShippingQuoteModel.fromJson(Map<String, dynamic> json) =>
      _$ShippingQuoteModelFromJson(json);
}
