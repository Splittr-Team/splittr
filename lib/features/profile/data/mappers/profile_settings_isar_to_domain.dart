import 'package:splittr/features/profile/data/models/profile_settings_isar_model.dart';
import 'package:splittr/features/profile/domain/entities/profile_settings.dart';

extension ProfileSettingsIsarModelX on ProfileSettingsIsarModel {
  ProfileSettings toDomain() => ProfileSettings(
    autoAcceptFriendRequests: autoAcceptFriendRequests,
  );
}

extension ProfileSettingsIsarModelListX on List<ProfileSettingsIsarModel> {
  List<ProfileSettings> toDomain() => map((e) => e.toDomain()).toList();
}
