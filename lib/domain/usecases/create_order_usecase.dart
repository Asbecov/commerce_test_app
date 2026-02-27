import 'package:commerce_app/domain/entities/order_entity.dart';
import 'package:commerce_app/domain/repositories/order_repository.dart';

class CreateOrderUseCase {
  const CreateOrderUseCase(this._repository);

  final OrderRepository _repository;

  Future<OrderEntity> call({
    required int userId,
    required int serviceId,
  }) {
    return _repository.createOrder(userId: userId, serviceId: serviceId);
  }
}
