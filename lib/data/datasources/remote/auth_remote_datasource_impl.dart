import 'package:firebase_auth/firebase_auth.dart' show User;
import 'auth_remote_datasource.dart';
import '../../models/user_model.dart';
import '../../../core/firebase_services/auth_service.dart';
import '../../../core/firebase_services/firestore_service.dart';
import '../../../core/constants/firestore_constants.dart';
import '../../../core/errors/exceptions/app_exceptions.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final AuthService authService;
  final FirestoreService firestoreService;

  AuthRemoteDataSourceImpl({
    required this.authService,
    required this.firestoreService,
  });

  @override
  User? get currentUser => authService.currentUser;

  @override
  bool get isEmailVerified => authService.isEmailVerified;

  @override
  Stream<User?> get authStateChanges => authService.authStateChanges;

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user == null) {
        throw const AuthException(message: 'Sign in failed');
      }
      return credential.user!;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<User> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await authService.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user == null) {
        throw const AuthException(message: 'Registration failed');
      }
      return credential.user!;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    await authService.signOut();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await authService.sendPasswordResetEmail(email);
  }

  @override
  Future<void> sendEmailVerification() async {
    await authService.sendEmailVerification();
  }

  @override
  Future<void> reloadUser() async {
    await authService.reloadUser();
  }

  @override
  Future<UserModel?> getCurrentUserProfile() async {
    final user = authService.currentUser;
    if (user == null) return null;

    final doc = await firestoreService.getDocument(
      collection: FirestoreConstants.usersCollection,
      docId: user.uid,
    );

    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  @override
  Future<void> saveUserProfile(UserModel user) async {
    await firestoreService.setDocument(
      collection: FirestoreConstants.usersCollection,
      docId: user.id,
      data: user.toMap(),
    );
  }
}
