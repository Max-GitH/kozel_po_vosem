sealed class Failure {
  const Failure(this.message);

  final String message;
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Unknown failure']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}
