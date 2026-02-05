part of 'auth_bloc.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.success(LoginResponseEntity response) = _Success;
  const factory AuthState.error(String message) = _Error;
  const factory AuthState.loggedOut() = _LoggedOut;
}
