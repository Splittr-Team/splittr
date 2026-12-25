part of 'verify_email_bloc.dart';

@freezed
class VerifyEmailEvent extends BaseEvent with _$VerifyEmailEvent {
  const VerifyEmailEvent._();

  const factory VerifyEmailEvent.started() = _Started;

  const factory VerifyEmailEvent.checkVerifiedClicked() = _CheckVerifiedClicked;

  const factory VerifyEmailEvent.resendEmailClicked() = _ResendEmailClicked;

  const factory VerifyEmailEvent.logoutClicked() = _LogoutClicked;
}
