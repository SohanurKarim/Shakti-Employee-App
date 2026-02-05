import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:shakti_user_app/features/auth/presentration/pages/login_screen.dart';
import 'package:shakti_user_app/features/contact/data/models/contact_model.dart';
import 'package:shakti_user_app/features/contact/presentration/screens/contact_list_screen.dart';
import 'package:shakti_user_app/features/notification/presentation/pages/notification_detail_screen.dart';
import 'package:shakti_user_app/features/splash/presentration/page/splash_screen.dart';

import 'core/constants/constants.dart';
import 'core/di/injection.dart';
import 'core/util/internet_checker.dart';
import 'core/util/util.dart';
import 'features/auth/presentration/bloc/auth_bloc.dart';
import 'features/home/presentration/pages/home_screen.dart';
import 'features/notification/data/models/notification_model.dart';
import 'features/notification/presentation/pages/notification_list_screen.dart';
import 'features/notification/service/push_notification_service.dart';
import 'features/onboarding/presentation/page/onboarding_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Widget defaultHome = SplashScreen();
void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  // Register background handler (top-level function)
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await Firebase.initializeApp();
  //initialize local storage
  await init();
  await GetStorage.init();
  await Hive.initFlutter();
  Hive.registerAdapter(ContactModelAdapter());
  Hive.registerAdapter(NotificationModelAdapter());
  await Hive.openBox<ContactModel>('contacts');
  await Hive.openBox<NotificationModel>('notifications');
  ipAddress = await Util.getPublicIPAddress();
  deviceInfo = await Util.getDeviceInfo();
  secureId = await Util.getSecureId();
  versionName = await Util.getAppVersion();
  await InternetChecker.init();
  InternetChecker.onConnectivityChanged.listen((bool isConnected) {
    print("Internet connected: $isConnected");
  });
  // Initialize PushNotificationService
  final pushService = PushNotificationService(navigatorKey);
  await pushService.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final GoRouter router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) {
            final extras = state.extra as Map<String, dynamic>?;
            final ein = extras?['ein'] ?? '';
            final password = extras?['password'] ?? '';
            return HomeScreen(ein: ein, password: password);
          },
        ),
        GoRoute(
          path: '/contact',
          builder: (context, state) => const ContactListScreen(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationListScreen(),
        ),


      ],
    );

    return ScreenUtilInit(
      designSize: const Size(384, 805.33),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return BlocProvider(
          create: (_) => sl<AuthBloc>(),
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: router,
          ),
        );
      },
    );
  }
}

