part of 'order_bloc.dart';

sealed class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object?> get props => [];
}

final class OrderInitialState extends OrderState {
  const OrderInitialState();
}

final class OrderLoadingState extends OrderState {
  const OrderLoadingState();
}

final class OrderSuccessState extends OrderState {
  const OrderSuccessState(this.order);

  final OrderEntity order;

  @override
  List<Object?> get props => [order];
}

final class OrderErrorState extends OrderState {
  const OrderErrorState(this.errorMessage);

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}
