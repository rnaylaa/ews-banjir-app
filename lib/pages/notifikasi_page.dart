import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/notification_store.dart';
import '../widgets/beranda/beranda_styles.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  List<NotificationEvent> _riwayat = const [];
  Timer? _refreshTimer;

  int get _belumDibaca => _riwayat.where((item) => !item.isRead).length;

  @override
  void initState() {
    super.initState();
    _muatRiwayat();
    // Auto-refresh setiap 2 detik agar notifikasi baru langsung muncul
    // di halaman ini tanpa harus buka ulang halaman.
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _muatRiwayat(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _muatRiwayat() async {
    try {
      final data = await NotificationStore.load();
      if (!mounted) return;
      // Jangan timpa isi UI kalau sedang membuka detail (hindari flicker).
      if (!mounted) return;
      setState(() => _riwayat = data);
    } catch (_) {
      // Ignore
    }
  }

  void _tandaiSemuaDibaca() {
    setState(() {
      for (final item in _riwayat) {
        item.isRead = true;
      }
    });
  }

  void _bukaDetail(NotificationEvent item) {
    setState(() => item.isRead = true);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: berandaCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: teksPoppins(
                  color: Colors.white,
                  size: 18,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.body,
                style: teksPoppins(color: berandaDescription, size: 14),
              ),
              const SizedBox(height: 8),
              Text(
                'Waktu: ${item.waktu}',
                style: teksPoppins(color: berandaMuted, size: 12),
              ),
              if (item.jarakCm > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'Jarak Sensor: ${item.jarakCm.round()} cm',
                  style: teksPoppins(color: berandaCyan, size: 13),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: berandaBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TETAP TERINFORMASI',
                style: teksPoppins(
                  color: berandaMuted,
                  size: 10,
                  weight: FontWeight.w500,
                ).copyWith(letterSpacing: 0.6),
              ),
              const SizedBox(height: 2),
              Text(
                'Notifikasi',
                style: teksPoppins(
                  color: const Color(0xFFEDF3FF),
                  size: 25,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _belumDibaca == 0
                        ? 'Semua sudah dibaca'
                        : '$_belumDibaca belum dibaca',
                    style: teksPoppins(color: berandaMuted, size: 12),
                  ),
                  if (_belumDibaca > 0)
                    TextButton(
                      onPressed: _tandaiSemuaDibaca,
                      style: TextButton.styleFrom(
                        foregroundColor: berandaCyan,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(40, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Tandai dibaca',
                        style: teksPoppins(
                          color: berandaCyan,
                          size: 12,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (_riwayat.isEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Belum ada riwayat peringatan',
                      style: teksPoppins(
                        color: const Color(0xFFEDF3FF),
                        size: 13,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF103046),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Data di atas otomatis tersimpan saat notifikasi bahaya atau kembali aman muncul.',
                        style: teksPoppins(color: const Color(0xFF9BDAF3), size: 12),
                      ),
                    ),
                  ],
                )
              else
                for (final item in _riwayat) ...[
                  _NotifikasiCard(item: item, onTap: () => _bukaDetail(item)),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotifikasiCard extends StatelessWidget {
  const _NotifikasiCard({required this.item, required this.onTap});

  final NotificationEvent item;
  final VoidCallback onTap;

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Bahaya':
        return berandaDanger;
      case 'Siaga':
        return berandaWarning;
      default:
        return berandaSuccess;
    }
  }

  IconData _ikonStatus(String status) {
    switch (status) {
      case 'Bahaya':
        return Icons.error_outline_rounded;
      case 'Siaga':
        return Icons.warning_amber_rounded;
      default:
        return Icons.check_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0F192B),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: item.isRead ? berandaBorder : const Color(0xFF2F4A68),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _warnaStatus(item.status).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(_ikonStatus(item.status),
                    color: _warnaStatus(item.status), size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: teksPoppins(
                        color: const Color(0xFFEDF3FF),
                        size: 14,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.body,
                      style: teksPoppins(color: berandaDescription, size: 11.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.waktu,
                      style: teksPoppins(color: berandaMuted, size: 10),
                    ),
                  ],
                ),
              ),
              if (!item.isRead)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: berandaCyan,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
