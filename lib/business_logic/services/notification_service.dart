import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AppNotificationItem {
  final String id;
  final String title;
  final String message;
  final String time;
  final String type; // 'reminder', 'approval', 'info'
  bool isRead;

  AppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    this.isRead = false,
  });
}

class NotificationService extends ChangeNotifier {
  FirebaseMessaging? _messaging;
  String? _fcmToken;

  final List<AppNotificationItem> _notifications = [
    AppNotificationItem(
      id: 'NOTIF-001',
      title: 'Pengingat Batas Tenggat KPI',
      message: 'KPI "Dokumentasi Arsitektur Three-Layer" telah mencapai 100% target!',
      time: '10 menit yang lalu',
      type: 'reminder',
    ),
    AppNotificationItem(
      id: 'NOTIF-002',
      title: 'Pengajuan Evaluasi Baru',
      message: 'Ahmad Rizki telah mengajukan evaluasi kinerja untuk Siklus Semester 1 2026.',
      time: '1 jam yang lalu',
      type: 'approval',
    ),
    AppNotificationItem(
      id: 'NOTIF-003',
      title: 'Siklus Penilaian Dibuka',
      message: 'Siklus Semester 1 2026 telah aktif. Harap perbarui progres KPI Anda secara berkala.',
      time: '1 hari yang lalu',
      type: 'info',
    ),
  ];

  NotificationService() {
    _initFCM();
  }

  String? get fcmToken => _fcmToken;

  Future<void> _initFCM() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _messaging = FirebaseMessaging.instance;
        await _messaging?.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        _fcmToken = await _messaging?.getToken();
        debugPrint('FCM Token: $_fcmToken');

        // Handle foreground notifications
        FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          if (message.notification != null) {
            addNotification(
              title: message.notification!.title ?? 'Notifikasi Baru',
              message: message.notification!.body ?? '',
              type: 'info',
            );
          }
        });
      }
    } catch (e) {
      debugPrint('FCM init notice: $e');
    }
  }

  List<AppNotificationItem> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void addNotification({
    required String title,
    required String message,
    required String type,
  }) {
    _notifications.insert(
      0,
      AppNotificationItem(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        message: message,
        time: 'Baru saja',
        type: type,
      ),
    );
    notifyListeners();
  }
}
