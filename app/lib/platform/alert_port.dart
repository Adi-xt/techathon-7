import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Abstraction for OS-level local notifications (§10 Layer 2).
abstract class AlertPort {
  Future<void> initialize();
  Future<void> notifyAttentionNeeded({
    required String batchId,
    required String batchName,
    required int conflictCount,
    required int attentionCount,
  });
  Future<void> clearBatchNotification(String batchId);
}

class LocalAlertPort implements AlertPort {
  LocalAlertPort({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings: initSettings);

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    _initialized = true;
  }

  @override
  Future<void> notifyAttentionNeeded({
    required String batchId,
    required String batchName,
    required int conflictCount,
    required int attentionCount,
  }) async {
    if (kIsWeb) return;
    await initialize();
    final id = batchId.hashCode & 0x7FFFFFFF;
    const androidDetails = AndroidNotificationDetails(
      'jalsaakshi_alerts',
      'Handover Conflicts & Referrals',
      channelDescription:
          'Persistent alerts when a water sample needs supervisor attention.',
      importance: Importance.high,
      priority: Priority.high,
      ongoing: true,
      autoCancel: false,
    );
    await _plugin.show(
      id: id,
      title: 'JalSaakshi: $batchName needs attention',
      body: conflictCount > 0
          ? '$conflictCount label conflict(s), $attentionCount total sample(s) unresolved.'
          : '$attentionCount sample(s) require supervisor review.',
      notificationDetails: const NotificationDetails(android: androidDetails),
    );
  }

  @override
  Future<void> clearBatchNotification(String batchId) async {
    if (kIsWeb) return;
    final id = batchId.hashCode & 0x7FFFFFFF;
    await _plugin.cancel(id: id);
  }
}

class NoopAlertPort implements AlertPort {
  final List<({String batchId, String batchName, int conflicts, int attention})>
      sent = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> notifyAttentionNeeded({
    required String batchId,
    required String batchName,
    required int conflictCount,
    required int attentionCount,
  }) async {
    sent.add((
      batchId: batchId,
      batchName: batchName,
      conflicts: conflictCount,
      attention: attentionCount,
    ));
  }

  @override
  Future<void> clearBatchNotification(String batchId) async {}
}
