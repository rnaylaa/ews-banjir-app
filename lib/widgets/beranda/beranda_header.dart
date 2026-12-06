import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controllers/beranda_controller.dart';
import 'beranda_styles.dart';

/// Batas "belum dibaca" pada indikator. Angka > batas ini ditampilkan sebagai
/// '9+'.
const int _batasAngkaTunggal = 9;

/// Membaca jumlah notifikasi belum dibaca yang tersimpan di SharedPreferences.
Future<int> jumlahNotifikasiBelumDibaca() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonList = prefs.getStringList('notification_history') ?? const <String>[];
  var count = 0;
  for (final entry in jsonList) {
    try {
      final map = jsonDecode(entry) as Map<String, dynamic>;
      final isRead = map['is_read'] as bool? ?? false;
      if (!isRead) count++;
    } catch (_) {
      // Lewati entri rusak; jangan satu-satunya alasan gagal hitung.
    }
  }
  return count;
}

/// Menyusun label badge: angka asli atau '9+' bila melebihi batas.
String formatJumlahBelumDibaca(int count) {
  if (count <= 0) return '';
  if (count > _batasAngkaTunggal) return '9+';
  return '$count';
}

class BerandaHeader extends StatefulWidget {
  const BerandaHeader({
    super.key,
    required this.controller,
    this.onNotifikasiTap,
  });

  final BerandaController controller;
  final VoidCallback? onNotifikasiTap;

  @override
  State<BerandaHeader> createState() => _BerandaHeaderState();
}

class _BerandaHeaderState extends State<BerandaHeader> {
  int _jumlahBelumDibaca = 0;

  @override
  void initState() {
    super.initState();
    _muatJumlah();
    // Interval 2 detik agar badge menyinkronkan dengan riwayat notifikasi
    // (paling lambat muncul 2 detik setelah notifikasi baru disimpan).
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _muatJumlah());
  }

  late final Timer _timer;

  Future<void> _muatJumlah() async {
    final count = await jumlahNotifikasiBelumDibaca();
    if (!mounted) return;
    if (count != _jumlahBelumDibaca) {
      setState(() => _jumlahBelumDibaca = count);
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jumlahBelumDibaca = _jumlahBelumDibaca;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PEMANTAUAN LEVEL AIR',
                style: teksPoppins(
                  color: berandaMuted,
                  size: 11,
                ).copyWith(letterSpacing: 0.6),
              ),
              const SizedBox(height: 2),
              Text(
                'Bok Malang, Kali Piring',
                style: teksPoppins(
                  color: Colors.white,
                  size: 20,
                  weight: FontWeight.w700,
                ).copyWith(height: 1.25),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Obx(() {
                final online = widget.controller.isSensorOnline.value;
                final color = online
                    ? const Color(0xFF2DD4A0)
                    : const Color(0xFFFF6B73);
                return Tooltip(
                  message: 'Ketuk untuk muat ulang data realtime',
                  child: InkWell(
                    onTap: widget.controller.cobaLagi,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            online ? 'Sensor Online' : 'Sensor Offline',
                            style: teksPoppins(color: berandaMuted, size: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _NotificationButton(
          onNotifikasiTap: widget.onNotifikasiTap ?? () {},
          jumlahBelumDibaca: jumlahBelumDibaca,
        ),
      ],
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({
    required this.onNotifikasiTap,
    this.jumlahBelumDibaca = 0,
  });

  final VoidCallback onNotifikasiTap;
  final int jumlahBelumDibaca;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 58,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: InkWell(
              onTap: onNotifikasiTap,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: berandaCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: berandaBorder),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: _Badge(count: jumlahBelumDibaca),
          ),
        ],
      ),
    );
  }
}

/// Badge merah jumlah notifikasi belum dibaca. Tersembunyi bila kosong.
class _Badge extends StatelessWidget {
  const _Badge({required this.count});

  /// Jumlah notifikasi belum dibaca.
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    final isOverflow = count > _batasAngkaTunggal;
    final label = formatJumlahBelumDibaca(count);
    return Positioned(
      right: -2,
      top: -2,
      child: Container(
        constraints: BoxConstraints(
          minWidth: 20,
          maxWidth: isOverflow ? 32 : 20,
        ),
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0xFFFF6B73),
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        child: Text(
          label,
          style: teksPoppins(
            color: Colors.white,
            size: isOverflow ? 9 : 11,
            weight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
