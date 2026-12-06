import 'package:material_ui/material_ui.dart';
import 'pages/beranda_page.dart';
import 'pages/kontak_darurat_page.dart';
import 'pages/notifikasi_page.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key, this.onRiwayatTap});

  final VoidCallback? onRiwayatTap;

  @override
  Widget build(BuildContext context) {
    return BerandaPage(onRiwayatTap: onRiwayatTap);
  }
}

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      body: const Center(
        child: Text('Riwayat', style: TextStyle(color: Colors.white, fontSize: 20)),
      ),
    );
  }
}

class NotifikasiScreen extends StatelessWidget {
  const NotifikasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const NotifikasiPage();
  }
}

class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        if (settings.name == '/kontak-darurat') {
          return MaterialPageRoute<void>(
            builder: (_) => const KontakDaruratPage(),
          );
        }
        return MaterialPageRoute<void>(
          builder: (_) => const _PengaturanHome(),
        );
      },
    );
  }
}

class _PengaturanHome extends StatelessWidget {
  const _PengaturanHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PENGATURAN',
                style: TextStyle(
                  color: Color(0xFF9EAFC9),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Pengaturan',
                style: TextStyle(
                  color: Color(0xFFEDF3FF),
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              Material(
                color: const Color(0xFF111B2E),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed('/kontak-darurat'),
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Icon(
                          Icons.phone_in_talk_outlined,
                          color: Color(0xFF36C6F4),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kontak Darurat',
                                style: TextStyle(
                                  color: Color(0xFFEDF3FF),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Atur nomor BPBD dan pengurus RT',
                                style: TextStyle(
                                  color: Color(0xFF9EAFC9),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: Color(0xFF36C6F4)),
                      ],
                    ),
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
