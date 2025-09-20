import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> initialize() async {
    if (kIsWeb) {
      // Web-specific initialization
      await _initializeWeb();
    } else {
      // Mobile-specific initialization
      await _initializeMobile();
    }

    // Common initialization
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  static Future<void> _initializeWeb() async {
    // Web doesn't need local notifications setup
    // Firebase Messaging handles everything through the service worker
    print('Initializing notifications for web');
  }

  static Future<void> _initializeMobile() async {
    // Initialize local notifications for mobile
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(initSettings);
  }

  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    if (!kIsWeb) {
      await showNotification(
        title: message.notification?.title ?? 'Timetable Update',
        body: message.notification?.body ?? 'Your timetable has been updated',
      );
    }
  }

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    if (!kIsWeb) {
      await showNotification(
        title: message.notification?.title ?? 'Timetable Update',
        body: message.notification?.body ?? 'Your timetable has been updated',
      );
    }
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) {
      // Web notifications are handled by the service worker
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'timetable_channel',
      'Timetable Notifications',
      channelDescription: 'Notifications for timetable updates',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: payload,
    );
  }

  static Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
  }

  static Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
  }

  static Future<String?> getToken() async {
    if (kIsWeb) {
      return await _messaging.getToken(
        vapidKey: 'YOUR_VAPID_KEY_HERE', // You'll need to generate this in Firebase Console
      );
    } else {
      return await _messaging.getToken();
    }
  }

  static Future<void> sendNotificationToRole(
    String role,
    String title,
    String body,
  ) async {
    await _firestore.collection('notifications').add({
      'title': title,
      'body': body,
      'targetRole': role,
      'timestamp': FieldValue.serverTimestamp(),
      'read': false,
    });
  }

  static Future<void> sendNotificationToUser(
    String userId,
    String title,
    String body,
  ) async {
    await _firestore.collection('notifications').add({
      'title': title,
      'body': body,
      'targetUserId': userId,
      'timestamp': FieldValue.serverTimestamp(),
      'read': false,
    });
  }
}