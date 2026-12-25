import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:sky_network/sky_network.dart';
import 'package:splittr/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:splittr/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:splittr/features/auth/data/mappers/user.dart';
import 'package:splittr/features/auth/domain/entities/auth_error_codes.dart';
import 'package:splittr/features/auth/domain/entities/auth_session.dart';
import 'package:splittr/features/auth/domain/entities/user.dart';
import 'package:splittr/features/auth/domain/repositories/auth_repository.dart';

const _userNotFoundFailure = ServerFailure(
  message: 'User not found',
  code: AuthErrorCodes.userNotFound,
);

const _emailNotVerifiedFailure = ServerFailure(
  message: 'Please verify your email before continuing.',
  code: AuthErrorCodes.emailNotVerified,
);

@LazySingleton(as: AuthRepository)
final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._authRemoteDataSource,
    this._authLocalDataSource,
    this._apiCallHandler,
  );

  final AuthRemoteDataSource _authRemoteDataSource;
  final AuthLocalDataSource _authLocalDataSource;
  final ApiCallHandler _apiCallHandler;

  final StreamController<AuthSession> _authSessionStreamController =
      StreamController<AuthSession>.broadcast();

  AuthSession _currentSession = const AuthSession.loading();

  @override
  Stream<AuthSession> get watchAuthSession =>
      _authSessionStreamController.stream;

  @override
  AuthSession get currentSession => _currentSession;

  void _emit(AuthSession session) {
    _currentSession = session;
    _authSessionStreamController.add(session);
  }

  @override
  FutureEitherFailure<User> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final result = await _apiCallHandler.handle(
      () => _authRemoteDataSource.loginWithEmail(
        email: email,
        password: password,
      ),
    );
    return result.fold(
      (failure) {
        if (failure.code == AuthErrorCodes.emailNotVerified) {
          _emit(AuthSession.emailUnverified(email: email));
        }
        return Left(failure);
      },
      (userModel) async {
        await _authLocalDataSource.saveUser(userModel.toIsar());
        final domainUser = userModel.toDomain();
        _emit(AuthSession.authenticated(user: domainUser));
        return Right(domainUser);
      },
    );
  }

  @override
  FutureEitherFailure<User> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    final result = await _apiCallHandler.handle(
      () => _authRemoteDataSource.signUpWithEmail(
        email: email,
        password: password,
        name: name,
      ),
    );
    return result.fold(
      Left.new,
      (userModel) {
        final domainUser = userModel.toDomain();
        _emit(AuthSession.emailUnverified(email: email));
        return Right(domainUser);
      },
    );
  }

  @override
  FutureEitherFailure<User> signInWithGoogle() async {
    final result = await _apiCallHandler.handle(
      _authRemoteDataSource.signInWithGoogle,
    );
    return result.fold(
      Left.new,
      (userModel) async {
        await _authLocalDataSource.saveUser(userModel.toIsar());
        final domainUser = userModel.toDomain();
        _emit(AuthSession.authenticated(user: domainUser));
        return Right(domainUser);
      },
    );
  }

  @override
  FutureEitherFailure<User> checkAuthStatus() async {
    if (!_authRemoteDataSource.hasCurrentUser) {
      _emit(const AuthSession.unauthenticated());
      return const Left(_userNotFoundFailure);
    }

    if (_authRemoteDataSource.isAnonymousUser) {
      _emit(const AuthSession.guest());
      return const Right(User.guest);
    }

    if (_authRemoteDataSource.isPasswordEmailUnverified) {
      final email = _authRemoteDataSource.currentUserEmail ?? '';
      _emit(AuthSession.emailUnverified(email: email));
      return const Left(_emailNotVerifiedFailure);
    }

    final cachedUser = await _authLocalDataSource.getUser();
    if (cachedUser != null) {
      _emit(AuthSession.authenticated(user: cachedUser.toDomain()));
    }

    final result = await _apiCallHandler.handle(
      _authRemoteDataSource.checkAuthStatus,
    );

    return result.fold(
      (failure) {
        if (cachedUser != null && _authRemoteDataSource.hasCurrentUser) {
          return Right(cachedUser.toDomain());
        }
        _emit(const AuthSession.unauthenticated());
        return Left(failure);
      },
      (userModel) async {
        await _authLocalDataSource.saveUser(userModel.toIsar());
        final domainUser = userModel.toDomain();
        _emit(AuthSession.authenticated(user: domainUser));
        return Right(domainUser);
      },
    );
  }

  @override
  FutureEitherFailureUnit sendEmailVerification() async {
    final result = await _apiCallHandler.handle(
      _authRemoteDataSource.sendEmailVerification,
    );
    return result.map((_) => unit);
  }

  @override
  FutureEitherFailure<User> checkEmailVerified() async {
    final result = await _apiCallHandler.handle(
      _authRemoteDataSource.reloadAndVerifyEmail,
    );
    return result.fold(
      Left.new,
      (userModel) async {
        await _authLocalDataSource.saveUser(userModel.toIsar());
        final domainUser = userModel.toDomain();
        _emit(AuthSession.authenticated(user: domainUser));
        return Right(domainUser);
      },
    );
  }

  @override
  FutureEitherFailureUnit logout() async {
    try {
      await _authRemoteDataSource.logout();
      await _authLocalDataSource.clearAll();
      _emit(const AuthSession.unauthenticated());
      return const Right(unit);
    } on Exception catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  FutureEitherFailureUnit saveGuestSession() async {
    final result = await _apiCallHandler.handle(
      _authRemoteDataSource.signInAnonymously,
    );
    return result.map((_) {
      _emit(const AuthSession.guest());
      return unit;
    });
  }

  @override
  FutureEitherFailureUnit deleteAccount() async {
    final result = await _apiCallHandler.handle(
      _authRemoteDataSource.deleteAccount,
    );
    return result.fold(
      Left.new,
      (_) async {
        await _authLocalDataSource.clearAll();
        _emit(const AuthSession.unauthenticated());
        return const Right(unit);
      },
    );
  }

  @disposeMethod
  @override
  Future<void> dispose() async {
    await _authSessionStreamController.close();
  }
}
