import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:sky_bloc/sky_bloc.dart';
import 'package:splittr/features/app_config/domain/stores/app_config_store.dart';
import 'package:splittr/features/app_config/domain/usecases/get_app_config_use_case.dart';
import 'package:splittr/features/auth/domain/entities/auth_session.dart';
import 'package:splittr/features/auth/domain/entities/user.dart';
import 'package:splittr/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:splittr/features/auth/domain/usecases/logout_usecase.dart';
import 'package:splittr/features/auth/domain/usecases/watch_auth_state_usecase.dart';

part 'auth_bloc.freezed.dart';
part 'auth_event.dart';
part 'auth_state.dart';

@injectable
class AuthBloc extends BaseBloc<AuthEvent, AuthState, NoParams> {
  AuthBloc(
    this._checkAuthStatusUseCase,
    this._logoutUseCase,
    this._watchAuthStateUseCase,
    this._getAppConfigUseCase,
    this._appConfigStore,
  ) : super(const AuthState.initial()) {
    _authSessionSubscription = _watchAuthStateUseCase
        .call(noParams)
        .listen(authSessionChanged);
  }

  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final LogoutUseCase _logoutUseCase;
  final WatchAuthStateUseCase _watchAuthStateUseCase;
  final GetAppConfigUseCase _getAppConfigUseCase;
  final AppConfigStore _appConfigStore;

  StreamSubscription<AuthSession>? _authSessionSubscription;

  @override
  void handleEvents() {
    on<_Started>(_onStarted);
    on<_LoggedOut>(_onLoggedOut);
    on<_AuthSessionChanged>(_onAuthSessionChanged);
  }

  FutureOr<void> _onStarted(_Started event, Emitter<AuthState> emit) async {
    final configResult = await _getAppConfigUseCase.call(noParams);
    configResult.fold(
      (_) {},
      (appConfig) => _appConfigStore.config = appConfig,
    );
    await _checkAuthStatusUseCase.call(noParams);
  }

  FutureOr<void> _onLoggedOut(_LoggedOut event, Emitter<AuthState> emit) async {
    await _logoutUseCase.call(noParams);
  }

  void _onAuthSessionChanged(
    _AuthSessionChanged event,
    Emitter<AuthState> emit,
  ) {
    emit(AuthState.onSessionChanged(session: event.session));
  }

  @override
  void started(NoParams params) {
    add(const AuthEvent.started());
  }

  @override
  Future<void> close() async {
    await _authSessionSubscription?.cancel();
    return super.close();
  }

  void loggedOut() {
    add(const AuthEvent.loggedOut());
  }

  void authSessionChanged(AuthSession session) {
    add(AuthEvent.authSessionChanged(session));
  }
}
