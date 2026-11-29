import 'package:json_annotation/json_annotation.dart';

part 'profile_settings_model.g.dart';

@JsonSerializable()
class ProfileSettingsModel {
  const ProfileSettingsModel({
    this.autoAcceptFriendRequests,
  });

  factory ProfileSettingsModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileSettingsModelFromJson(json);

  final bool? autoAcceptFriendRequests;
}
