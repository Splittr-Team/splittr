import 'dart:io';

import 'package:splittr/features/profile/data/models/profile_model.dart';
import 'package:splittr/features/profile/data/models/profile_settings_model.dart';

abstract interface class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();

  Future<ProfileModel> updateProfile({
    String? name,
    String? defaultCurrency,
  });

  Future<ProfileModel> uploadAvatar(File file);

  Future<ProfileSettingsModel> getProfileSettings();

  Future<ProfileSettingsModel> updateProfileSettings({
    bool? autoAcceptFriendRequests,
  });
}
