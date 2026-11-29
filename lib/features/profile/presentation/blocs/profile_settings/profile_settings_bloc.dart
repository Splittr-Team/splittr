import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:sky_bloc/sky_bloc.dart';
import 'package:splittr/features/profile/domain/entities/profile_settings.dart';
import 'package:splittr/features/profile/domain/usecases/get_profile_settings_usecase.dart';
import 'package:splittr/features/profile/domain/usecases/update_profile_settings_usecase.dart';

part 'profile_settings_bloc.freezed.dart';
part 'profile_settings_event.dart';
part 'profile_settings_state.dart';

@injectable
final class ProfileSettingsBloc
    extends BaseBloc<ProfileSettingsEvent, ProfileSettingsState, NoParams> {
  ProfileSettingsBloc(
    this._getProfileSettingsUseCase,
    this._updateProfileSettingsUseCase,
  ) : super(
        const ProfileSettingsState.initial(
          store: ProfileSettingsStateStore(),
        ),
      );

  final GetProfileSettingsUseCase _getProfileSettingsUseCase;
  final UpdateProfileSettingsUseCase _updateProfileSettingsUseCase;

  @override
  void handleEvents() {
    on<_Started>(_onStarted);
    on<_UpdateSettings>(_onUpdateSettings);
  }

  FutureOr<void> _onStarted(
    _Started event,
    Emitter<ProfileSettingsState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _getProfileSettingsUseCase.call(noParams);

    result.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (settings) => emit(
        ProfileSettingsState.onSettingsLoaded(
          store: state.store.copyWith(loading: false, settings: settings),
        ),
      ),
    );
  }

  FutureOr<void> _onUpdateSettings(
    _UpdateSettings event,
    Emitter<ProfileSettingsState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _updateProfileSettingsUseCase.call(
      UpdateProfileSettingsParams(
        autoAcceptFriendRequests: event.autoAcceptFriendRequests,
      ),
    );

    result.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (settings) => emit(
        ProfileSettingsState.onSettingsUpdated(
          store: state.store.copyWith(loading: false, settings: settings),
        ),
      ),
    );
  }

  @override
  void started(NoParams params) {
    add(const ProfileSettingsEvent.started());
  }

  void updateSettings({bool? autoAcceptFriendRequests}) {
    add(
      ProfileSettingsEvent.updateSettings(
        autoAcceptFriendRequests: autoAcceptFriendRequests,
      ),
    );
  }
}
