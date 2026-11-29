import 'package:splittr/features/profile/data/models/profile_settings_isar_model.dart';
import 'package:splittr/features/profile/data/models/profile_settings_model.dart';

extension ProfileSettingsModelToIsarX on ProfileSettingsModel {
  ProfileSettingsIsarModel toIsar() => ProfileSettingsIsarModel()
    ..isarId = ProfileSettingsIsarModel.singletonId
    ..autoAcceptFriendRequests = autoAcceptFriendRequests
    ..lastSyncedAt = DateTime.now();
}
