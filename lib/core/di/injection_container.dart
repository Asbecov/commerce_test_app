import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import 'package:commerce_app/data/datasources/order_api_client.dart';
import 'package:commerce_app/data/datasources/order_remote_datasource.dart';
import 'package:commerce_app/data/repositories/order_repository_impl.dart';
import 'package:commerce_app/domain/repositories/order_repository.dart';
import 'package:commerce_app/domain/usecases/create_order_usecase.dart';
import 'package:commerce_app/presentation/bloc/order_bloc.dart';
import 'package:commerce_app/core/network/network_info.dart';

final sl = GetIt.instance;

Future<void> initDependencies(
    {String baseUrl = 'https://api.example.com'}) async {
  sl.registerLazySingleton(() => Connectivity());

  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(LogInterceptor(
      logPrint: (message) => debugPrint(message.toString()),
      responseBody: true,
    ));
    return dio;
  });

  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<Connectivity>()),
  );

  sl.registerLazySingleton(() => OrderApiClient(sl<Dio>()));

  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(
      apiClient: sl<OrderApiClient>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(sl<OrderRemoteDataSource>()),
  );

  sl.registerLazySingleton(() => CreateOrderUseCase(sl<OrderRepository>()));

  sl.registerFactory(() => OrderBloc(sl<CreateOrderUseCase>()));
}
