part of 'auth_bloc.dart';

@freezed
sealed class AuthState extends BaseState with _$AuthState {
  const AuthState._();

  const factory AuthState.initial({
    @Default(AuthSession.loading()) AuthSession session,
  }) = Initial;

  const factory AuthState.onSessionChanged({
    required AuthSession session,
  }) = OnSessionChanged;

  const factory AuthState.onFailure({
    required Failure failure,
    @Default(AuthSession.unauthenticated()) AuthSession session,
  }) = OnFailure;

  @override
  BaseState getLoadingState({required bool loading}) {
    return const AuthState.initial();
  }

  @override
  BaseState getFailureState({required Failure failure}) {
    return AuthState.onFailure(failure: failure);
  }

  User? get user => switch (session) {
    AuthSessionAuthenticated(:final user) => user,
    _ => null,
  };
}
