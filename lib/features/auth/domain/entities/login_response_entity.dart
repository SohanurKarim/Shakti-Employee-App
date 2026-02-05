
class LoginResponseEntity{
  final bool isSuccessful;
  final bool isFromReportServer;
  final String? message;
  final String? data;

  LoginResponseEntity({
    required this.isSuccessful,
    required this.isFromReportServer,
    this.message,
    this.data
  });

}