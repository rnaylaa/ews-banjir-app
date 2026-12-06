import 'package:material_ui/material_ui.dart';

import 'beranda_styles.dart';
import 'oktagon_seru_ikon.dart';

class BerandaOfflineView extends StatelessWidget {
  const BerandaOfflineView({
    super.key,
    this.lokasi = 'Bok Malang, Kali Piring',
    required this.statusTerakhir,
    required this.jarakTerakhirCm,
    required this.waktuTerakhir,
    required this.warnaStatusTerakhir,
    required this.onCobaLagi,
  });

  final String lokasi;
  final String statusTerakhir;
  final double jarakTerakhirCm;
  final String waktuTerakhir;
  final Color warnaStatusTerakhir;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: 16),
          _bannerOffline(),
          const SizedBox(height: 16),
          _kartuTanpaInternet(),
          const SizedBox(height: 16),
          _kartuDataTerakhir(),
        ],
      ),
    );
  }

  Widget _header() {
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
                lokasi,
                style: teksPoppins(
                  color: Colors.white,
                  size: 22,
                  weight: FontWeight.w700,
                ).copyWith(height: 1.25),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 60,
          height: 58,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                bottom: 0,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: dekorasiKartu(),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: berandaDanger,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '2',
                    style: teksPoppins(
                      color: Colors.white,
                      size: 11,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bannerOffline() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [berandaOfflineBannerStart, berandaOfflineBannerEnd],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: berandaCyan.withValues(alpha: 0.20)),
      ),
      child: Text(
        waktuTerakhir.isEmpty
            ? 'Anda sedang offline. Tidak ada data terakhir yang tercatat.'
            : 'Anda sedang offline. Menampilkan data terakhir pukul $waktuTerakhir',
        style: teksPoppins(
          color: berandaWarning,
          size: 13,
        ).copyWith(height: 1.45),
      ),
    );
  }

  Widget _kartuTanpaInternet() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: dekorasiKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const OktagonSeruIkon(size: 38, warna: berandaWarning),
          const SizedBox(height: 18),
          Text(
            'Tidak ada internet',
            style: teksPoppins(
              color: Colors.white,
              size: 24,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Periksa Wi-Fi atau data seluler Anda. '
            'Pemantauan langsung membutuhkan koneksi internet.',
            style: teksPoppins(
              color: berandaDescription,
              size: 15,
            ).copyWith(height: 1.5),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: onCobaLagi,
              style: ElevatedButton.styleFrom(
                backgroundColor: berandaCyan,
                foregroundColor: berandaBackground,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Coba lagi',
                style: teksPoppins(
                  color: berandaBackground,
                  size: 15,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuDataTerakhir() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: dekorasiKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            waktuTerakhir.isEmpty
                ? 'Data terakhir · tidak tercatat'
                : 'Data terakhir · $waktuTerakhir',
            style: teksPoppins(color: berandaDescription, size: 13),
          ),
          const SizedBox(height: 10),
          Text(
            '✓ $statusTerakhir · jarak ${jarakTerakhirCm.round()} cm',
            style: teksPoppins(
              color: warnaStatusTerakhir,
              size: 30,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Bukan kondisi real-time. Jangan gunakan data lama '
            'untuk menilai keamanan sungai.',
            style: teksPoppins(
              color: berandaWarning,
              size: 13,
            ).copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
