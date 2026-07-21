import 'package:firebase_messaging/firebase_messaging.dart';

abstract class MessagingService {
  Future<String?> getToken();
  Future<void> subscribeToTopic(String topic);
  Future<void> unsubscribeFromTopic(String topic);
  Future<void> initialize();
  Future<void> initializeLocalNotifications();
  Future<void> saveTokenToFirestore(String userId);
  Future<RemoteMessage?> getInitialMessage();
  void onMessage(void Function(RemoteMessage) handler);
  void onMessageOpenedApp(void Function(RemoteMessage) handler);
  void onForegroundNotificationTap(void Function(String? payload) handler);
  void showForegroundNotification(RemoteMessage message);
}
