import 'package:commerce_app/core/exceptions/api_exception.dart';
import 'package:commerce_app/core/network/network_info.dart';
import 'package:commerce_app/data/datasources/order_api_client.dart';
import 'package:commerce_app/data/datasources/order_remote_datasource.dart';
import 'package:commerce_app/data/models/order_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'order_remote_datasource_test.mocks.dart';

@GenerateMocks([OrderApiClient, NetworkInfo])
void main() {
  late MockOrderApiClient mockApiClient;
  late MockNetworkInfo mockNetworkInfo;
  late OrderRemoteDataSourceImpl dataSource;

  setUp(() {
    mockApiClient = MockOrderApiClient();
    mockNetworkInfo = MockNetworkInfo();
    dataSource = OrderRemoteDataSourceImpl(
      apiClient: mockApiClient,
      networkInfo: mockNetworkInfo,
    );
  });

  const tUserId = 1;
  const tServiceId = 42;

  const tOrderModel = OrderModel(
    orderId: 100,
    status: 'pending',
    paymentUrl: 'https://pay.example.com/100',
  );

  group('createOrder — успех', () {
    setUp(() {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockApiClient.createOrder(any)).thenAnswer((_) async => tOrderModel);
    });

    test('возвращает OrderModel при статусе 200', () async {
      final result = await dataSource.createOrder(
        userId: tUserId,
        serviceId: tServiceId,
      );

      expect(result, tOrderModel);
      verify(mockApiClient.createOrder({
        'userId': tUserId,
        'serviceId': tServiceId,
      })).called(1);
    });
  });

  group('createOrder — нет интернета', () {
    setUp(() {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => false);
    });

    test('бросает ApiException.noInternet()', () async {
      final call = dataSource.createOrder(
        userId: tUserId,
        serviceId: tServiceId,
      );

      await expectLater(
        call,
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('интернет'),
          ),
        ),
      );

      verifyNever(mockApiClient.createOrder(any));
    });
  });

  group('createOrder — ошибка 400', () {
    setUp(() {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockApiClient.createOrder(any)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/orders'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/api/orders'),
            statusCode: 400,
            data: {'message': 'Неверные параметры запроса'},
          ),
        ),
      );
    });

    test('бросает ApiException с кодом 400', () async {
      final call = dataSource.createOrder(
        userId: tUserId,
        serviceId: tServiceId,
      );

      await expectLater(
        call,
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having(
                (e) => e.message,
                'message',
                contains('Неверные параметры'),
              ),
        ),
      );
    });
  });

  group('createOrder — таймаут', () {
    setUp(() {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockApiClient.createOrder(any)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/orders'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
    });

    test('бросает ApiException.timeout()', () async {
      final call = dataSource.createOrder(
        userId: tUserId,
        serviceId: tServiceId,
      );

      await expectLater(
        call,
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('10 с'),
          ),
        ),
      );
    });
  });
}
