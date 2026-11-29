import 'dart:io';

import 'package:sky_architecture/sky_architecture.dart';
import 'package:splittr/features/profile/domain/entities/profile.dart';
import 'package:splittr/features/profile/domain/entities/profile_settings.dart';

abstract interface class ProfileRepository {
  FutureEitherFailure<Profile> getProfile();

  FutureEitherFailure<Profile> updateProfile({
    String? name,
    String? defaultCurrency,
  });

  FutureEitherFailure<Profile> uploadAvatar(File file);

  FutureEitherFailure<ProfileSettings> getProfileSettings();

  FutureEitherFailure<ProfileSettings> updateProfileSettings({
    bool? autoAcceptFriendRequests,
  });
}
