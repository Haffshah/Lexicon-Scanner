/// Sealed result type for wrapping API / async operation outcomes.
/// Use this instead of throwing exceptions from repositories.
///
/// Usage:
/// ```dart
/// ApiResult<Contact> result = await repository.fetchContact(id);
/// result.when(
///   success: (data) => ...,
///   failure: (error, code) => ...,
/// );
/// ```
sealed class ApiResult<T> {
  const ApiResult();

  // ─── Factory constructors ─────────────────────────────────────────────────────
  const factory ApiResult.success(T data) = Success<T>;
  const factory ApiResult.failure(String message, {int? statusCode}) = Failure<T>;

  // ─── Pattern matching ─────────────────────────────────────────────────────────
  R when<R>({
    required R Function(T data) success,
    required R Function(String message, int? statusCode) failure,
  }) {
    return switch (this) {
      Success<T>(data: final d)                          => success(d),
      Failure<T>(message: final m, statusCode: final c)  => failure(m, c),
    };
  }

  R? whenOrNull<R>({
    R Function(T data)? success,
    R Function(String message, int? statusCode)? failure,
  }) {
    return switch (this) {
      Success<T>(data: final d)                          => success?.call(d),
      Failure<T>(message: final m, statusCode: final c)  => failure?.call(m, c),
    };
  }

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get dataOrNull => switch (this) {
    Success<T>(data: final d) => d,
    Failure<T>()              => null,
  };
}

final class Success<T> extends ApiResult<T> {
  final T data;
  const Success(this.data);
}

final class Failure<T> extends ApiResult<T> {
  final String message;
  final int? statusCode;
  const Failure(this.message, {this.statusCode});
}
