import 'package:bloc_test/bloc_test.dart';
import 'package:commerce_app/core/exceptions/api_exception.dart';
import 'package:commerce_app/domain/entities/order_entity.dart';
import 'package:commerce_app/domain/usecases/create_order_usecase.dart';
import 'package:commerce_app/presentation/bloc/order_bloc.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'order_bloc_test.mocks.dart';

// dart run build_runner build
@GenerateMocks([CreateOrderUseCase])
void main() {
  late MockCreateOrderUseCase mockUseCase;

  setUp(() {
    mockUseCase = MockCreateOrderUseCase();
  });

  const tEvent = SubmitOrderEvent(userId: 1, serviceId: 42);

  const tOrder = OrderEntity(
    orderId: 100,
    status: 'pending',
    paymentUrl: 'https://pay.example.com/100',
  );

  // ── Начальное состояние ────────────────────────────────────────────────────
  test('начальное состояние — OrderInitialState', () {
    expect(OrderBloc(mockUseCase).state, const OrderInitialState());
  });

  // ── Успешное создание заказа ───────────────────────────────────────────────
  blocTest<OrderBloc, OrderState>(
    'переходит loading → success при успешном ответе',
    build: () {
      when(mockUseCase(
              userId: anyNamed('userId'), serviceId: anyNamed('serviceId')))
          .thenAnswer((_) async => tOrder);
      return OrderBloc(mockUseCase);
    },
    act: (bloc) => bloc.add(tEvent),
    expect: () => [
      const OrderLoadingState(),
      const OrderSuccessState(tOrder),
    ],
    verify: (_) {
      verify(mockUseCase(userId: 1, serviceId: 42)).called(1);
    },
  );

  // ── Ошибка API ─────────────────────────────────────────────────────────────
  blocTest<OrderBloc, OrderState>(
    'переходит loading → error при ApiException',
    build: () {
      when(mockUseCase(
              userId: anyNamed('userId'), serviceId: anyNamed('serviceId')))
          .thenThrow(const ApiException(message: 'Нет интернета'));
      return OrderBloc(mockUseCase);
    },
    act: (bloc) => bloc.add(tEvent),
    expect: () => [
      const OrderLoadingState(),
      const OrderErrorState('Нет интернета'),
    ],
  );

  // ── Повтор после ошибки ────────────────────────────────────────────────────
  blocTest<OrderBloc, OrderState>(
    'RetryOrderEvent после ошибки запускает новый запрос',
    build: () {
      // Первый вызов — ошибка, второй — успех.
      var callCount = 0;
      when(mockUseCase(
              userId: anyNamed('userId'), serviceId: anyNamed('serviceId')))
          .thenAnswer((_) async {
        callCount++;
        if (callCount == 1) throw const ApiException(message: 'Нет сети');
        return tOrder;
      });
      return OrderBloc(mockUseCase);
    },
    act: (bloc) async {
      bloc.add(tEvent);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const RetryOrderEvent(userId: 1, serviceId: 42));
    },
    expect: () => [
      const OrderLoadingState(),
      const OrderErrorState('Нет сети'),
      const OrderLoadingState(),
      const OrderSuccessState(tOrder),
    ],
  );
}
