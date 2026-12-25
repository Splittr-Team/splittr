import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:sky_bloc/sky_bloc.dart';
import 'package:splittr/features/auth/domain/entities/auth_session.dart';
import 'package:splittr/features/auth/domain/repositories/auth_repository.dart';
import 'package:splittr/features/auth/domain/usecases/check_email_verified_usecase.dart';
import 'package:splittr/features/auth/domain/usecases/logout_usecase.dart';
import 'package:splittr/features/auth/domain/usecases/send_email_verification_usecase.dart';

part 'verify_email_bloc.freezed.dart';
part 'verify_email_event.dart';
part 'verify_email_state.dart';

@injectable
final class VerifyEmailBloc
    extends BaseBloc<VerifyEmailEvent, VerifyEmailState, NoParams> {
  VerifyEmailBloc(
    this._authRepository,
    this._checkEmailVerifiedUseCase,
    this._sendEmailVerificationUseCase,
    this._logoutUseCase,
  ) : super(const VerifyEmailState.initial(store: VerifyEmailStateStore()));

  final AuthRepository _authRepository;
  final CheckEmailVerifiedUseCase _checkEmailVerifiedUseCase;
  final SendEmailVerificationUseCase _sendEmailVerificationUseCase;
  final LogoutUseCase _logoutUseCase;

  @override
  void handleEvents() {
    on<_Started>(_onStarted);
    on<_CheckVerifiedClicked>(_onCheckVerifiedClicked);
    on<_ResendEmailClicked>(_onResendEmailClicked);
    on<_LogoutClicked>(_onLogoutClicked);
  }

  void _onStarted(
    _Started event,
    Emitter<VerifyEmailState> emit,
  ) {
    final email = switch (_authRepository.currentSession) {
      AuthSessionEmailUnverified(:final email) => email,
      _ => '',
    };
    emit(
      VerifyEmailState.initial(
        store: state.store.copyWith(email: email),
      ),
    );
  }

  FutureOr<void> _onCheckVerifiedClicked(
    _CheckVerifiedClicked event,
    Emitter<VerifyEmailState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _checkEmailVerifiedUseCase.call(noParams);

    result.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (_) => changeLoadingState(emit: emit, loading: false),
    );
  }

  FutureOr<void> _onResendEmailClicked(
    _ResendEmailClicked event,
    Emitter<VerifyEmailState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _sendEmailVerificationUseCase.call(noParams);

    result.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (_) => emit(
        VerifyEmailState.onVerificationEmailSent(
          store: state.store.copyWith(loading: false),
        ),
      ),
    );
  }

  FutureOr<void> _onLogoutClicked(
    _LogoutClicked event,
    Emitter<VerifyEmailState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _logoutUseCase.call(noParams);

    result.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (_) => changeLoadingState(emit: emit, loading: false),
    );
  }

  @override
  void started(NoParams params) {
    add(const VerifyEmailEvent.started());
  }

  void checkVerifiedClicked() {
    add(const VerifyEmailEvent.checkVerifiedClicked());
  }

  void resendEmailClicked() {
    add(const VerifyEmailEvent.resendEmailClicked());
  }

  void logoutClicked() {
    add(const VerifyEmailEvent.logoutClicked());
  }
}
