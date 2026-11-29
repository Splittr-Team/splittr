import 'package:splittr/features/profile/data/models/profile_isar_model.dart';
import 'package:splittr/features/profile/data/models/profile_model.dart';

extension ProfileModelToIsarX on ProfileModel {
  ProfileIsarModel toIsar() => ProfileIsarModel()
    ..isarId = ProfileIsarModel.singletonId
    ..id = id
    ..email = email
    ..name = name
    ..avatarUrl = avatarUrl
    ..defaultCurrency = defaultCurrency
    ..createdAt = createdAt
    ..updatedAt = updatedAt
    ..lastSyncedAt = DateTime.now();
}
