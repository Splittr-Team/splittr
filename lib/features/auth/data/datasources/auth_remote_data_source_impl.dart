import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:sky_network/sky_network.dart';
import 'package:splittr/features/auth/data/datasources/auth_api_client.dart';
import 'package:splittr/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:splittr/features/auth/data/models/create_user_payload.dart';
import 'package:splittr/features/auth/data/models/user_model.dart';
import 'package:splittr/features/auth/domain/entities/auth_error_codes.dart';
import 'package:splittr/utils/extensions/firebase_extensions.dart';
import 'package:splittr/utils/extensions/google_sign_in_extensions.dart';

@LazySingleton(as: AuthRemoteDataSource)
final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(
    this._firebaseAuth,
    this._authApiClient,
    this._googleSignIn,
  );

  final FirebaseAuth _firebaseAuth;
  final AuthApiClient _authApiClient;
  final GoogleSignIn _googleSignIn;

  Future<void>? _googleInitFuture;

  Future<void> _ensureGoogleInitialized() =>
      _googleInitFuture ??= _googleSignIn.initialize();

  @override
  bool get hasCurrentUser => _firebaseAuth.currentUser != null;

  @override
  bool get isAnonymousUser => _firebaseAuth.currentUser?.isAnonymous ?? false;

  @override
  bool get isPasswordEmailUnverified {
    final user = _firebaseAuth.currentUser;
    if (user == null || user.isAnonymous || user.emailVerified) return false;
    return user.providerData.any((info) => info.providerId == 'password');
  }

  @override
  String? get currentUserEmail => _firebaseAuth.currentUser?.email;

  @override
  Future<UserModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw const ServerException(
          message: 'User not found',
          code: AuthErrorCodes.userNotFound,
        );
      }

      if (!user.emailVerified) {
        throw const ServerException(
          message: 'Please verify your email before logging in.',
          code: AuthErrorCodes.emailNotVerified,
        );
      }

      return await _authApiClient.getMe();
    } on FirebaseException catch (e) {
      throw e.toServerException();
    }
  }

  @override
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      final UserCredential credential;
      if (currentUser != null && currentUser.isAnonymous) {
        final emailCredential = EmailAuthProvider.credential(
          email: email,
          password: password,
        );
        credential = await currentUser.linkWithCredential(emailCredential);
      } else {
        credential = await _firebaseAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      final createdUser = await _authApiClient.createUser(
        CreateUserPayload(name: name, email: email),
      );

      await credential.user?.sendEmailVerification();

      return createdUser;
    } on FirebaseException catch (e) {
      throw e.toServerException();
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      final googleAccount = await _googleSignIn.authenticate();
      final idToken = googleAccount.authentication.idToken;

      final oauthCredential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      UserCredential credential;
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser != null && currentUser.isAnonymous) {
        try {
          credential = await currentUser.linkWithCredential(oauthCredential);
        } on FirebaseAuthException catch (e) {
          if (e.code == AuthErrorCodes.credentialAlreadyInUse) {
            credential = await _firebaseAuth.signInWithCredential(
              oauthCredential,
            );
          } else {
            rethrow;
          }
        }
      } else {
        credential = await _firebaseAuth.signInWithCredential(oauthCredential);
      }

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const ServerException(
          message: 'Google sign-in failed.',
          code: AuthErrorCodes.userNotFound,
        );
      }

      return await _getOrCreateBackendUser(firebaseUser);
    } on GoogleSignInException catch (e) {
      throw e.toServerException();
    } on FirebaseException catch (e) {
      throw e.toServerException();
    }
  }

  Future<UserModel> _getOrCreateBackendUser(User firebaseUser) async {
    try {
      return await _authApiClient.getMe();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return _authApiClient.createUser(
          CreateUserPayload(
            name: firebaseUser.displayName ?? 'User',
            email: firebaseUser.email ?? '',
          ),
        );
      }
      rethrow;
    }
  }

  @override
  Future<UserModel> checkAuthStatus() async {
    try {
      final user = _firebaseAuth.currentUser;

      if (user == null) {
        throw const ServerException(
          message: 'User not found',
          code: AuthErrorCodes.userNotFound,
        );
      }
      return await _authApiClient.getMe();
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const ServerException(
          message: 'User not found',
          code: AuthErrorCodes.userNotFound,
        );
      }
      await user.sendEmailVerification();
    } on FirebaseException catch (e) {
      throw e.toServerException();
    }
  }

  @override
  Future<UserModel> reloadAndVerifyEmail() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const ServerException(
          message: 'User not found',
          code: AuthErrorCodes.userNotFound,
        );
      }

      await user.reload();
      final refreshedUser = _firebaseAuth.currentUser;
      if (refreshedUser == null) {
        throw const ServerException(
          message: 'User not found',
          code: AuthErrorCodes.userNotFound,
        );
      }

      await refreshedUser.getIdToken(true);

      if (!refreshedUser.emailVerified) {
        throw const ServerException(
          message: 'Email is not verified yet. Please check your inbox.',
          code: AuthErrorCodes.emailNotVerified,
        );
      }

      return await _getOrCreateBackendUser(refreshedUser);
    } on FirebaseException catch (e) {
      throw e.toServerException();
    }
  }

  @override
  Future<UserModel> signInAnonymously() async {
    try {
      final credential = await _firebaseAuth.signInAnonymously();
      final user = credential.user;
      if (user == null) {
        throw const ServerException(
          message: 'Anonymous sign-in failed.',
          code: AuthErrorCodes.userNotFound,
        );
      }
      return UserModel(
        id: user.uid,
        name: 'Guest',
      );
    } on FirebaseException catch (e) {
      throw e.toServerException();
    }
  }

  @override
  Future<void> logout() async {
    try {
      if (_googleInitFuture != null) {
        await Future.wait([
          _googleSignIn.signOut(),
          _firebaseAuth.signOut(),
        ]);
      } else {
        await _firebaseAuth.signOut();
      }
    } on FirebaseException catch (e) {
      throw e.toServerException();
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await _authApiClient.deleteMe();
      await logout();
    } on FirebaseException catch (e) {
      throw e.toServerException();
    }
  }
}
