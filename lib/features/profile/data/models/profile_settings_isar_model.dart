import 'package:sky_storage_isar/sky_storage_isar.dart';

part 'profile_settings_isar_model.g.dart';

@collection
class ProfileSettingsIsarModel with IsarCacheable {
  static const int singletonId = 0;

  Id isarId = singletonId;

  bool? autoAcceptFriendRequests;
}
