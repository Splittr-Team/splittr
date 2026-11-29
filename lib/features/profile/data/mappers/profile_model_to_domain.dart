import 'package:splittr/features/profile/data/models/profile_model.dart';
import 'package:splittr/features/profile/domain/entities/profile.dart';

extension ProfileModelX on ProfileModel {
  Profile toDomain() => Profile(
    id: id,
    email: email,
    name: name,
    avatarUrl: avatarUrl,
    defaultCurrency: defaultCurrency,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension ProfileModelListX on List<ProfileModel> {
  List<Profile> toDomain() => map((e) => e.toDomain()).toList();
}
