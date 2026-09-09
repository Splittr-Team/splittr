import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sky_devtools/sky_devtools.dart';
import 'package:sky_media_kit/sky_media_kit.dart';
import 'package:sky_router/sky_router.dart';
import 'package:sky_storage_isar/sky_storage_isar.dart';
import 'package:sky_telemetry/sky_telemetry.dart';
import 'package:splittr/constants/env/env.dart';
import 'package:splittr/core/app_config/i_app_config.dart';
import 'package:splittr/core/router/app_router.dart';
import 'package:splittr/core/storage/models/core_isar_schema_provider.dart';
import 'package:splittr/di/injection.dart';
import 'package:splittr/features/activities/data/models/activities_isar_schema_provider.dart';
import 'package:splittr/features/app_config/data/models/app_config_isar_schema_provider.dart';
import 'package:splittr/features/app_config/domain/stores/app_config_store.dart';
import 'package:splittr/features/auth/data/models/auth_isar_schema_provider.dart';
import 'package:splittr/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:splittr/features/expenses/data/models/expenses_isar_schema_provider.dart';
import 'package:splittr/features/friends/data/models/friends_isar_schema_provider.dart';
import 'package:splittr/features/groups/data/models/groups_isar_schema_provider.dart';
import 'package:splittr/features/notifications/data/models/notifications_isar_schema_provider.dart';
import 'package:splittr/features/profile/data/models/profile_isar_schema_provider.dart';
import 'package:splittr/features/quick_split/data/models/quick_split_isar_schema_provider.dart';
import 'package:splittr/features/sync/data/models/sync_isar_schema_provider.dart';

@module
abstract class RegisterModule {
  @preResolve
  @lazySingleton
  Future<Isar> get isar async {
    final dir = await getApplicationDocumentsDirectory();

    final isarInit = IsarDatabaseInitializer(
      providers: [
        const CoreIsarSchemaProvider(),
        const AuthIsarSchemaProvider(),
        const QuickSplitIsarSchemaProvider(),
        const GroupsIsarSchemaProvider(),
        const AppConfigIsarSchemaProvider(),
        const NotificationsIsarSchemaProvider(),
        const ActivitiesIsarSchemaProvider(),
        const ExpensesIsarSchemaProvider(),
        const FriendsIsarSchemaProvider(),
        const ProfileIsarSchemaProvider(),
        const SyncIsarSchemaProvider(),
      ],
      directory: dir.path,
    );

    await isarInit.initialize();

    return isarInit.isar;
  }

  @lazySingleton
  FirebaseAuth get firebaseAuth => FirebaseAuth.instance;

  @lazySingleton
  MediaPickerService get mediaPickerService => MediaPickerServiceImpl();

  @lazySingleton
  FileStorageService get fileStorageService => const FileStorageServiceImpl();

  @lazySingleton
  GoogleSignIn get googleSignIn => GoogleSignIn();

  @lazySingleton
  AppLogger get appLogger {
    final appLogger = AppLoggerRegistry.instance;

    if (appConfig.env == Env.dev) {
      final talker = TalkerFlutter.init(
        settings: TalkerSettings(useConsoleLogs: false),
      );

      appLogger
        ..register(TalkerAppLogger(talker))
        ..register(ConsoleLogger());
    }

    return appLogger;
  }

  @lazySingleton
  GoRouter get goRouter => createAppRouter(
    authBloc: getIt<AuthBloc>(),
    appConfigStore: getIt<AppConfigStore>(),
    logger: getIt<AppLogger>(),
  );
}
