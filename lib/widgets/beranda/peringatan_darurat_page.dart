import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import 'beranda_styles.dart';
import 'emergency_button.dart';
import 'oktagon_seru_ikon.dart';

class PeringatanDaruratScreen extends StatelessWidget {
  const PeringatanDaruratScreen({
    super.key,
    this.lokasi = 'Bok Malang, Kali Piring',
    required this.tinggiCm,
    required this.selisihDiAtasBahayaCm,
    this.waktuPembaruan = '07.10',
    this.sensorOnline = true,
  });

  final String lokasi;
  final double tinggiCm;
  final double selisihDiAtasBahayaCm;
  final String waktuPembaruan;
  final bool sensorOnline;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: berandaBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                'PERINGATAN DARURAT',
                style: teksPoppins(
                  color: berandaDanger,
                  size: 12,
                  weight: FontWeight.w600,
                ).copyWith(letterSpacing: 0.8),
              ),
              const SizedBox(height: 22),
              Container(
                width: 104,
                height: 104,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: berandaDanger.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: berandaDanger.withValues(alpha: 0.40),
                  ),
                ),
                child: const OktagonSeruIkon(size: 52, warna: berandaDanger),
              ),
              const SizedBox(height: 22),
              Text(
                'BAHAYA BANJIR',
                textAlign: TextAlign.center,
                style: teksPoppins(
                  color: berandaDanger,
                  size: 30,
                  weight: FontWeight.w700,
                ).copyWith(letterSpacing: 0.5),
              ),
              const SizedBox(height: 8),
              Text(
                lokasi,
                textAlign: TextAlign.center,
                style: teksPoppins(
                  color: Colors.white,
                  size: 16,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    tinggiCm.round().toString(),
                    style: teksPoppins(
                      color: Colors.white,
                      size: 88,
                      weight: FontWeight.w700,
                    ).copyWith(height: 1.1),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'cm',
                    style: teksPoppins(color: berandaDangerLight, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${selisihDiAtasBahayaCm.round()} cm di atas batas Bahaya',
                style: teksPoppins(color: berandaDangerLight, size: 13),
              ),
              const SizedBox(height: 24),
              _kartuLangkah(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () => showEmergencyContactsBottomSheet(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: berandaEmergency,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.phone_in_talk_outlined, size: 20),
                  label: Text(
                    'Hubungi BPBD sekarang',
                    style: teksPoppins(
                      color: Colors.white,
                      size: 15,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Get.back<void>(),
                child: Text(
                  'Saya mengerti, lihat Beranda',
                  style: teksPoppins(color: berandaDescription, size: 13),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pembaruan $waktuPembaruan · Sensor ${sensorOnline ? 'Online' : 'Offline'}',
                style: teksPoppins(color: berandaMuted, size: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartuLangkah() {
    const langkah = [
      'Segera menjauh dari sungai.',
      'Pindah ke tempat lebih tinggi.',
      'Bantu anak-anak dan lansia.',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: berandaDangerCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: berandaDanger.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < langkah.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    '${i + 1}.',
                    style: teksPoppins(
                      color: berandaDanger,
                      size: 15,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    langkah[i],
                    style: teksPoppins(color: Colors.white, size: 15),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
