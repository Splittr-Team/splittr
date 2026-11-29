import 'package:splittr/features/profile/data/models/profile_settings_isar_model.dart';
import 'package:splittr/features/profile/data/models/profile_settings_model.dart';

extension ProfileSettingsModelToIsarX on ProfileSettingsModel {
  ProfileSettingsIsarModel toIsar() => ProfileSettingsIsarModel()
    ..autoAcceptFriendRequests = autoAcceptFriendRequests
    ..lastSyncedAt = DateTime.now();
}

extension ProfileSettingsModelListToIsarX on List<ProfileSettingsModel> {
  List<ProfileSettingsIsarModel> toIsar() => map((e) => e.toIsar()).toList();
}
