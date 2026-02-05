import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/util/prefs_helper.dart';
import '../../../../core/util/root_util.dart';
import '../../../../core/widgets/custom_dialog.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final box = GetStorage();

  late final AnimationController _animationController;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    // Initialize animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _opacityAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);

    // Start fade-in animation
    _animationController.forward();
    _navigateAfterDelay();
  }

  void _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    bool isFirstTime = await PrefsHelper.isFirstTime();
    final isLoggedIn = box.read("_loggedIn") ?? false;
    final _ein = box.read("_ein") ?? '';
    final _password = box.read("_password") ?? '';
    final isRooted = await RootUtil.isDeviceRooted();

    if (isRooted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => CustomDialog(
          title: "Access Denied",
          description: "You do not have permission to access this app.",
          logo: 'assets/images/ic_launcher.png',
          onCancel: () {},
          onOk: () => Navigator.of(context).pop(true),
          isOnNegativeBtnVisible: true,
        ),
      );
      return;
    }

    if(isFirstTime){
      GoRouter.of(context).go('/onboarding');
    }else{
      if (isLoggedIn) {
        //GoRouter.of(context).go('/home', extra: {'ein': _ein, 'password': _password});
        GoRouter.of(context).go('/contact');
      } else {
        GoRouter.of(context).go('/login');
      }
    }
  }



  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background color
          Container(
            width: double.infinity,
            height: double.infinity,
            color: kPrimary,
          ),

          // Background image
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                width: double.infinity,
                height: 400.h,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                        "assets/images/img_shakti_background_shadow.png"),
                    fit: BoxFit.scaleDown,
                  ),
                ),
              ),
            ),
          ),

          // Logo with fade-in
          Center(
            child: FadeTransition(
              opacity: _opacityAnimation,
              child: Image.asset(
                "assets/images/shakti_white_logo.png",
                width: 200.w,
                height: 100.h,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
