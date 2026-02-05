// domain/entities/login_entity.dart

class LoginEntity {
  final String password;
  final String username;
  final String appVersion;
  final String requestFromDevice;
  final String requestFromDeviceId;
  final String requestFromIp;

  LoginEntity({
    required this.password,
    required this.username,
    required this.appVersion,
    required this.requestFromDevice,
    required this.requestFromDeviceId,
    required this.requestFromIp,
  });
}
