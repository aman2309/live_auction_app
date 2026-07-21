import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'exceptions/app_exceptions.dart';
import 'failures/failure.dart';

enum ErrorCategory {
  firebase,
  network,
  validation,
  permission,
  timeout,
  storage,
  unknown,
}

class AppError {
  final String title;
  final String message;
  final String? details;
  final ErrorCategory category;
  final String? code;
  final bool canRetry;

  const AppError({
    required this.title,
    required this.message,
    this.details,
    required this.category,
    this.code,
    this.canRetry = false,
  });

  factory AppError.fromException(Exception exception) {
    if (exception is AppException) {
      return _fromAppException(exception);
    }
    return AppError(
      title: 'Unexpected Error',
      message: 'Something went wrong. Please try again.',
      details: exception.toString(),
      category: ErrorCategory.unknown,
      canRetry: true,
    );
  }

  factory AppError.fromFailure(Failure failure) {
    if (failure is NetworkFailure) {
      return const AppError(
        title: 'No Internet Connection',
        message: 'Please check your network settings and try again.',
        category: ErrorCategory.network,
        canRetry: true,
      );
    } else if (failure is AuthFailure) {
      return AppError(
        title: 'Authentication Error',
        message: failure.message,
        category: ErrorCategory.firebase,
        canRetry: false,
      );
    } else if (failure is ValidationFailure) {
      return AppError(
        title: 'Validation Error',
        message: failure.message,
        category: ErrorCategory.validation,
        canRetry: false,
      );
    } else if (failure is ServerFailure) {
      return AppError(
        title: 'Server Error',
        message: 'Our servers are having trouble. Please try again.',
        details: failure.message,
        category: ErrorCategory.firebase,
        canRetry: true,
      );
    } else if (failure is PermissionFailure) {
      return const AppError(
        title: 'Permission Denied',
        message: 'You don\'t have permission to perform this action.',
        category: ErrorCategory.permission,
        canRetry: false,
      );
    } else if (failure is StorageFailure) {
      return AppError(
        title: 'Storage Error',
        message: 'Failed to save or retrieve data.',
        details: failure.message,
        category: ErrorCategory.storage,
        canRetry: true,
      );
    } else if (failure is CacheFailure) {
      return AppError(
        title: 'Cache Error',
        message: 'Failed to load cached data.',
        details: failure.message,
        category: ErrorCategory.storage,
        canRetry: true,
      );
    } else if (failure is NotFoundFailure) {
      return AppError(
        title: 'Not Found',
        message: failure.message,
        category: ErrorCategory.unknown,
        canRetry: false,
      );
    } else if (failure is BidFailure) {
      return AppError(
        title: 'Bid Error',
        message: failure.message,
        category: ErrorCategory.firebase,
        canRetry: true,
      );
    }
    return AppError(
      title: 'Something Went Wrong',
      message: failure.message,
      category: ErrorCategory.unknown,
      canRetry: true,
    );
  }

  static AppError _fromAppException(AppException exception) {
    switch (exception) {
      case AuthException():
        return AppError(
          title: 'Authentication Error',
          message: exception.message,
          details: exception.code,
          category: ErrorCategory.firebase,
          code: exception.code,
        );
      case ServerException():
        final categorized = _categorizeFirebaseCode(exception.code);
        return categorized ??
            AppError(
              title: 'Server Error',
              message: 'Our servers are having trouble. Please try again.',
              details: exception.message,
              category: ErrorCategory.firebase,
              code: exception.code,
              canRetry: true,
            );
      case ValidationException():
        return AppError(
          title: 'Validation Error',
          message: exception.message,
          category: ErrorCategory.validation,
        );
      case NetworkException():
        return const AppError(
          title: 'No Internet Connection',
          message: 'Please check your network settings and try again.',
          category: ErrorCategory.network,
          canRetry: true,
        );
      case CacheException():
        return AppError(
          title: 'Cache Error',
          message: exception.message,
          category: ErrorCategory.storage,
          canRetry: true,
        );
      case StorageException():
        return AppError(
          title: 'Storage Error',
          message: exception.message,
          category: ErrorCategory.storage,
          canRetry: true,
        );
      default:
        return AppError(
          title: 'Unexpected Error',
          message: exception.message,
          details: exception.code,
          category: ErrorCategory.unknown,
          canRetry: true,
        );
    }
  }

  static AppError? _categorizeFirebaseCode(String? code) {
    if (code == null) return null;
    switch (code) {
      case 'network-request-failed':
        return const AppError(
          title: 'Network Error',
          message: 'Your internet connection appears to be offline.',
          category: ErrorCategory.network,
          canRetry: true,
        );
      case 'timeout':
      case 'deadline-exceeded':
        return const AppError(
          title: 'Request Timed Out',
          message: 'The request took too long. Please try again.',
          category: ErrorCategory.timeout,
          canRetry: true,
        );
      case 'permission-denied':
      case 'unavailable':
        return const AppError(
          title: 'Permission Denied',
          message: 'You don\'t have permission to access this resource.',
          category: ErrorCategory.permission,
        );
      case 'not-found':
        return const AppError(
          title: 'Not Found',
          message: 'The requested resource was not found.',
          category: ErrorCategory.firebase,
        );
      case 'resource-exhausted':
        return const AppError(
          title: 'Too Many Requests',
          message: 'You\'re doing that too often. Please wait a moment.',
          category: ErrorCategory.firebase,
          canRetry: true,
        );
      case 'unauthenticated':
        return const AppError(
          title: 'Session Expired',
          message: 'Your session has expired. Please sign in again.',
          category: ErrorCategory.firebase,
        );
      case 'aborted':
        return const AppError(
          title: 'Operation Cancelled',
          message: 'The operation was cancelled. Please try again.',
          category: ErrorCategory.firebase,
          canRetry: true,
        );
      case 'already-exists':
        return const AppError(
          title: 'Already Exists',
          message: 'This resource already exists.',
          category: ErrorCategory.firebase,
        );
      case 'failed-precondition':
        return const AppError(
          title: 'Operation Failed',
          message: 'The operation could not be completed. Please try again.',
          category: ErrorCategory.firebase,
          canRetry: true,
        );
      case 'data-loss':
        return const AppError(
          title: 'Data Error',
          message: 'An unexpected data error occurred.',
          category: ErrorCategory.firebase,
          canRetry: true,
        );
      default:
        return null;
    }
  }

  static void report(dynamic error, StackTrace? stackTrace) {
    FirebaseCrashlytics.instance.recordError(
      error,
      stackTrace,
      reason: 'Unhandled error',
    );
  }
}
