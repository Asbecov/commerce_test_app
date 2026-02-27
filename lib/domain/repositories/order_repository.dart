import 'package:commerce_app/domain/entities/order_entity.dart';

abstract interface class OrderRepository {
  Future<OrderEntity> createOrder({
    required int userId,
    required int serviceId,
  });
}
