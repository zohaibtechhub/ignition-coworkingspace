import 'dart:developer' as log;
import 'dart:io';
import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ignition_coworkingspace/core/utils/pref_utils.dart';

class NotificationUtil {
  static FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;

  void allTasks() async {
    await requestNotificationPermission();
    await firebaseInit();
    await onInteractMessage();
    await getToken().then((value) {
      String tokenString = PrefUtil.getString(PrefUtil.fcmToken);
      print("Token is $tokenString");
      if (tokenString != "" && tokenString != value) {
        PrefUtil.setString(PrefUtil.fcmToken, value);
        log.log("Value is $value");
      }
    });
  }

  Future<void> firebaseInit() async {
    FirebaseMessaging.onMessage.listen((message) {
      print(
        "Notification Title:-\n  ${message.notification?.title.toString()}",
      );
      print("Notification Body:-\n  ${message.notification?.body.toString()}");
      print("Data :-\n  ${message.data.toString()}");

      if (Platform.isAndroid || Platform.isIOS) {
        initNotification(message);
        showNotification(message);
      }
    });
  }

  Future<void> showNotification(RemoteMessage message) async {
    AndroidNotificationChannel androidNotificationChannel =
        AndroidNotificationChannel(
          Random.secure().nextInt(10000).toString(),
          "High Priority Notifications",
          importance: Importance.max,
        );

    AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          androidNotificationChannel.id.toString(),
          androidNotificationChannel.name.toString(),
          channelDescription:
              "This channel is used for important notifications.",
          importance: Importance.high,
          priority: Priority.high,
          ticker: 'ticker',
          playSound: true,
        );

    const DarwinNotificationDetails darwinNotificationDetails =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentBanner: true,
          presentSound: true,
        );

    NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
    );

    Future.delayed(Duration.zero, () {
      flutterLocalNotificationsPlugin.show(
        id: Random().nextInt(10000),
        title: message.notification?.title ?? '',
        body: message.notification?.body ?? '',
        notificationDetails: notificationDetails,
      );
    });
  }

  Future<void> onInteractMessage() async {
    RemoteMessage? message = await FirebaseMessaging.instance
        .getInitialMessage();
    if (message != null) {
      handelMessage(message);
    }
    FirebaseMessaging.onMessageOpenedApp.listen((event) {
      handelMessage(event);
    });
  }

  void handelMessage(RemoteMessage message) {
    // checkUserLogin();
  }

  Future<String> getToken() async {
    try {
      String? token = await firebaseMessaging.getToken();
      log.log("Token is $token");
      return token ?? "123";
    } catch (error) {
      print("Error happened $error");
      return error.toString();
    }
  }

  Future<void> isTokenChange() async {
    firebaseMessaging.onTokenRefresh.listen((String? event) async {
      print("refreshed token: $event");
    });
  }

  Future<void> initNotification(RemoteMessage message) async {
    var androidInitialization = const AndroidInitializationSettings(
      "@mipmap/ic_launcher",
    );
    var iosInitialization = const DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    var initializationSetting = InitializationSettings(
      android: androidInitialization,
      iOS: iosInitialization,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSetting,
      onDidReceiveNotificationResponse: (response) {
        print(response.payload.toString());
        handelMessage(message);
      },
    );
    print("Notifications: initialized");
  }

  /// Request notification permissions using native FCM and Flutter Local Notifications
  static Future<void> requestNotificationPermission() async {
    if (Platform.isAndroid) {
      // Android 13 (API 33)+ notification permission request
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      final bool? grantedNotificationPermission = await androidImplementation
          ?.requestNotificationsPermission();

      if (grantedNotificationPermission ?? false) {
        print("Android Notification permission granted");
      } else {
        print("Android Notification permission denied");
      }
    } else if (Platform.isIOS) {
      // iOS permission request via Firebase Messaging
      NotificationSettings settings = await FirebaseMessaging.instance
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('iOS Notification permission granted');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        print('iOS Notification permission granted provisionally');
      } else {
        print('iOS Notification permission denied');
      }
    }
  }
}
