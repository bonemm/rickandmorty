import 'package:flutter_test/flutter_test.dart';
import 'package:rick_and_morty/utils/result.dart';

extension ResultTestExtensions<T> on Result<T> {
  T get okValue => switch (this) {
    Ok(:final value) => value,
    Failure(:final error) => throw TestFailure('Ожидался Ok, получен Failure($error)'),
  };

  Exception get failureError => switch (this) {
    Failure(:final error) => error,
    Ok(:final value) => throw TestFailure('Ожидался Failure, получен Ok($value)'),
  };
}
