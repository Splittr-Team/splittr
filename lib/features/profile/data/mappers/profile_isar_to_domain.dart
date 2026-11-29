import 'package:splittr/features/profile/data/models/profile_isar_model.dart';
import 'package:splittr/features/profile/domain/entities/profile.dart';

extension ProfileIsarModelX on ProfileIsarModel {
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

extension ProfileIsarModelListX on List<ProfileIsarModel> {
  List<Profile> toDomain() => map((e) => e.toDomain()).toList();
}
