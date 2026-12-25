import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:splittr/features/auth/domain/repositories/auth_repository.dart';

@lazySingleton
final class SendEmailVerificationUseCase implements UseCase<Unit, NoParams> {
  const SendEmailVerificationUseCase(this._authRepository);

  final AuthRepository _authRepository;

  @override
  FutureEitherFailureUnit call(NoParams params) {
    return _authRepository.sendEmailVerification();
  }
}
