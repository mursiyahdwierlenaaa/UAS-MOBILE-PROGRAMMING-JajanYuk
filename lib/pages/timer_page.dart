import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../services/timer_service.dart';

class TimerPage extends StatefulWidget {
  // Durasi awal (menit) dan nama resep, diisi jika dibuka dari Detail Resep.
  final int? initialMinutes;
  final String? label;

  const TimerPage({
    super.key,
    this.initialMinutes,
    this.label,
  });

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> {
  final TimerService _timer = TimerService.instance;

  // Pilihan cepat durasi (menit). 1 menit untuk mencoba notifikasi.
  static const List<int> _presets = [1, 5, 10, 15, 30, 60];

  @override
  void initState() {
    super.initState();

    // Diatur setelah halaman tampil, agar tidak bentrok dengan proses build.
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareTimer());
  }

  void _prepareTimer() {
    // Jangan ganggu timer yang sedang berjalan.
    if (_timer.isRunning) return;

    if (widget.initialMinutes != null) {
      _timer.setTimer(
        Duration(minutes: widget.initialMinutes!),
        label: widget.label ?? 'Timer Masak',
      );
    } else if (_timer.total == Duration.zero) {
      _timer.setTimer(
        const Duration(minutes: 15),
        label: 'Timer Masak',
      );
    }
  }

  String _format(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  // Dialog untuk mengisi durasi sendiri.
  Future<void> _setCustomMinutes() async {
    final controller = TextEditingController();

    final minutes = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          title: const Text(
            'Atur Durasi',
            style: TextStyle(
              color: AppColors.maroon,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Durasi (menit)',
              hintText: 'Contoh: 25',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.maroon,
                foregroundColor: AppColors.cream,
              ),
              onPressed: () {
                final value = int.tryParse(controller.text.trim());
                if (value == null || value <= 0) return;
                Navigator.pop(dialogContext, value);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (minutes != null) {
      _timer.setTimer(Duration(minutes: minutes));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.maroon,
        elevation: 0,
        title: const Text(
          'Timer Masak',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: AnimatedBuilder(
        animation: _timer,
        builder: (context, _) {
          final isRunning = _timer.isRunning;
          final isFinished = _timer.isFinished;
          final isPaused = !isRunning &&
              !isFinished &&
              _timer.remaining < _timer.total;

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              Text(
                _timer.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.brown,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 28),

              // Lingkaran hitung mundur.
              Center(
                child: SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: _timer.progress,
                        strokeWidth: 12,
                        backgroundColor:
                        AppColors.lightBrown.withValues(alpha: 0.6),
                        color: AppColors.maroon,
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _format(_timer.remaining),
                              style: const TextStyle(
                                color: AppColors.maroon,
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isFinished
                                  ? 'Selesai! 🎉'
                                  : isRunning
                                  ? 'Sedang berjalan...'
                                  : isPaused
                                  ? 'Dijeda'
                                  : 'Siap dimulai',
                              style: const TextStyle(
                                color: AppColors.brown,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Tombol Mulai / Jeda dan Reset.
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _timer.total == Duration.zero
                          ? null
                          : _timer.reset,
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: const Text('Reset'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.maroon,
                        side: const BorderSide(color: AppColors.maroon),
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isFinished
                          ? null
                          : isRunning
                          ? _timer.pause
                          : _timer.start,
                      icon: Icon(
                        isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        isRunning
                            ? 'Jeda'
                            : isPaused
                            ? 'Lanjutkan'
                            : 'Mulai',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.maroon,
                        foregroundColor: AppColors.cream,
                        elevation: 0,
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Pilihan cepat durasi.
              const Text(
                'Pilih durasi',
                style: TextStyle(
                  color: AppColors.maroon,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ..._presets.map((minutes) {
                    final selected = _timer.total.inMinutes == minutes &&
                        _timer.total.inSeconds % 60 == 0;
                    return ChoiceChip(
                      label: Text('$minutes menit'),
                      selected: selected,
                      onSelected: isRunning
                          ? null
                          : (_) => _timer.setTimer(
                        Duration(minutes: minutes),
                      ),
                      selectedColor: AppColors.maroon,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.brown,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                      showCheckmark: false,
                    );
                  }),
                  ActionChip(
                    avatar: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.maroon,
                    ),
                    label: const Text('Atur sendiri'),
                    onPressed: isRunning ? null : _setCustomMinutes,
                    backgroundColor: Colors.white,
                    labelStyle: const TextStyle(
                      color: AppColors.maroon,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Notifikasi akan muncul saat waktu habis, '
                    'walaupun kamu sedang membuka halaman lain.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.brown.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}