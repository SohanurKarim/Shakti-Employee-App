
import 'package:dio/dio.dart';

import '../constants/constants.dart';

class DioClient{
  final Dio dio;

  DioClient() : dio = Dio(BaseOptions(
    baseUrl: "https://sandboxerp.shakti.org.bd:8070",
    connectTimeout:  const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 60),
    headers: {"content-Type": "application/json"},
  )){
    dio.interceptors.add(LogInterceptor(
      request: true,
      requestBody: true,
      responseBody: true
    ));
    // Add interceptor to include token for authorized requests
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Skip token for login endpoint
        if (!options.path.contains("login")) {
          if (authorization.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $authorization";
          }
        }
        return handler.next(options);
      },
    ));
  }
}