import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:commerce_app/data/models/order_model.dart';

part 'order_api_client.g.dart';

@RestApi()
abstract class OrderApiClient {
  factory OrderApiClient(Dio dio, {String baseUrl}) = _OrderApiClient;

  @POST('/api/orders')
  Future<OrderModel> createOrder(@Body() Map<String, dynamic> body);
}
