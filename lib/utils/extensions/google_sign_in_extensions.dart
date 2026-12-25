import 'package:google_sign_in/google_sign_in.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:splittr/features/auth/domain/entities/auth_error_codes.dart';

extension GoogleSignInExceptionX on GoogleSignInException {
  /// Converts a [GoogleSignInException] into a domain-friendly
  /// [ServerException].
  ServerException toServerException() => switch (code) {
    GoogleSignInExceptionCode.canceled => const ServerException(
      message: 'Sign-in cancelled.',
      code: AuthErrorCodes.signInCancelled,
    ),
    GoogleSignInExceptionCode.interrupted => ServerException(
      message: description ?? 'Google sign-in was interrupted.',
      code: code.name,
    ),
    GoogleSignInExceptionCode.clientConfigurationError => ServerException(
      message: description ?? 'Google sign-in is not configured correctly.',
      code: code.name,
    ),
    _ => ServerException(
      message: description ?? 'Google sign-in failed.',
      code: code.name,
    ),
  };
}
