import 'package:equatable/equatable.dart';

class OrderEntity extends Equatable {
  const OrderEntity({
    required this.orderId,
    required this.status,
    this.paymentUrl,
  });

  final int orderId;
  final String status;
  final String? paymentUrl;

  @override
  List<Object?> get props => [orderId, status, paymentUrl];
}
