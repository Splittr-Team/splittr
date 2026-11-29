import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:splittr/features/profile/data/datasources/profile_api_client.dart';
import 'package:splittr/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:splittr/features/profile/data/models/profile_model.dart';
import 'package:splittr/features/profile/data/models/profile_settings_model.dart';
import 'package:splittr/features/profile/data/models/update_profile_settings_payload.dart';
import 'package:splittr/features/profile/data/models/update_user_payload.dart';

@LazySingleton(as: ProfileRemoteDataSource)
final class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._apiClient);

  final ProfileApiClient _apiClient;

  @override
  Future<ProfileModel> getProfile() => _apiClient.getProfile();

  @override
  Future<ProfileModel> updateProfile(UpdateUserPayload payload) =>
      _apiClient.updateProfile(payload);

  @override
  Future<ProfileModel> uploadAvatar(File file) => _apiClient.uploadAvatar(file);

  @override
  Future<ProfileSettingsModel> getProfileSettings() =>
      _apiClient.getProfileSettings();

  @override
  Future<ProfileSettingsModel> updateProfileSettings(
    UpdateProfileSettingsPayload payload,
  ) => _apiClient.updateProfileSettings(payload);
}
