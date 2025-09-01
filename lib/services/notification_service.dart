import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/meeting_model.dart';
import '../models/client_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Request permissions
    await _requestPermissions();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Initialize Firebase messaging
    await _initializeFirebaseMessaging();

    // Set up message handlers
    _setupMessageHandlers();
  }

  Future<void> _requestPermissions() async {
    // Request notification permissions
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }

    // Request local notification permissions (skip on web where permission_handler isn't supported)
    if (!kIsWeb) {
      await Permission.notification.request();
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  Future<void> _initializeFirebaseMessaging() async {
    try {
      // Get FCM token
      final token = await _firebaseMessaging.getToken();
      print('FCM Token: $token');

      // Subscribe to topics
      await _firebaseMessaging.subscribeToTopic('meetings');
      await _firebaseMessaging.subscribeToTopic('clients');
    } catch (e) {
      // On web or unsupported environments, avoid crashing the app
      print('Firebase Messaging init skipped or failed: $e');
    }
  }

  void _setupMessageHandlers() {
    // Handle background messages
    try {
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    } catch (e) {
      // Some platforms may not support background handlers (e.g., web)
      print('Background handler not set: $e');
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification taps
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle local notification tap
    print('Local notification tapped: ${response.payload}');
    // Navigate to appropriate screen based on payload
  }

  void _handleForegroundMessage(RemoteMessage message) {
    print('Got a message whilst in the foreground!');
    print('Message data: ${message.data}');

    if (message.notification != null) {
      print('Message also contained a notification: ${message.notification}');
      _showLocalNotification(message);
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    print('Notification tapped: ${message.data}');
    // Navigate to appropriate screen based on message data
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'meeting_channel',
      'Meeting Notifications',
      channelDescription: 'Notifications for meeting updates',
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
      message.notification?.title ?? 'New Notification',
      message.notification?.body ?? '',
      details,
      payload: message.data.toString(),
    );
  }

  // Meeting reminder notifications
  Future<void> scheduleMeetingReminder(Meeting meeting) async {
    final scheduledTime = meeting.dateTime.subtract(const Duration(minutes: 15));
    
    if (scheduledTime.isAfter(DateTime.now())) {
      const androidDetails = AndroidNotificationDetails(
        'meeting_reminder_channel',
        'Meeting Reminders',
        channelDescription: 'Reminders for upcoming meetings',
        importance: Importance.high,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails();

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.zonedSchedule(
        meeting.hashCode,
        'Meeting Reminder: ${meeting.title}',
        'Your meeting with ${meeting.clientName} starts in 15 minutes',
        tz.TZDateTime.from(scheduledTime, tz.local),
        details,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'meeting_reminder_${meeting.id}',
      );
    }
  }

  // Cancel meeting reminder
  Future<void> cancelMeetingReminder(Meeting meeting) async {
    await _localNotifications.cancel(meeting.hashCode);
  }

  // Show meeting status update
  Future<void> showMeetingStatusUpdate(Meeting meeting, String status) async {
    const androidDetails = AndroidNotificationDetails(
      'meeting_status_channel',
      'Meeting Status Updates',
      channelDescription: 'Updates about meeting status changes',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'Meeting Status Update',
      'Meeting "${meeting.title}" is now $status',
      details,
      payload: 'meeting_status_${meeting.id}',
    );
  }

  // Show new client notification
  Future<void> showNewClientNotification(Client client) async {
    const androidDetails = AndroidNotificationDetails(
      'client_channel',
      'Client Updates',
      channelDescription: 'Notifications about client changes',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'New Client Added',
      '${client.name} from ${client.company} has been added',
      details,
      payload: 'new_client_${client.id}',
    );
  }

  // Show chat message notification
  Future<void> showChatMessageNotification(String meetingTitle, String senderName, String message) async {
    const androidDetails = AndroidNotificationDetails(
      'chat_channel',
      'Chat Messages',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.low,
      priority: Priority.low,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'New Message in $meetingTitle',
      '$senderName: $message',
      details,
      payload: 'chat_message',
    );
  }

  // Subscribe to specific meeting notifications
  Future<void> subscribeToMeeting(String meetingId) async {
    await _firebaseMessaging.subscribeToTopic('meeting_$meetingId');
  }

  // Unsubscribe from specific meeting notifications
  Future<void> unsubscribeFromMeeting(String meetingId) async {
    await _firebaseMessaging.unsubscribeFromTopic('meeting_$meetingId');
  }

  // Subscribe to client notifications
  Future<void> subscribeToClient(String clientId) async {
    await _firebaseMessaging.subscribeToTopic('client_$clientId');
  }

  // Unsubscribe from client notifications
  Future<void> unsubscribeFromClient(String clientId) async {
    await _firebaseMessaging.unsubscribeFromTopic('client_$clientId');
  }

  // Get FCM token
  Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    await _localNotifications.cancelAll();
  }
}

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling a background message: ${message.messageId}');
  // Handle background messages here
}
