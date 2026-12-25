import 'dart:async';
import 'dart:io';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:sky_bloc/sky_bloc.dart';
import 'package:splittr/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:splittr/features/profile/domain/entities/profile.dart';
import 'package:splittr/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:splittr/features/profile/domain/usecases/update_avatar_usecase.dart';
import 'package:splittr/features/profile/domain/usecases/update_profile_usecase.dart';

part 'profile_bloc.freezed.dart';
part 'profile_event.dart';
part 'profile_state.dart';

@injectable
final class ProfileBloc extends BaseBloc<ProfileEvent, ProfileState, NoParams> {
  ProfileBloc(
    this._getProfileUseCase,
    this._updateProfileUseCase,
    this._updateAvatarUseCase,
    this._deleteAccountUseCase,
  ) : super(const ProfileState.initial(store: ProfileStateStore()));

  final GetProfileUseCase _getProfileUseCase;
  final UpdateProfileUseCase _updateProfileUseCase;
  final UpdateAvatarUseCase _updateAvatarUseCase;
  final DeleteAccountUseCase _deleteAccountUseCase;

  @override
  void handleEvents() {
    on<_Started>(_onStarted);
    on<_EditModeToggled>(_onEditModeToggled);
    on<_NameChanged>(_onNameChanged);
    on<_CurrencyChanged>(_onCurrencyChanged);
    on<_UpdateProfile>(_onUpdateProfile);
    on<_UpdateAvatar>(_onUpdateAvatar);
    on<_DeleteAccount>(_onDeleteAccount);
  }

  FutureOr<void> _onStarted(
    _Started event,
    Emitter<ProfileState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final profileResult = await _getProfileUseCase.call(noParams);

    profileResult.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (profile) => emit(
        ProfileState.onProfileDataLoaded(
          store: state.store.copyWith(
            loading: false,
            profile: profile,
          ),
        ),
      ),
    );
  }

  void _onEditModeToggled(
    _EditModeToggled event,
    Emitter<ProfileState> emit,
  ) {
    final enteringEdit = !state.store.isEditMode;
    emit(
      ProfileState.onProfileDataLoaded(
        store: state.store.copyWith(
          form: enteringEdit
              ? ProfileFormData.fromProfile(state.store.profile)
              : null,
        ),
      ),
    );
  }

  void _onNameChanged(
    _NameChanged event,
    Emitter<ProfileState> emit,
  ) {
    final form = state.store.form;
    if (form == null) return;

    emit(
      ProfileState.onFormChanged(
        store: state.store.copyWith(
          form: form.copyWith(name: event.name),
        ),
      ),
    );
  }

  void _onCurrencyChanged(
    _CurrencyChanged event,
    Emitter<ProfileState> emit,
  ) {
    final form = state.store.form;
    if (form == null) return;

    emit(
      ProfileState.onFormChanged(
        store: state.store.copyWith(
          form: form.copyWith(currency: event.currency),
        ),
      ),
    );
  }

  FutureOr<void> _onUpdateProfile(
    _UpdateProfile event,
    Emitter<ProfileState> emit,
  ) async {
    final form = state.store.form;
    if (form == null || !state.store.canSave) return;

    changeLoadingState(emit: emit, loading: true);

    final result = await _updateProfileUseCase.call(
      UpdateProfileParams(
        name: form.name.trim(),
        defaultCurrency: form.currency.trim(),
      ),
    );

    result.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (profile) => emit(
        ProfileState.onProfileUpdated(
          store: state.store.copyWith(
            loading: false,
            form: null,
            profile: profile,
          ),
        ),
      ),
    );
  }

  FutureOr<void> _onUpdateAvatar(
    _UpdateAvatar event,
    Emitter<ProfileState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _updateAvatarUseCase.call(
      UpdateAvatarParams(file: event.file),
    );

    result.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (profile) => emit(
        ProfileState.onProfileUpdated(
          store: state.store.copyWith(
            loading: false,
            profile: profile,
          ),
        ),
      ),
    );
  }

  @override
  void started(NoParams params) {
    add(const ProfileEvent.started());
  }

  void editModeToggled() {
    add(const ProfileEvent.editModeToggled());
  }

  void nameChanged(String name) {
    add(ProfileEvent.nameChanged(name));
  }

  void currencyChanged(String currency) {
    add(ProfileEvent.currencyChanged(currency));
  }

  void updateProfile() {
    add(const ProfileEvent.updateProfile());
  }

  FutureOr<void> _onDeleteAccount(
    _DeleteAccount event,
    Emitter<ProfileState> emit,
  ) async {
    changeLoadingState(emit: emit, loading: true);

    final result = await _deleteAccountUseCase.call(noParams);

    result.fold(
      (failure) => handleFailure(emit: emit, failure: failure),
      (_) => changeLoadingState(emit: emit, loading: false),
    );
  }

  void updateAvatar(File file) {
    add(ProfileEvent.updateAvatar(file));
  }

  void deleteAccount() {
    add(const ProfileEvent.deleteAccount());
  }
}
