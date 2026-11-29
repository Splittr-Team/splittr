import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_settings.freezed.dart';

@freezed
class ProfileSettings with _$ProfileSettings {
  const ProfileSettings({
    this.autoAcceptFriendRequests,
  });

  @override
  final bool? autoAcceptFriendRequests;
}
