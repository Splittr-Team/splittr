part of 'profile_bloc.dart';

@freezed
sealed class ProfileState extends BaseState with _$ProfileState {
  const ProfileState._();

  const factory ProfileState.initial({required ProfileStateStore store}) =
      Initial;

  const factory ProfileState.changeLoaderState({
    required ProfileStateStore store,
  }) = ChangeLoaderState;

  const factory ProfileState.onFailure({
    required ProfileStateStore store,
    required Failure failure,
  }) = OnFailure;

  const factory ProfileState.onProfileDataLoaded({
    required ProfileStateStore store,
  }) = OnProfileDataLoaded;

  const factory ProfileState.onProfileUpdated({
    required ProfileStateStore store,
  }) = OnProfileUpdated;

  const factory ProfileState.onFormChanged({
    required ProfileStateStore store,
  }) = OnFormChanged;

  const factory ProfileState.onAccountDeleted({
    required ProfileStateStore store,
  }) = OnAccountDeleted;

  const factory ProfileState.onDeleteAccountFailure({
    required ProfileStateStore store,
    required Failure failure,
  }) = OnDeleteAccountFailure;

  @override
  BaseState getFailureState({required Failure failure}) =>
      ProfileState.onFailure(
        store: store.copyWith(loading: false),
        failure: failure,
      );

  @override
  BaseState getLoadingState({required bool loading}) =>
      ProfileState.changeLoaderState(store: store.copyWith(loading: loading));
}

@freezed
class ProfileFormData with _$ProfileFormData {
  const ProfileFormData({
    required this.name,
    required this.currency,
  });

  factory ProfileFormData.fromProfile(Profile? profile) => ProfileFormData(
    name: profile?.name ?? '',
    currency: profile?.defaultCurrency ?? 'INR',
  );

  @override
  final String name;
  @override
  final String currency;

  bool get isValid => name.trim().isNotEmpty && currency.trim().isNotEmpty;

  bool hasChanges(Profile? profile) =>
      name.trim() != (profile?.name ?? '') ||
      currency.trim() != (profile?.defaultCurrency ?? 'INR');
}

@freezed
class ProfileStateStore with _$ProfileStateStore {
  const ProfileStateStore({
    this.loading = false,
    this.profile,
    this.form,
  });

  @override
  final bool loading;
  @override
  final Profile? profile;
  @override
  final ProfileFormData? form;

  bool get isEditMode => form != null;

  bool get canSave =>
      !loading && form != null && form!.isValid && form!.hasChanges(profile);
}
