import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Mengatur notifikasi lokal aplikasi JajanYuk.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const int _timerNotificationId = 1;

  // Menyiapkan plugin notifikasi (dipanggil sekali di main.dart).
  Future<void> init() async {
    if (_initialized) return;

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (error) {
      debugPrint('Notifikasi gagal disiapkan: $error');
    }
  }

  // Meminta izin notifikasi (wajib untuk Android 13 ke atas).
  Future<void> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  // Menampilkan notifikasi saat timer memasak selesai.
  Future<void> showTimerFinished(String recipeName) async {
    if (!_initialized) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'jajanyuk_timer',
        'Timer Masak',
        channelDescription: 'Notifikasi saat timer memasak selesai',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
    );

    await _plugin.show(
      id: _timerNotificationId,
      title: '⏰ Timer selesai!',
      body: '$recipeName sudah siap dicek.',
      notificationDetails: details,
    );
  }
}