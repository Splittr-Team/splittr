import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:sky_bloc/sky_bloc.dart';
import 'package:splittr/features/auth/domain/entities/auth_error_codes.dart';
import 'package:splittr/features/auth/domain/usecases/login_as_guest_usecase.dart';
import 'package:splittr/features/auth/domain/usecases/login_with_email_usecase.dart';
import 'package:splittr/features/auth/domain/usecases/login_with_google_usecase.dart';

part 'login_bloc.freezed.dart';
part 'login_event.dart';
part 'login_state.dart';

@injectable
class LoginBloc extends BaseBloc<LoginEvent, LoginState, NoParams> {
  LoginBloc(
    this._loginWithEmailUseCase,
    this._loginWithGoogleUseCase,
    this._loginAsGuestUseCase,
  ) : super(const LoginState.initial(store: LoginStateStore()));

  final LoginWithEmailUseCase _loginWithEmailUseCase;
  final LoginWithGoogleUseCase _loginWithGoogleUseCase;
  final LoginAsGuestUseCase _loginAsGuestUseCase;

  @override
  void handleEvents() {
    on<_Started>(_onStarted);
    on<_EmailChanged>(_onEmailChanged);
    on<_PasswordChanged>(_onPasswordChanged);
    on<_LoginClicked>(_onLoginClicked);
    on<_GoogleSignInClicked>(_onGoogleSignInClicked);
    on<_GuestLoginClicked>(_onGuestLoginClicked);
  }

  FutureOr<void> _onStarted(_Started event, Emitter<LoginState> emit) {}

  FutureOr<void> _onEmailChanged(
    _EmailChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(
      LoginState.onEmailChange(
        store: state.store.copyWith(emailAddress: EmailAddress(event.email)),
      ),
    );
  }

  FutureOr<void> _onPasswordChanged(
    _PasswordChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(
      LoginState.onPasswordChange(
        store: state.store.copyWith(password: Password(event.password)),
      ),
    );
  }

  FutureOr<void> _onLoginClicked(
    _LoginClicked event,
    Emitter<LoginState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _loginWithEmailUseCase.call(
      LoginWithEmailParams(
        email: state.store.emailAddress?.getOrElse('') ?? '',
        password: state.store.password?.getOrElse('') ?? '',
      ),
    );

    result.fold(
      (failure) {
        if (failure.code == AuthErrorCodes.emailNotVerified) {
          changeLoadingState(emit: emit, loading: false);
          return;
        }
        handleFailure(emit: emit, failure: failure);
      },
      (_) => emit(
        LoginState.onLoginSuccess(
          store: state.store.copyWith(loading: false),
        ),
      ),
    );
  }

  FutureOr<void> _onGoogleSignInClicked(
    _GoogleSignInClicked event,
    Emitter<LoginState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _loginWithGoogleUseCase.call(noParams);

    result.fold(
      (failure) {
        if (failure.code == AuthErrorCodes.signInCancelled) {
          changeLoadingState(emit: emit, loading: false);
          return;
        }
        handleFailure(emit: emit, failure: failure);
      },
      (_) => emit(
        LoginState.onLoginSuccess(
          store: state.store.copyWith(loading: false),
        ),
      ),
    );
  }

  FutureOr<void> _onGuestLoginClicked(
    _GuestLoginClicked event,
    Emitter<LoginState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _loginAsGuestUseCase.call(noParams);

    result.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (_) => emit(
        LoginState.onLoginSuccess(
          store: state.store.copyWith(loading: false),
        ),
      ),
    );
  }

  @override
  void started(NoParams params) {
    add(const LoginEvent.started());
  }

  void emailChanged({required String email}) {
    add(LoginEvent.emailChanged(email: email));
  }

  void passwordChanged({required String password}) {
    add(LoginEvent.passwordChanged(password: password));
  }

  void loginClicked() {
    add(const LoginEvent.loginClicked());
  }

  void googleSignInClicked() {
    add(const LoginEvent.googleSignInClicked());
  }

  void guestLoginClicked() {
    add(const LoginEvent.guestLoginClicked());
  }
}
