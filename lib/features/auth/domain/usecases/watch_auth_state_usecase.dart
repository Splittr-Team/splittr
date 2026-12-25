import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:splittr/features/auth/domain/entities/auth_session.dart';
import 'package:splittr/features/auth/domain/repositories/auth_repository.dart';

// TODO(SKY): add usecase for this case
@lazySingleton
final class WatchAuthStateUseCase {
  const WatchAuthStateUseCase(this._authRepository);

  final AuthRepository _authRepository;

  Stream<AuthSession> call(NoParams params) {
    return _authRepository.watchAuthSession;
  }
}
