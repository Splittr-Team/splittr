import 'package:sky_storage_isar/sky_storage_isar.dart';

part 'profile_isar_model.g.dart';

@collection
class ProfileIsarModel with IsarCacheable {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? id;

  String? email;
  String? name;
  String? avatarUrl;
  String? defaultCurrency;
  DateTime? createdAt;
  DateTime? updatedAt;
}
