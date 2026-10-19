/// Ошибки обращения к API. Sealed — UI сопоставляет их с сообщениями исчерпывающе.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Нет соединения, обрыв или таймаут.
final class NetworkException extends ApiException {
  const NetworkException(super.message);
}

/// Сервер ответил неуспешным статусом.
final class ServerException extends ApiException {
  const ServerException(this.statusCode) : super('HTTP $statusCode');

  final int statusCode;
}

/// Ответ не удалось разобрать.
final class ParsingException extends ApiException {
  const ParsingException(super.message);
}
