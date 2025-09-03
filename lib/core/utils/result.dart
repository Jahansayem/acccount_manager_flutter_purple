/// Result wrapper for handling success and failure cases
sealed class Result<T> {
  const Result();

  /// Creates a successful result
  const factory Result.success(T data) = Success<T>;

  /// Creates a failed result
  const factory Result.failure(String error) = Failure<T>;

  /// Whether the result is successful
  bool get isSuccess => this is Success<T>;

  /// Whether the result is a failure
  bool get isFailure => this is Failure<T>;

  /// Gets the data if successful, null otherwise
  T? get data {
    if (this is Success<T>) {
      return (this as Success<T>).data;
    }
    return null;
  }

  /// Gets the error if failed, null otherwise
  String? get error {
    if (this is Failure<T>) {
      return (this as Failure<T>).error;
    }
    return null;
  }
}

/// Successful result
class Success<T> extends Result<T> {
  /// Creates a successful result
  const Success(this.data);

  /// The data returned from the operation
  final T data;

  @override
  String toString() => 'Success(data: $data)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Success<T> &&
          runtimeType == other.runtimeType &&
          data == other.data;

  @override
  int get hashCode => data.hashCode;
}

/// Failed result
class Failure<T> extends Result<T> {
  /// Creates a failed result
  const Failure(this.error);

  /// The error message
  final String error;

  @override
  String toString() => 'Failure(error: $error)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure<T> &&
          runtimeType == other.runtimeType &&
          error == other.error;

  @override
  int get hashCode => error.hashCode;
}