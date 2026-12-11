/// Outcome of an operation that can fail.
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.error(Exception error) = Failure<T>;

  /// Runs [action] and captures any exception it throws.
  static Future<Result<T>> guard<T>(Future<T> Function() action) async {
    try {
      return Result.ok(await action());
    } on Exception catch (error) {
      return Result.error(error);
    }
  }
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);

  final Exception error;
}
