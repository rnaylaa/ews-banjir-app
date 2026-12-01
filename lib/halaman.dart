import 'package:material_ui/material_ui.dart';
import 'pages/beranda_page.dart';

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
    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      body: const Center(
        child: Text('Notifikasi', style: TextStyle(color: Colors.white, fontSize: 20)),
      ),
    );
  }
}

class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      body: const Center(
        child: Text('Pengaturan', style: TextStyle(color: Colors.white, fontSize: 20)),
      ),
    );
  }
}
