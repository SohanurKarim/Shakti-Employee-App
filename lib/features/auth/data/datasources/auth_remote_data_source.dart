
import 'package:dio/dio.dart';
import 'package:shakti_user_app/features/auth/data/models/device_info_model.dart';
import 'package:shakti_user_app/features/auth/data/models/login_model.dart';
import 'package:shakti_user_app/features/auth/data/models/login_response.dart';

abstract class AuthRemoteDataSource{
  Future<LoginResponse> logon(LoginModel model);
  Future<bool> sendDeviceInfo(DeviceInfoModel model);
}

class AuthRemoteDataSourceImpl extends AuthRemoteDataSource{
  final Dio dio;
  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<LoginResponse> logon(LoginModel model) async{
    final response = await dio.post("/api/Home/login", data: model.toJson());
    if(response.statusCode == 200){
      return LoginResponse.fromJson(response.data);
    }else{
      throw Exception("Login Failed");
    }
  }

  @override
  Future<bool> sendDeviceInfo(DeviceInfoModel model) async{
    final response = await dio.post("/api/Home/savedevicesinformation", data: model.toJson());
    if(response.statusCode == 200){
      return true;
    }else{
      throw Exception("Failed to send device info");
    }
  }

}