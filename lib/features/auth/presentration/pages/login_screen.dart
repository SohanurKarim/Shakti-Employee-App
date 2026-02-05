import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/util/internet_checker.dart';
import '../../../../core/util/util.dart';
import '../../../../core/widgets/app_style.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_dialog.dart';
import '../../../../core/widgets/reusable_text.dart';
import '../../../../main.dart';
import '../../../notification/service/push_notification_service.dart';
import '../../domain/entities/device_info_entity.dart';
import '../widgets/email_textfield.dart';
import '../widgets/password_textfield.dart';
import '../../domain/entities/login_entity.dart';
import '../bloc/auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _einController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _einFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();

  final box = GetStorage(); // For storing token
  final LocalAuthentication auth = LocalAuthentication();
  final secureStorage = FlutterSecureStorage();
  String? ein, password;

  @override
  void dispose() {
    _einFocusNode.dispose();
    _passwordFocusNode.dispose();
    _passwordController.dispose();
    _einController.dispose();
    super.dispose();
  }

  void _login() {
    _passwordFocusNode.unfocus();
    Util.hideKeyboard(context);
    if (!_formKey.currentState!.validate()) return;
    if (!InternetChecker.isConnected) {
      _showDialog();
      return; // Stop login if no internet
    }
    final loginEntity = LoginEntity(
      username: _einController.text,
      password: _passwordController.text,
      appVersion: versionName,
      requestFromDevice: deviceInfo,
      requestFromDeviceId: secureId,
      requestFromIp: ipAddress ?? "",
    );

    context.read<AuthBloc>().add(AuthEvent.loginRequested(loginEntity));
  }

  Future<void> _authenticateWithBiometrics() async {
    try {
      bool canCheck = await auth.canCheckBiometrics;
      List<BiometricType> available = await auth.getAvailableBiometrics();

      if (!canCheck || available.isEmpty) {
        _showNoBiometricDialog();
        return;
      }

      bool authenticated = await auth.authenticate(
        localizedReason: 'Please authenticate to login',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        final ein = await secureStorage.read(key: "ein");
        final password = await secureStorage.read(key: "password");

        if (ein != null && password != null) {
          final loginEntity = LoginEntity(
            username:ein,
            password: password,
            appVersion: versionName,
            requestFromDevice: deviceInfo,
            requestFromDeviceId: secureId,
            requestFromIp: ipAddress ?? "",
          );
          context.read<AuthBloc>().add(AuthEvent.loginRequested(loginEntity));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please login with EIN & PASSWORD for first time.")),
          );
        }
      }else{
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Biometric auth failed, finger not matched!")),
        );
      }
    } catch (e) {
      debugPrint("Biometric auth error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Biometric auth failed: $e")),
      );
    }
  }
  void _showNoBiometricDialog() {
    if (Platform.isAndroid) {
      final intent = AndroidIntent(action: 'android.settings.SECURITY_SETTINGS');
      intent.launch();
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Biometric not available"),
          content: const Text("Please enable Face ID / Touch ID in settings."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        state.when(
          initial: () {},
          loading: () {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const Center(child: CircularProgressIndicator(color: kPrimary,)),
            );
          },
          success: (response) async {
            Navigator.pop(context); // close loader
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: ReusableText(text: "Login Successful", style: appStyle(12, kWhite, FontWeight.w400)), backgroundColor: kTertiary,),
            );

            // Save token to GetStorage
            if (response.data != null && response.data!.isNotEmpty) {
              box.write("token", response.data);
              box.write("_ein", _einController.text);
              box.write("_password", _passwordController.text);
              authorization = response.data.toString();
              Util.parseBearerToken(authorization);
              box.write("_loggedIn", true);


              ein = await secureStorage.read(key: "ein");
              password = await secureStorage.read(key: "password");

              await secureStorage.write(key: "ein", value: _einController.text.isNotEmpty ? _einController.text : ein);
              await secureStorage.write(key: "password", value: _passwordController.text.isNotEmpty ?_passwordController.text : password );
              await secureStorage.write(key: "token", value: response.data);


              ein = await secureStorage.read(key: "ein");
              password = await secureStorage.read(key: "password");

              // After successful login & storing auth token
              final pushService = PushNotificationService(navigatorKey);
              final fcmToken = await pushService.getToken();

              final device = DeviceInfoEntity(
                deviceId: secureId, // from device_info_plus or platform_channel
                username: _einController.text,
                deviceType: deviceInfo,
                deviceToken: fcmToken ?? "",
                osVersion: "${Platform.operatingSystem} ${Platform.operatingSystemVersion}",
                appVersion: versionName,
              );
              context.read<AuthBloc>().add(AuthEvent.sendDeviceInfoRequested(device));

              /*context.go('/home', extra: {
                'ein': _einController.text.isNotEmpty ? _einController.text : ein,
                'password': _passwordController.text.isNotEmpty ? _passwordController.text : password
              });*/
              context.go('/contact');
            }
          },
          error: (message) {
            Navigator.pop(context); // close loader
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: ReusableText(text: "Login Failed.", style: appStyle(12, kWhite, FontWeight.w400)), backgroundColor: kRed,),
            );
          },
          loggedOut: () {  },
        );
      },
      child: Scaffold(
        backgroundColor: kPrimary,
        body: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Logo
                  Image.asset(
                    'assets/images/shakti_white_logo.png',
                    width: 200.w,
                    height: 100.h,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 200.w,
                        height: 100.h,
                        color: Colors.white.withOpacity(0.1),
                        child: const Icon(Icons.image_not_supported, color: Colors.white),
                      );
                    },
                  ),
                  SizedBox(height: 30.h),

                  // EIN Field
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.h, left: 8.w),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ReusableText(
                        text: "EIN",
                        style: appStyle(12.sp, Colors.white, FontWeight.w600),
                      ),
                    ),
                  ),
                  EmailTextField(
                    hintText: "Enter your EIN",
                    prefixIcon: const Icon(CupertinoIcons.mail, size: 22, color: Colors.grey),
                    controller: _einController,
                    focusNode: _einFocusNode,
                    onEditingComplete: () => _passwordFocusNode.requestFocus(),
                  ),
                  SizedBox(height: 25.h),

                  // Password Field
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.h, left: 8.w),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ReusableText(
                        text: "Password",
                        style: appStyle(12.sp, Colors.white, FontWeight.w600),
                      ),
                    ),
                  ),
                  PasswordTextField(
                    controller: _passwordController,
                    focusNode: _passwordFocusNode,
                    onEditingComplete: () => _passwordFocusNode.unfocus(),
                  ),
                  SizedBox(height: 8.h),

                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Forgot Password tapped')),
                        );
                      },
                      child: ReusableText(
                        text: "Forgot password?",
                        style: appStyle(12.sp, Colors.white, FontWeight.normal),
                      ),
                    ),
                  ),
                  SizedBox(height: 30.h),

                  // Login Button
                  CustomButton(
                    text: "L O G I N",
                    onTap: _login,
                    btnHeight: 35.h,
                    btnWidth: screenWidth - 40.w,
                    btnColor: Colors.white,
                    textcolor: kPrimary,
                  ),
                  SizedBox(height: 20.h),

                  ElevatedButton.icon(
                      onPressed: _authenticateWithBiometrics,
                      label: const Text("Login with Fingerprint/Face ID"),
                      icon: const Icon(Icons.fingerprint),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kWhite,
                      foregroundColor: kPrimary
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomDialog(
        title: "Internet",
        description: "Internet is unavailable. Please check your connection and try again.",
        logo:Icon(Icons.signal_wifi_connected_no_internet_4, color: Colors.red, size: 60,), // replace with your logo
        txtOnNegativeBtn: "",
        txtOnPositiveBtn: "OK",
        isOnNegativeBtnVisible: false,
        onCancel: () {},
        onOk: () {
          Navigator.of(context).pop(true);
        },
      ),
    );
  }
}
