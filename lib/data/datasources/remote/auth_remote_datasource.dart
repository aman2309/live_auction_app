import 'package:firebase_auth/firebase_auth.dart' show User;
import '../../models/user_model.dart';

abstract class AuthRemoteDataSource {
  User? get currentUser;
  bool get isEmailVerified;
  Stream<User?> get authStateChanges;
  Future<User> signIn({required String email, required String password});
  Future<User> signUp({required String email, required String password});
  Future<void> signOut();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> sendEmailVerification();
  Future<void> reloadUser();
  Future<UserModel?> getCurrentUserProfile();
  Future<void> saveUserProfile(UserModel user);
}
