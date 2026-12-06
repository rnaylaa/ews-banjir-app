import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';

import 'controllers/beranda_controller.dart';
import 'halaman.dart';
import 'pages/riwayat_level_air_page.dart';
import 'splash_screen.dart';
import 'widgets/bottom_nav_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF090D16),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  // edgeToEdge: biarkan konten mengisi penuh tanpa status bar fullscreen.
  // Notum: status bar (jam, baterai, sinyal) tetap kelihatan kalau
  // SystemUiOverlayStyle tidak disembunyikan.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF090D16),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  Get.put(BerandaController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EWS Bok Malang',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090D16),
        fontFamily: 'Roboto',
      ),
      home: SplashScreen(
        onMulaiPantauPressed: (context) {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const ShellScreen()));
        },
      ),
    );
  }
}

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      BerandaScreen(
        onRiwayatTap: () {
          setState(() {
            _selectedIndex = 1;
          });
        },
        onNotifikasiTap: () {
          setState(() {
            _selectedIndex = 2;
          });
        },
      ),
      RiwayatLevelAirPage(
        // Tidak pakai navigasi internal (shell punya BottomNavBar sendiri)
        showBottomNav: false,
        onNavigationTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
      NotifikasiScreen(),
      PengaturanScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: BottomNavBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        ),
      ),
    );
  }
}
