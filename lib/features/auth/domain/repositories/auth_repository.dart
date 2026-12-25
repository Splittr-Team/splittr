import 'package:sky_architecture/sky_architecture.dart';
import 'package:splittr/features/auth/domain/entities/auth_session.dart';
import 'package:splittr/features/auth/domain/entities/user.dart';

abstract interface class AuthRepository {
  Stream<AuthSession> get watchAuthSession;

  AuthSession get currentSession;

  FutureEitherFailure<User> loginWithEmail({
    required String email,
    required String password,
  });

  FutureEitherFailure<User> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  });

  FutureEitherFailure<User> signInWithGoogle();

  FutureEitherFailure<User> checkAuthStatus();

  FutureEitherFailureUnit sendEmailVerification();

  FutureEitherFailure<User> checkEmailVerified();

  FutureEitherFailureUnit logout();

  FutureEitherFailureUnit saveGuestSession();

  FutureEitherFailureUnit deleteAccount();

  Future<void> dispose();
}
