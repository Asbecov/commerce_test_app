import 'package:json_annotation/json_annotation.dart';
import 'package:commerce_app/domain/entities/order_entity.dart';

part 'order_model.g.dart';

@JsonSerializable()
class OrderModel {
  const OrderModel({
    required this.orderId,
    required this.status,
    this.paymentUrl,
  });

  @JsonKey(name: 'order_id')
  final int orderId;

  final String status;

  @JsonKey(name: 'payment_url')
  final String? paymentUrl;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderModelToJson(this);

  OrderEntity toEntity() => OrderEntity(
        orderId: orderId,
        status: status,
        paymentUrl: paymentUrl,
      );
}
