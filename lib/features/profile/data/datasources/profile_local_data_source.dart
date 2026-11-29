import 'package:splittr/features/profile/data/models/profile_isar_model.dart';
import 'package:splittr/features/profile/data/models/profile_settings_isar_model.dart';

abstract interface class ProfileLocalDataSource {
  Future<ProfileIsarModel?> getProfile();

  Future<void> saveProfile(ProfileIsarModel profile);

  Future<void> deleteProfile();

  Future<ProfileSettingsIsarModel?> getProfileSettings();

  Future<void> saveProfileSettings(ProfileSettingsIsarModel settings);

  Future<void> deleteProfileSettings();
}
