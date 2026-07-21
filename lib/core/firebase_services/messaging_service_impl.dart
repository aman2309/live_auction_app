import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'messaging_service.dart';
import '../../../core/firebase_services/firestore_service.dart';
import '../../../core/constants/firestore_constants.dart';
import '../../../core/utils/logger.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  Logger.info('Background message: ${message.messageId}');
  Logger.info('  title: ${message.notification?.title}');
  Logger.info('  body: ${message.notification?.body}');
  Logger.info('  data: ${message.data}');
}

class MessagingServiceImpl implements MessagingService {
  final FirebaseMessaging _messaging;
  final FirestoreService _firestoreService;

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  bool _localNotificationsInitialized = false;

  Function(String? payload)? _onForegroundTap;

  MessagingServiceImpl({
    FirebaseMessaging? messaging,
    required FirestoreService firestoreService,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestoreService = firestoreService;

  @override
  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    if (Platform.isIOS || Platform.isMacOS) {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        criticalAlert: true,
      );
      Logger.info('iOS permission: ${settings.authorizationStatus}');
    }

    await _setupForegroundHandler();
    await _setupMessageOpenedAppHandler();

    _messaging.onTokenRefresh.listen((newToken) {
      Logger.info('FCM token refreshed: $newToken');
    });

    final token = await _messaging.getToken();
    Logger.info('FCM token: $token');
  }

  @override
  Future<void> initializeLocalNotifications() async {
    if (_localNotificationsInitialized) return;

    const androidSettings =
        AndroidInitializationSettings('@drawable/ic_notification');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        _onForegroundTap?.call(details.payload);
      },
    );

    if (Platform.isAndroid) {
      await _createNotificationChannel();
    }

    _localNotificationsInitialized = true;
  }

  Future<void> _createNotificationChannel() async {
    const channel = AndroidNotificationChannel(
      'live_auction_default',
      'Live Auction Notifications',
      description: 'Notifications for auctions, bids, and winners',
      importance: Importance.high,
      enableVibration: true,
      playSound: true,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _setupForegroundHandler() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      Logger.info('Foreground message: ${message.notification?.title}');
      showForegroundNotification(message);
    });
  }

  @override
  void showForegroundNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    final payload = jsonEncode(message.data);

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'live_auction_default',
          'Live Auction Notifications',
          channelDescription:
              'Notifications for auctions, bids, and winners',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
          color: const Color(0xFF1976D2),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  Future<void> _setupMessageOpenedAppHandler() async {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      Logger.info('Message opened app: ${message.data}');
      _onForegroundTap?.call(jsonEncode(message.data));
    });
  }

  @override
  Future<RemoteMessage?> getInitialMessage() async {
    return await _messaging.getInitialMessage();
  }

  @override
  Future<String?> getToken() async {
    return await _messaging.getToken();
  }

  @override
  Future<void> saveTokenToFirestore(String userId) async {
    try {
      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _firestoreService.updateDocument(
          collection: FirestoreConstants.usersCollection,
          docId: userId,
          data: {FirestoreConstants.fcmTokenField: token},
        );
        Logger.info('FCM token saved for user $userId');
      }
    } catch (e) {
      Logger.error('Failed to save FCM token: $e');
    }
  }

  @override
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    Logger.info('Subscribed to topic: $topic');
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    Logger.info('Unsubscribed from topic: $topic');
  }

  @override
  void onMessage(void Function(RemoteMessage) handler) {
    FirebaseMessaging.onMessage.listen(handler);
  }

  @override
  void onMessageOpenedApp(void Function(RemoteMessage) handler) {
    FirebaseMessaging.onMessageOpenedApp.listen(handler);
  }

  @override
  void onForegroundNotificationTap(void Function(String? payload) handler) {
    _onForegroundTap = handler;
  }
}
