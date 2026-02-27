part of 'order_bloc.dart';

sealed class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

final class SubmitOrderEvent extends OrderEvent {
  const SubmitOrderEvent({
    required this.userId,
    required this.serviceId,
  });

  final int userId;
  final int serviceId;

  @override
  List<Object?> get props => [userId, serviceId];
}

final class RetryOrderEvent extends OrderEvent {
  const RetryOrderEvent({
    required this.userId,
    required this.serviceId,
  });

  final int userId;
  final int serviceId;

  @override
  List<Object?> get props => [userId, serviceId];
}
