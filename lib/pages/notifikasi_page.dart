import 'package:material_ui/material_ui.dart';

import '../widgets/beranda/beranda_styles.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  final List<_Peringatan> _peringatan = _buatContohPeringatan();

  int get _belumDibaca => _peringatan.where((item) => !item.dibaca).length;

  void _tandaiSemuaDibaca() {
    setState(() {
      for (final item in _peringatan) {
        item.dibaca = true;
      }
    });
  }

  void _bukaPeringatan(_Peringatan item) {
    setState(() => item.dibaca = true);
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
                item.judul,
                style: teksPoppins(
                  color: Colors.white,
                  size: 18,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.detail,
                style: teksPoppins(color: berandaDescription, size: 14),
              ),
              const SizedBox(height: 16),
              Text(
                item.saran,
                style: teksPoppins(color: berandaCyan, size: 13),
              ),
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
              Text(
                'Contoh riwayat peringatan',
                style: teksPoppins(
                  color: const Color(0xFFEDF3FF),
                  size: 13,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              for (final item in _peringatan) ...[
                _PeringatanCard(item: item, onTap: () => _bukaPeringatan(item)),
                const SizedBox(height: 12),
              ],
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
                  'Data di atas masih contoh. Hubungkan sumber sensor dan '
                  'layanan peringatan untuk mengirim notifikasi otomatis.',
                  style: teksPoppins(color: const Color(0xFF9BDAF3), size: 12),
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => _bukaPeringatan(_peringatan.last),
                style: TextButton.styleFrom(
                  foregroundColor: berandaCyan,
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: Text(
                  'Contoh peringatan darurat',
                  style: teksPoppins(
                    color: berandaCyan,
                    size: 12,
                    weight: FontWeight.w500,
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

class _Peringatan {
  _Peringatan({
    required this.judul,
    required this.ringkasan,
    required this.waktu,
    required this.detail,
    required this.saran,
    required this.warna,
    required this.ikon,
    this.dibaca = false,
  });

  final String judul;
  final String ringkasan;
  final String waktu;
  final String detail;
  final String saran;
  final Color warna;
  final IconData ikon;
  bool dibaca;
}

List<_Peringatan> _buatContohPeringatan() => [
  _Peringatan(
    judul: 'Air dalam batas normal',
    ringkasan: '85 cm · Air kembali aman.',
    waktu: '09.41 · Baru saja',
    detail: 'Contoh pembaruan tinggi air: 85 cm, kondisi kembali normal.',
    saran: 'Tetap pantau perubahan tinggi air di sekitar Anda.',
    warna: berandaSuccess,
    ikon: Icons.check_rounded,
  ),
  _Peringatan(
    judul: 'Air mulai naik',
    ringkasan: '140 cm · Tetap waspada.',
    waktu: '08.25 · 1 jam lalu',
    detail: 'Contoh peringatan siaga saat tinggi air mencapai 140 cm.',
    saran: 'Siapkan kebutuhan penting dan ikuti informasi petugas setempat.',
    warna: berandaWarning,
    ikon: Icons.warning_amber_rounded,
  ),
  _Peringatan(
    judul: 'Bahaya! Potensi banjir',
    ringkasan: '175 cm · Jauhi bantaran sungai.',
    waktu: '07.10 · 2 jam lalu',
    detail: 'Contoh peringatan bahaya saat tinggi air mencapai 175 cm.',
    saran: 'Menjauh dari sungai dan segera menuju tempat yang lebih tinggi.',
    warna: berandaDanger,
    ikon: Icons.error_outline_rounded,
    dibaca: true,
  ),
];

class _PeringatanCard extends StatelessWidget {
  const _PeringatanCard({required this.item, required this.onTap});

  final _Peringatan item;
  final VoidCallback onTap;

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
              color: item.dibaca ? berandaBorder : const Color(0xFF2F4A68),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.warna.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(item.ikon, color: item.warna, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.judul,
                      style: teksPoppins(
                        color: const Color(0xFFEDF3FF),
                        size: 14,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.ringkasan,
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
              if (!item.dibaca)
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
