/// Результат операции, которая может завершиться ошибкой.
///
/// Слой данных не пробрасывает исключения наверх, а возвращает их явно:
/// `switch` по sealed-классу заставляет вызывающий код обработать оба исхода.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;

  @override
  String toString() => 'Ok($value)';
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);

  final Exception error;

  @override
  String toString() => 'Failure($error)';
}
