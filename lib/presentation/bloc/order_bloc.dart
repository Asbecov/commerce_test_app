import 'package:commerce_app/domain/entities/order_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:commerce_app/core/exceptions/api_exception.dart';
import 'package:commerce_app/domain/usecases/create_order_usecase.dart';

part 'order_event.dart';
part 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  OrderBloc(this._createOrderUseCase) : super(const OrderInitialState()) {
    on<SubmitOrderEvent>(_onSubmit);
    on<RetryOrderEvent>(
      (event, emit) => _onSubmit(
        SubmitOrderEvent(userId: event.userId, serviceId: event.serviceId),
        emit,
      ),
    );
  }

  final CreateOrderUseCase _createOrderUseCase;

  Future<void> _onSubmit(
    SubmitOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoadingState());

    try {
      final order = await _createOrderUseCase(
        userId: event.userId,
        serviceId: event.serviceId,
      );

      emit(OrderSuccessState(order));
    } on ApiException catch (e) {
      emit(OrderErrorState(e.message));
    } catch (e) {
      emit(OrderErrorState('Произошла непредвиденная ошибка: $e'));
    }
  }
}
