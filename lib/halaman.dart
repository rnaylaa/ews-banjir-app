import 'package:material_ui/material_ui.dart';
import 'pages/beranda_page.dart';
import 'pages/kontak_darurat_page.dart';
import 'pages/notifikasi_page.dart';
import 'pengaturan_sensor_screen.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({
    super.key,
    this.onRiwayatTap,
    this.onNotifikasiTap,
  });

  final VoidCallback? onRiwayatTap;
  final VoidCallback? onNotifikasiTap;

  @override
  Widget build(BuildContext context) {
    return BerandaPage(
      onRiwayatTap: onRiwayatTap,
      onNotifikasiTap: onNotifikasiTap,
    );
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
          builder: (_) => const PengaturanSensorScreen(showBottomNav: false),
        );
      },
    );
  }
}
