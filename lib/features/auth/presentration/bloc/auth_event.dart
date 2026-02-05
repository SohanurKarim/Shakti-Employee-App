part of 'auth_bloc.dart';

@freezed
class AuthEvent with _$AuthEvent {
  const factory AuthEvent.loginRequested(LoginEntity entity) = _LoginRequested;
  const factory AuthEvent.logoutRequested() = _LogoutRequested;
  const factory AuthEvent.sendDeviceInfoRequested(DeviceInfoEntity entity) = _SendDeviceInfoRequested;
}
