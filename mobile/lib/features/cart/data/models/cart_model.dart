import 'package:freezed_annotation/freezed_annotation.dart';
import 'cart_item_model.dart';

part 'cart_model.freezed.dart';
part 'cart_model.g.dart';

@freezed
abstract class CartModel with _$CartModel {
  const CartModel._();

  const factory CartModel({
    String? id,
    String? userId,
    @Default(<CartItemModel>[]) List<CartItemModel> items,
    @Default(0) int totalItems,
    @Default(0) num subtotal,
    @Default('IDR') String currency,
  }) = _CartModel;

  factory CartModel.fromJson(Map<String, dynamic> json) =>
      _$CartModelFromJson(json);

  double get subtotalDouble => subtotal.toDouble();
  bool get isEmpty => items.isEmpty;
}

