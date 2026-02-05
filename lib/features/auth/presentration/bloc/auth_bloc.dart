import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shakti_user_app/features/auth/domain/entities/device_info_entity.dart';
import 'package:shakti_user_app/features/auth/domain/usecases/send_device_info_use_case.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../domain/entities/login_entity.dart';
import '../../domain/entities/login_response_entity.dart';
import '../../domain/usecases/login_use_case.dart';

part 'auth_event.dart';
part 'auth_state.dart';
part 'auth_bloc.freezed.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final SendDeviceInfoUseCase deviceInfoUseCase;

  AuthBloc(this.loginUseCase, this.deviceInfoUseCase) : super(const AuthState.initial()) {
    on<_LoginRequested>((event, emit) async {
      emit(const AuthState.loading());
      final result = await loginUseCase(event.entity);
      result.fold(
            (failure) => emit(AuthState.error(failure.message)),
            (response) => emit(AuthState.success(response)),
      );
    });

    on<_LogoutRequested>((event, emit) async {
      await GetStorage().erase();
      final cookieManager = WebViewCookieManager();
      await cookieManager.clearCookies();
      emit(const AuthState.loggedOut());
    });

    on<_SendDeviceInfoRequested> ((event, emit) async{
      final result = await deviceInfoUseCase(event.entity);
      result.fold(
          (failure) => emit(AuthState.error(failure.message)),
          (success) => print("Device info sent successfully")
      );
    });
  }
}
