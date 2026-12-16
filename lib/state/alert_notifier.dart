import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/alert.dart';

/// Posts an alert to the operating system. Faked in tests.
abstract class AlertNotifier {
  Future<void> show(LedgerAlert alert);
}

final alertNotifierProvider =
    Provider<AlertNotifier>((ref) => LocalAlertNotifier());

/// Android/iOS notifications, using the Iponna mark as the Android small icon.
class LocalAlertNotifier implements AlertNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  static const _channelId = 'iponna_alerts';
  static const _channelName = 'Iponna alerts';

  static bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _init() async {
    if (!_supported) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      ),
    );
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  @override
  Future<void> show(LedgerAlert alert) async {
    if (!_supported) return;
    _ready ??= _init();
    await _ready;
    await _plugin.show(
      id: alert.id.hashCode & 0x7fffffff,
      title: alert.title,
      body: alert.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Budget, goal and backup reminders',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          // Amounts stay hidden on the lock screen.
          visibility: NotificationVisibility.private,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
