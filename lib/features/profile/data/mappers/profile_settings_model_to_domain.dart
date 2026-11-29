import 'package:splittr/features/profile/data/models/profile_settings_model.dart';
import 'package:splittr/features/profile/domain/entities/profile_settings.dart';

extension ProfileSettingsModelX on ProfileSettingsModel {
  ProfileSettings toDomain() => ProfileSettings(
    autoAcceptFriendRequests: autoAcceptFriendRequests,
  );
}
