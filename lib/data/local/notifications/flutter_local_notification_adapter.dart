import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../../domain/services/local_notification_adapter.dart';

class FlutterLocalNotificationAdapter implements LocalNotificationAdapter {
  FlutterLocalNotificationAdapter({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();

    final androidGranted = await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    if (androidGranted != null) {
      return androidGranted;
    }

    final iosGranted = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: false, sound: true);
    if (iosGranted != null) {
      return iosGranted;
    }

    final macGranted = await _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: false, sound: true);
    if (macGranted != null) {
      return macGranted;
    }

    return true;
  }

  @override
  Future<void> schedule(ScheduledLocalNotification notification) async {
    await _ensureInitialized();
    await cancel(notification.id);

    final details = NotificationDetails(
      android: const AndroidNotificationDetails(
        'lunabloom_private_reminders',
        'Private reminders',
        channelDescription: 'Neutral LunaBloom reminder notifications.',
        visibility: NotificationVisibility.private,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: const DarwinNotificationDetails(presentBadge: false),
      macOS: const DarwinNotificationDetails(presentBadge: false),
      linux: const LinuxNotificationDetails(),
      windows: const WindowsNotificationDetails(
        scenario: WindowsNotificationScenario.reminder,
      ),
    );

    try {
      await _plugin.zonedSchedule(
        id: notification.id,
        title: notification.title,
        body: notification.body,
        scheduledDate: timezone.TZDateTime.from(
          notification.scheduledAt,
          timezone.local,
        ),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: notification.kind.name,
        matchDateTimeComponents: notification.repeatsDaily
            ? DateTimeComponents.time
            : null,
      );
    } on UnimplementedError {
      // Some desktop notification backends do not support scheduled delivery.
      // The adapter remains local-only and simply avoids unsafe fallback pushes.
    }
  }

  @override
  Future<void> cancel(int id) async {
    await _ensureInitialized();
    await _plugin.cancel(id: id);
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }

    timezone_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        linux: LinuxInitializationSettings(defaultActionName: 'Open'),
        windows: WindowsInitializationSettings(
          appName: 'LunaBloom',
          appUserModelId: 'LunaBloom.LocalReminders',
          guid: '2db8a021-8ee7-4288-b56e-2f8fdd0ed1e5',
        ),
      ),
    );
    _initialized = true;
  }
}
