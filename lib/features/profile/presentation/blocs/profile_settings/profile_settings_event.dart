part of 'profile_settings_bloc.dart';

@freezed
class ProfileSettingsEvent extends BaseEvent with _$ProfileSettingsEvent {
  const ProfileSettingsEvent._();

  const factory ProfileSettingsEvent.started() = _Started;

  const factory ProfileSettingsEvent.updateSettings({
    bool? autoAcceptFriendRequests,
  }) = _UpdateSettings;
}
