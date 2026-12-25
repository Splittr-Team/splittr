import 'package:splittr/features/auth/data/models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  bool get hasCurrentUser;

  bool get isAnonymousUser;

  bool get isPasswordEmailUnverified;

  String? get currentUserEmail;

  Future<UserModel> loginWithEmail({
    required String email,
    required String password,
  });

  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  });

  Future<UserModel> signInWithGoogle();

  Future<UserModel> checkAuthStatus();

  Future<void> sendEmailVerification();

  Future<UserModel> reloadAndVerifyEmail();

  Future<UserModel> signInAnonymously();

  Future<void> logout();

  Future<void> deleteAccount();
}
