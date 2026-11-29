part of 'profile_settings_bloc.dart';

@freezed
sealed class ProfileSettingsState extends BaseState
    with _$ProfileSettingsState {
  const ProfileSettingsState._();

  const factory ProfileSettingsState.initial({
    required ProfileSettingsStateStore store,
  }) = Initial;

  const factory ProfileSettingsState.changeLoaderState({
    required ProfileSettingsStateStore store,
  }) = ChangeLoaderState;

  const factory ProfileSettingsState.onFailure({
    required ProfileSettingsStateStore store,
    required Failure failure,
  }) = OnFailure;

  const factory ProfileSettingsState.onSettingsLoaded({
    required ProfileSettingsStateStore store,
  }) = OnSettingsLoaded;

  const factory ProfileSettingsState.onSettingsUpdated({
    required ProfileSettingsStateStore store,
  }) = OnSettingsUpdated;

  @override
  BaseState getFailureState({required Failure failure}) =>
      ProfileSettingsState.onFailure(
        store: store.copyWith(loading: false),
        failure: failure,
      );

  @override
  BaseState getLoadingState({required bool loading}) =>
      ProfileSettingsState.changeLoaderState(
        store: store.copyWith(loading: loading),
      );
}

@freezed
class ProfileSettingsStateStore with _$ProfileSettingsStateStore {
  const ProfileSettingsStateStore({
    this.loading = false,
    this.settings,
  });

  @override
  final bool loading;
  @override
  final ProfileSettings? settings;
}
