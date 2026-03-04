import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tenant_model.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart' as date_utils;

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Initialize notifications
  Future<void> initialize() async {
    // Request permission
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Initialize local notifications
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (details) {},
      );

      // Get FCM token
      String? token = await _messaging.getToken();
      if (token != null) {
        // Save token to Firestore if needed
        print('FCM Token: $token');
      }

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background messages
      FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
    }
  }

  // Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    _showLocalNotification(
      message.notification?.title ?? 'RentFlow',
      message.notification?.body ?? '',
    );
  }

  // Handle background messages
  void _handleBackgroundMessage(RemoteMessage message) {
    // Handle navigation or other actions
    print('Message opened app: ${message.messageId}');
  }

  // Show local notification
  Future<void> _showLocalNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'rentflow_channel',
      'RentFlow Notifications',
      channelDescription: 'Notifications for rent reminders and updates',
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
    );
  }

  // Check and send rent reminders
  Future<void> checkRentReminders(String ownerId) async {
    try {
      // Get all tenants for the owner
      final tenantsSnapshot = await _firestore
          .collection(AppConstants.tenantsCollection)
          .where('ownerId', isEqualTo: ownerId)
          .get();

      final now = DateTime.now();
      final reminderDate = now.add(Duration(days: AppConstants.rentReminderDaysBefore));

      for (var doc in tenantsSnapshot.docs) {
        final tenant = TenantModel.fromMap(doc.id, doc.data());
        final nextDueDate = tenant.getNextDueDate();

        // Check if reminder date matches due date
        if (nextDueDate.year == reminderDate.year &&
            nextDueDate.month == reminderDate.month &&
            nextDueDate.day == reminderDate.day) {
          // Send reminder notification
          await _showLocalNotification(
            'Rent Reminder',
            'Rent for ${tenant.name} is due in ${AppConstants.rentReminderDaysBefore} days',
          );
        }
      }
    } catch (e) {
      print('Error checking rent reminders: $e');
    }
  }

  // Schedule daily reminder check (call this periodically)
  Future<void> scheduleReminderCheck(String ownerId) async {
    await checkRentReminders(ownerId);
  }
}

