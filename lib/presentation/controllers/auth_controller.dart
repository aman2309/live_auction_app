import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth/sign_in_usecase.dart';
import '../../domain/usecases/auth/sign_up_usecase.dart';
import '../../domain/usecases/auth/sign_out_usecase.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/auth/send_email_verification_usecase.dart';
import '../../domain/usecases/auth/check_email_verified_usecase.dart';
import '../../domain/usecases/auth/send_password_reset_usecase.dart';
import '../../domain/usecases/user/sync_user_profile_usecase.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/firebase_services/messaging_service.dart';
import '../../core/firebase_services/firestore_service.dart';
import '../../core/firebase_services/analytics_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/firestore_constants.dart';
import '../../core/di/di_container.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, emailVerification, error }

class AuthState {
  final AuthStatus status;
  final UserEntity? user;
  final String? errorMessage;
  final String? successMessage;
  final bool isResending;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.successMessage,
    this.isResending = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    String? errorMessage,
    String? successMessage,
    bool? isResending,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      isResending: isResending ?? this.isResending,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
  bool get isUnauthenticated => status == AuthStatus.unauthenticated;
  bool get needsEmailVerification =>
      status == AuthStatus.emailVerification;
}

class AuthController extends StateNotifier<AuthState> {
  final SignInUseCase _signInUseCase;
  final SignUpUseCase _signUpUseCase;
  final SignOutUseCase _signOutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final SendEmailVerificationUseCase _sendEmailVerificationUseCase;
  final CheckEmailVerifiedUseCase _checkEmailVerifiedUseCase;
  final SendPasswordResetUseCase _sendPasswordResetUseCase;
  final SyncUserProfileUseCase _syncUserProfileUseCase;
  final AuthRepository _authRepository;
  final MessagingService _messagingService;
  final AnalyticsService _analyticsService;
  StreamSubscription<UserEntity?>? _authSubscription;
  Timer? _emailVerificationTimer;

  AuthController({
    required SignInUseCase signInUseCase,
    required SignUpUseCase signUpUseCase,
    required SignOutUseCase signOutUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required SendEmailVerificationUseCase sendEmailVerificationUseCase,
    required CheckEmailVerifiedUseCase checkEmailVerifiedUseCase,
    required SendPasswordResetUseCase sendPasswordResetUseCase,
    required SyncUserProfileUseCase syncUserProfileUseCase,
    required AuthRepository authRepository,
    required MessagingService messagingService,
    required AnalyticsService analyticsService,
  })  : _signInUseCase = signInUseCase,
        _signUpUseCase = signUpUseCase,
        _signOutUseCase = signOutUseCase,
        _getCurrentUserUseCase = getCurrentUserUseCase,
        _sendEmailVerificationUseCase = sendEmailVerificationUseCase,
        _checkEmailVerifiedUseCase = checkEmailVerifiedUseCase,
        _sendPasswordResetUseCase = sendPasswordResetUseCase,
        _syncUserProfileUseCase = syncUserProfileUseCase,
        _authRepository = authRepository,
        _messagingService = messagingService,
        _analyticsService = analyticsService,
        super(const AuthState()) {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _authSubscription = _authRepository.authStateChanges.listen((user) {
      if (user == null) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          clearError: true,
          clearSuccess: true,
        );
      } else if (!user.emailVerified) {
        state = state.copyWith(
          status: AuthStatus.emailVerification,
          user: user,
          clearError: true,
          clearSuccess: true,
        );
        _startEmailVerificationPolling();
      } else {
        _emailVerificationTimer?.cancel();
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
          clearSuccess: true,
        );
        _syncAfterAuth(user);
        _analyticsService.setCurrentUserId(user.id);
      }
    });
  }

  Future<void> _syncAfterAuth(UserEntity user) async {
    final result = await _syncUserProfileUseCase(
      SyncUserProfileParams(
        uid: user.id,
        email: user.email,
        displayName: user.displayName,
        photoURL: user.photoURL,
        emailVerified: user.emailVerified,
      ),
    );
    result.fold(
      (_) {},
      (syncedUser) {
        state = state.copyWith(user: syncedUser);
      },
    );
    _messagingService.saveTokenToFirestore(user.id);
  }

  void _startEmailVerificationPolling() {
    _emailVerificationTimer?.cancel();
    _emailVerificationTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => checkEmailVerified(),
    );
  }

  Stream<UserEntity?> get authStateChanges => _authRepository.authStateChanges;

  UserEntity? get currentUser => state.user;

  bool get isAuthenticated => state.isAuthenticated;

  bool get needsEmailVerification => state.needsEmailVerification;

  Future<void> checkInitialAuth() async {
    state = state.copyWith(status: AuthStatus.loading);
    final result = await _getCurrentUserUseCase();
    result.fold(
      (failure) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      },
      (user) {
        if (user == null) {
          state = state.copyWith(status: AuthStatus.unauthenticated);
        } else if (!user.emailVerified) {
          state = state.copyWith(
            status: AuthStatus.emailVerification,
            user: user,
          );
          _startEmailVerificationPolling();
        } else {
          state = state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
          );
          _syncAfterAuth(user);
        }
      },
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    final result = await _signInUseCase(
      SignInParams(email: email, password: password),
    );
    result.fold(
      (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
      },
      (user) {
        if (!user.emailVerified) {
          state = state.copyWith(
            status: AuthStatus.emailVerification,
            user: user,
          );
          _startEmailVerificationPolling();
        } else {
          state = state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
          );
          _syncAfterAuth(user);
          _analyticsService.logLogin(method: 'email');
          _analyticsService.setCurrentUserId(user.id);
        }
      },
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    final result = await _signUpUseCase(
      SignUpParams(
        email: email,
        password: password,
        displayName: displayName,
      ),
    );
    result.fold(
      (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
      },
      (user) {
        state = state.copyWith(
          status: AuthStatus.emailVerification,
          user: user,
          successMessage: 'Account created! Please verify your email.',
        );
        _startEmailVerificationPolling();
        _analyticsService.logSignUp(method: 'email');
        _analyticsService.setCurrentUserId(user.id);
      },
    );
  }

  Future<void> signOut() async {
    _emailVerificationTimer?.cancel();
    final userId = state.user?.id;
    if (userId != null) {
      await _deleteFcmToken(userId);
    }
    final result = await _signOutUseCase();
    result.fold(
      (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
      },
      (_) {
        _analyticsService.setCurrentUserId(null);
        state = const AuthState(status: AuthStatus.unauthenticated);
      },
    );
  }

  Future<void> _deleteFcmToken(String userId) async {
    try {
      final token = await _messagingService.getToken();
      if (token != null) {
        final firestoreService = sl<FirestoreService>();
        await firestoreService.updateDocument(
          collection: FirestoreConstants.usersCollection,
          docId: userId,
          data: {FirestoreConstants.fcmTokenField: FieldValue.delete()},
        );
      }
    } catch (_) {}
  }

  Future<void> sendEmailVerification() async {
    state = state.copyWith(isResending: true, clearError: true);
    final result = await _sendEmailVerificationUseCase();
    result.fold(
      (failure) {
        state = state.copyWith(
          isResending: false,
          errorMessage: failure.message,
        );
      },
      (_) {
        state = state.copyWith(
          isResending: false,
          successMessage: 'Verification email sent! Check your inbox.',
        );
      },
    );
  }

  Future<void> checkEmailVerified() async {
    final result = await _checkEmailVerifiedUseCase();
    result.fold(
      (failure) {},
      (verified) {
        if (verified) {
          _emailVerificationTimer?.cancel();
          final user = state.user;
          if (user != null) {
            state = state.copyWith(
              status: AuthStatus.authenticated,
              user: user.copyWith(emailVerified: true),
              successMessage: 'Email verified successfully!',
            );
            _syncAfterAuth(user.copyWith(emailVerified: true));
          }
        }
      },
    );
  }

  Future<void> sendPasswordReset(String email) async {
    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    final result = await _sendPasswordResetUseCase(
      SendPasswordResetParams(email: email),
    );
    result.fold(
      (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
      },
      (_) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          successMessage: 'Password reset email sent. Check your inbox.',
        );
      },
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearSuccess() {
    state = state.copyWith(clearSuccess: true);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _emailVerificationTimer?.cancel();
    super.dispose();
  }
}
