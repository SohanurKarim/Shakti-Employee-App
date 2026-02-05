import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/models/notification_model.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // IMPORTANT: initialize Firebase in background
  await Firebase.initializeApp();
  // you can perform background processing here
  // 2) Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(NotificationModelAdapter());
  var box = await Hive.openBox<NotificationModel>('notifications');

  // 3) Save notification
  final notif = NotificationModel(
    title: message.notification?.title ?? 'No title',
    body: message.notification?.body ?? 'No body',
    path: message.data['path'],
    createdAt: DateTime.now(),
    isRead: false,
  );

  await box.add(notif);
  // print for debugging:
  print('Background message: ${message.messageId}, ${message.notification?.title}');
}

/// Notification service wrapper
class PushNotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();
  final GlobalKey<NavigatorState> navigatorKey;

  static const AndroidNotificationChannel _androidChannel =
  AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description: 'Used for important notifications.',
    importance: Importance.high,
  );

  PushNotificationService(this.navigatorKey);

  Future<void> initialize() async {
    // 1) Register background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 2) Initialize local notifications
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    final iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      // onDidReceiveLocalNotification: ... // optional for older iOS
    );

    final initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        // Called when user taps the notification
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          navigatorKey.currentState?.pushNamed(payload);
        }
      },
    );

    // 3) Create Android notification channel (required for Android <= 12 and recommended)
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);

    // 4) Request notification permission on iOS and Android 13+
    if (Platform.isIOS) {
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
      print('iOS permission status: ${settings.authorizationStatus}');
    } else if (Platform.isAndroid) {
      // Android 13+ needs runtime permission
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
    }

    // 5) Handle foreground messages and show a local notification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // Show as local notification
      final notification = message.notification;
      final android = message.notification?.android;
      if (notification != null) {
        _showNotification(notification, message.data);
      }
    });

    // 6) Message when app opened from background (click)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final path = message.data['path'];
      if (path != null && path is String) {
        navigatorKey.currentState?.pushNamed(path);
      }
    });

    // 7) Get initial message if app opened from terminated state by notification
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      final path = initialMessage.data['path'];
      if (path != null && path is String) {
        // optionally navigate
        Future.microtask(() {
          navigatorKey.currentState?.pushNamed(path);
        });
      }
    }

    // 8) Print token and optionally listen to token refresh
    String? token = await _fcm.getToken();
    print('FCM Token: $token');

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      print('FCM Token refreshed: $newToken');
      // send to server if needed
    });
  }

  Future<void> _showNotification(RemoteNotification notification, Map<String, dynamic> data) async {
    // ✅ Save to Hive as unread
    final box = Hive.box<NotificationModel>('notifications');
    await box.add(NotificationModel(
      title: notification.title ?? 'No Title',
      body: notification.body ?? '',
      path: data['path']?.toString(),
      isRead: false,
    ));

    // show with flutter_local_notifications
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannel.id,
        _androidChannel.name,
        channelDescription: _androidChannel.description,
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
      payload: data['path']?.toString() ?? '',
    );
  }

  // helper to get token
  Future<String?> getToken() => _fcm.getToken();
}
