import 'dart:async';

import 'package:flutter/foundation.dart';

import 'notification_service.dart';

// Mengatur hitung mundur timer memasak.
class TimerService extends ChangeNotifier {
  TimerService._();

  static final TimerService instance = TimerService._();

  Timer? _ticker;
  DateTime? _endTime;

  Duration _total = Duration.zero;
  Duration _remaining = Duration.zero;
  String _label = 'Timer Masak';
  bool _isRunning = false;

  Duration get total => _total;
  Duration get remaining => _remaining;
  String get label => _label;
  bool get isRunning => _isRunning;
  bool get isFinished => _total > Duration.zero && _remaining == Duration.zero;

  // Nilai 0.0 sampai 1.0 untuk indikator lingkaran.
  double get progress {
    if (_total.inSeconds == 0) return 0;
    return 1 - (_remaining.inSeconds / _total.inSeconds);
  }

  // Mengatur durasi timer baru (belum berjalan).
  void setTimer(Duration duration, {String? label}) {
    _ticker?.cancel();
    _total = duration;
    _remaining = duration;
    _isRunning = false;
    if (label != null) _label = label;
    notifyListeners();
  }

  // Mulai atau lanjutkan timer.
  Future<void> start() async {
    if (_isRunning || _remaining <= Duration.zero) return;

    await NotificationService.instance.requestPermission();

    _endTime = DateTime.now().add(_remaining);
    _isRunning = true;
    _ticker?.cancel();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
          (_) => _tick(),
    );
    notifyListeners();
  }

  // Menjeda timer.
  void pause() {
    if (!_isRunning) return;
    _ticker?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  // Mengembalikan timer ke durasi awal.
  void reset() {
    _ticker?.cancel();
    _isRunning = false;
    _remaining = _total;
    notifyListeners();
  }

  void _tick() {
    final endTime = _endTime;
    if (endTime == null) return;

    // Sisa waktu dihitung dari jam selesai agar tetap akurat.
    final left = endTime.difference(DateTime.now());

    if (left <= Duration.zero) {
      _remaining = Duration.zero;
      _ticker?.cancel();
      _isRunning = false;
      NotificationService.instance.showTimerFinished(_label);
    } else {
      _remaining = Duration(seconds: left.inSeconds + 1);
    }

    notifyListeners();
  }
}