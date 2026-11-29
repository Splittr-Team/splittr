import 'package:sky_storage_isar/sky_storage_isar.dart';
import 'package:splittr/features/profile/data/models/profile_isar_model.dart';
import 'package:splittr/features/profile/data/models/profile_settings_isar_model.dart';

class ProfileIsarSchemaProvider implements IsarSchemaProvider {
  const ProfileIsarSchemaProvider();

  @override
  List<CollectionSchema<dynamic>> get schemas => [
    ProfileIsarModelSchema,
    ProfileSettingsIsarModelSchema,
  ];
}
