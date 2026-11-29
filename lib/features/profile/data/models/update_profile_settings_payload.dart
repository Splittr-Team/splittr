import 'package:json_annotation/json_annotation.dart';

part 'update_profile_settings_payload.g.dart';

@JsonSerializable()
class UpdateProfileSettingsPayload {
  const UpdateProfileSettingsPayload({
    this.autoAcceptFriendRequests,
  });

  final bool? autoAcceptFriendRequests;

  Map<String, dynamic> toJson() => _$UpdateProfileSettingsPayloadToJson(this);
}
