import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:splittr/features/profile/domain/entities/profile_settings.dart';
import 'package:splittr/features/profile/domain/repositories/profile_repository.dart';

@lazySingleton
final class GetProfileSettingsUseCase
    implements UseCase<ProfileSettings, NoParams> {
  const GetProfileSettingsUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, ProfileSettings>> call(NoParams params) {
    return _repository.getProfileSettings();
  }
}
