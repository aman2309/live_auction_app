import '../exceptions/app_exceptions.dart';
import 'failure.dart';

abstract class FailureMapper {
  static Failure fromException(Exception exception) {
    if (exception is AuthException) {
      return AuthFailure(message: exception.message, code: exception.code);
    } else if (exception is ServerException) {
      return ServerFailure(message: exception.message);
    } else if (exception is CacheException) {
      return CacheFailure(message: exception.message);
    } else if (exception is StorageException) {
      return StorageFailure(message: exception.message);
    } else if (exception is ValidationException) {
      return ValidationFailure(message: exception.message);
    } else if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    } else {
      return ServerFailure(message: exception.toString());
    }
  }

  static String firebaseAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters with uppercase, lowercase, and numbers.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check and try again.';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action.';
      case 'email-already-verified':
        return 'Your email is already verified.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}
