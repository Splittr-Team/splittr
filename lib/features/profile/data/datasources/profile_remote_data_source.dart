import 'dart:io';

import 'package:splittr/features/profile/data/models/profile_model.dart';
import 'package:splittr/features/profile/data/models/profile_settings_model.dart';
import 'package:splittr/features/profile/data/models/update_profile_settings_payload.dart';
import 'package:splittr/features/profile/data/models/update_user_payload.dart';

abstract interface class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();

  Future<ProfileModel> updateProfile(UpdateUserPayload payload);

  Future<ProfileModel> uploadAvatar(File file);

  Future<ProfileSettingsModel> getProfileSettings();

  Future<ProfileSettingsModel> updateProfileSettings(
    UpdateProfileSettingsPayload payload,
  );
}
