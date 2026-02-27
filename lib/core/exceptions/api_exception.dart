/// Кастомное исключение для всех ошибок API-слоя.
///
/// [statusCode] — HTTP-код ответа (null при сетевой ошибке / таймауте).
/// [message]    — читаемое сообщение об ошибке.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  /// Ошибка 4xx / 5xx от сервера.
  factory ApiException.fromStatusCode(int statusCode, String message) {
    return ApiException(message: message, statusCode: statusCode);
  }

  /// Нет подключения к интернету.
  factory ApiException.noInternet() {
    return const ApiException(
      message: 'Нет подключения к интернету. Проверьте сетевые настройки.',
    );
  }

  /// Превышено время ожидания ответа.
  factory ApiException.timeout() {
    return const ApiException(
      message: 'Превышено время ожидания (10 с). Попробуйте ещё раз.',
    );
  }

  /// Неизвестная / необработанная ошибка.
  factory ApiException.unknown([String? detail]) {
    return ApiException(
      message: detail ?? 'Произошла неизвестная ошибка.',
    );
  }

  bool get isClientError => statusCode != null && statusCode! >= 400 && statusCode! < 500;
  bool get isServerError => statusCode != null && statusCode! >= 500;

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message)';
}
