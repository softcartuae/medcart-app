// firebase_api.dart
import 'dart:developer';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_storage/get_storage.dart';

@pragma('vm:entry-point') // prevents tree shaking for background handler
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  // NOTE: you may need Firebase.initializeApp() here if doing heavy work.
  log('[FCM] background message received: ${message.messageId}');
  log('Title: ${message.notification?.title}');
  log('Body: ${message.notification?.body}');
  log('Data: ${message.data}');

  // Optionally show a local notification from background (Android)
  final fln = FlutterLocalNotificationsPlugin();
  const androidDetails = AndroidNotificationDetails(
    'high_importance_channel',
    'High Importance Notifications',
    channelDescription: 'This channel is used for important notifications.',
    importance: Importance.max,
    priority: Priority.high,
    playSound: true,
  );
  const platformDetails = NotificationDetails(android: androidDetails);
  await fln.initialize(const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/launcher_icon'),
    iOS: DarwinInitializationSettings(),
  ));
  // Use notification title/body from message.notification when available
  await fln.show(
    message.hashCode,
    message.notification?.title ?? 'Background message',
    message.notification?.body ?? message.data.toString(),
    platformDetails,
  );
}

class FirebaseApi {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flLocal =
      FlutterLocalNotificationsPlugin();

  // Android channel
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description:
        'This channel is used for important notifications.', // description
    importance: Importance.max,
  );

  Future<void> initNotifications() async {
    // Request permissions (iOS and Android 13+)
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    log('[FCM] Permission status: ${settings.authorizationStatus}');

    // Get and store the FCM token
    final fcmToken = await _messaging.getToken();
    if (fcmToken != null) {
      GetStorage().write('fcm_token', fcmToken);
      log('FCM Token: $fcmToken');
    } else {
      log('FCM token is null');
    }

    // Initialize flutter_local_notifications for foreground notifications
    const androidInit = AndroidInitializationSettings('@mipmap/launcher_icon');
    const iOSInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iOSInit,
    );
    await _flLocal.initialize(initSettings,
        onDidReceiveNotificationResponse: (details) {
      // Handle notification tapped when app is in foreground/background (local)
      log('Local notification tapped: ${details.payload}');
    });

    // Create an Android notification channel (Android only)
    if (Platform.isAndroid) {
      await _flLocal
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
      // Set foreground notification presentation options for iOS
    }

    // iOS: show notifications when app is in foreground
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Background handler (must be top-level function)
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log('[FCM] onMessage received: ${message.messageId}');
      log('Data: ${message.data}');
      log('Notification: ${message.notification}');

      // If notification payload exists, show a local notification
      final notification = message.notification;
      final android = message.notification?.android;

      if (notification != null) {
        const androidDetails = AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription:
              'This channel is used for important notifications.',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );
        const platformDetails = NotificationDetails(
            android: androidDetails, iOS: DarwinNotificationDetails());
        await _flLocal.show(
          message.hashCode,
          notification.title,
          notification.body,
          platformDetails,
          payload: message.data.isNotEmpty ? message.data.toString() : null,
        );
      } else if (message.data.isNotEmpty) {
        // For pure data messages you can still show a notification
        const androidDetails = AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription:
              'This channel is used for important notifications.',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );
        const platformDetails = NotificationDetails(
            android: androidDetails, iOS: DarwinNotificationDetails());
        await _flLocal.show(message.hashCode, 'New message',
            message.data.toString(), platformDetails);
      }
    });

    // When the app is opened from a terminated state by tapping a notification
    FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      if (message != null) {
        log('[FCM] getInitialMessage: ${message.messageId}');
        // handle navigation, data processing...
      }
    });

    // When the app is in background and opened via notification tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log('[FCM] onMessageOpenedApp: ${message.messageId}');
      // handle navigation, data processing...
    });

    log('[FCM] init complete');
  }
}
