import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:splittr/features/auth/domain/entities/user.dart';

part 'auth_session.freezed.dart';

@freezed
sealed class AuthSession with _$AuthSession {
  const factory AuthSession.loading() = AuthSessionLoading;

  const factory AuthSession.authenticated({
    required User user,
  }) = AuthSessionAuthenticated;

  const factory AuthSession.emailUnverified({
    required String email,
  }) = AuthSessionEmailUnverified;

  const factory AuthSession.guest() = AuthSessionGuest;

  const factory AuthSession.unauthenticated() = AuthSessionUnauthenticated;
}
