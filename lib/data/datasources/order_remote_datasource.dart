import 'package:dio/dio.dart';

import 'package:commerce_app/core/exceptions/api_exception.dart';
import 'package:commerce_app/core/network/network_info.dart';
import 'package:commerce_app/data/models/order_model.dart';
import 'order_api_client.dart';

abstract interface class OrderRemoteDataSource {
  Future<OrderModel> createOrder({
    required int userId,
    required int serviceId,
  });
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  OrderRemoteDataSourceImpl({
    required this.apiClient,
    required this.networkInfo,
  });

  final OrderApiClient apiClient;
  final NetworkInfo networkInfo;

  static const _timeout = Duration(seconds: 10);

  @override
  Future<OrderModel> createOrder({
    required int userId,
    required int serviceId,
  }) async {
    if (!await networkInfo.isConnected) {
      throw ApiException.noInternet();
    }

    try {
      final order = await apiClient
          .createOrder({'userId': userId, 'serviceId': serviceId}).timeout(
        _timeout,
        onTimeout: () => throw ApiException.timeout(),
      );
      return order;
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } catch (e) {
      throw ApiException.unknown(e.toString());
    }
  }

  ApiException _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout ||
            DioExceptionType.sendTimeout ||
            DioExceptionType.receiveTimeout:
        return ApiException.timeout();

      case DioExceptionType.connectionError:
        return ApiException.unknown();

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 0;
        final message =
            _extractMessage(e.response) ?? 'Ошибка сервера ($statusCode)';
        return ApiException.fromStatusCode(statusCode, message);

      default:
        return ApiException.unknown(e.message);
    }
  }

  String? _extractMessage(Response? response) {
    if (response?.data is Map<String, dynamic>) {
      final data = response!.data as Map<String, dynamic>;
      return data['message']?.toString() ?? data['error']?.toString();
    }
    return null;
  }
}
