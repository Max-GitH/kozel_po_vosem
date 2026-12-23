import '../errors/failure.dart';

sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Fail<T> extends Result<T> {
  const Fail(this.failure);

  final Failure failure;
}
