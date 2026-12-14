/// Typed domain, persistence, content, and platform errors for PlantLover.
sealed class AppError implements Exception {
  const AppError(this.message, {this.cause});

  /// User-readable description that never exposes sensitive local paths.
  final String message;

  /// Optional underlying error object for diagnostics.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Validation failure at the domain boundary (lengths, required fields, bounds).
final class ValidationError extends AppError {
  const ValidationError(super.message, {this.field});

  final String? field;
}

/// Failure reading from or writing to the local SQLite/Drift database.
final class DatabaseError extends AppError {
  const DatabaseError(super.message, {super.cause});
}

/// Requested entity could not be found in local storage.
final class NotFoundError extends AppError {
  const NotFoundError(super.message);
}

/// Failure loading or parsing bundled content assets (e.g. species JSON).
final class ContentError extends AppError {
  const ContentError(super.message, {super.cause});
}

/// Failure importing, resolving, or deleting an app-private photo file.
final class PhotoStorageError extends AppError {
  const PhotoStorageError(super.message, {super.cause});
}

/// Failure checking permissions or scheduling/canceling local reminders.
final class ReminderError extends AppError {
  const ReminderError(super.message, {super.cause});
}

/// Failure configuring or calling a user-provided AI endpoint.
final class AiServiceError extends AppError {
  const AiServiceError(super.message, {super.cause, this.statusCode});

  final int? statusCode;
}

/// Raised when saving a photo would exceed the user's configured storage limit.
final class StorageLimitExceededError extends AppError {
  const StorageLimitExceededError({
    required this.activeBytes,
    required this.limitBytes,
    required this.incomingBytes,
  }) : super(
         'Photo storage limit reached. Increase the limit, archive older photos, or clear existing photos to continue.',
       );

  final int activeBytes;
  final int limitBytes;
  final int incomingBytes;
}
