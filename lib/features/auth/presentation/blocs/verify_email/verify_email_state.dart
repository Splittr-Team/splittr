part of 'verify_email_bloc.dart';

@freezed
sealed class VerifyEmailState extends BaseState with _$VerifyEmailState {
  const VerifyEmailState._();

  const factory VerifyEmailState.initial({
    required VerifyEmailStateStore store,
  }) = Initial;

  const factory VerifyEmailState.onLoadingStateChange({
    required VerifyEmailStateStore store,
  }) = OnLoadingStateChange;

  const factory VerifyEmailState.onVerificationEmailSent({
    required VerifyEmailStateStore store,
  }) = OnVerificationEmailSent;

  const factory VerifyEmailState.onFailure({
    required VerifyEmailStateStore store,
    required Failure failure,
  }) = OnFailure;

  @override
  VerifyEmailState getLoadingState({required bool loading}) {
    return VerifyEmailState.onLoadingStateChange(
      store: store.copyWith(loading: loading),
    );
  }

  @override
  VerifyEmailState getFailureState({required Failure failure}) {
    return VerifyEmailState.onFailure(
      store: store.copyWith(loading: false),
      failure: failure,
    );
  }
}

@freezed
class VerifyEmailStateStore with _$VerifyEmailStateStore {
  const VerifyEmailStateStore({
    this.loading = false,
    this.email = '',
  });

  @override
  final bool loading;
  @override
  final String email;
}
