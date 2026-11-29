import 'package:injectable/injectable.dart';
import 'package:sky_storage_isar/sky_storage_isar.dart';
import 'package:splittr/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:splittr/features/profile/data/models/profile_isar_model.dart';
import 'package:splittr/features/profile/data/models/profile_settings_isar_model.dart';

@LazySingleton(as: ProfileLocalDataSource)
class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  ProfileLocalDataSourceImpl(this._isar);

  final Isar _isar;

  @override
  Future<ProfileIsarModel?> getProfile() async {
    return _isar.profileIsarModels.where().findFirst();
  }

  @override
  Future<void> saveProfile(ProfileIsarModel profile) async {
    await _isar.writeTxn(() async {
      await _isar.profileIsarModels.clear();
      await _isar.profileIsarModels.put(profile);
    });
  }

  @override
  Future<void> deleteProfile() async {
    await _isar.writeTxn(() async {
      await _isar.profileIsarModels.clear();
    });
  }

  @override
  Future<ProfileSettingsIsarModel?> getProfileSettings() async {
    return _isar.profileSettingsIsarModels.where().findFirst();
  }

  @override
  Future<void> saveProfileSettings(ProfileSettingsIsarModel settings) async {
    await _isar.writeTxn(() async {
      await _isar.profileSettingsIsarModels.clear();
      await _isar.profileSettingsIsarModels.put(settings);
    });
  }

  @override
  Future<void> deleteProfileSettings() async {
    await _isar.writeTxn(() async {
      await _isar.profileSettingsIsarModels.clear();
    });
  }
}
