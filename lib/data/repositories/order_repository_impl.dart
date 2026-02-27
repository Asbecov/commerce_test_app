import 'package:commerce_app/domain/entities/order_entity.dart';
import 'package:commerce_app/domain/repositories/order_repository.dart';
import 'package:commerce_app/data/datasources/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  const OrderRepositoryImpl(this._remoteDataSource);

  final OrderRemoteDataSource _remoteDataSource;

  @override
  Future<OrderEntity> createOrder({
    required int userId,
    required int serviceId,
  }) async {
    final model = await _remoteDataSource.createOrder(
      userId: userId,
      serviceId: serviceId,
    );
    return model.toEntity();
  }
}
