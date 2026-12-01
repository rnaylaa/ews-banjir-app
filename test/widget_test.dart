import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ews_banjir_app/controllers/beranda_controller.dart';
import 'package:ews_banjir_app/main.dart';
import 'package:ews_banjir_app/splash_screen.dart';

void main() {
  testWidgets('MyApp menampilkan SplashScreen', (WidgetTester tester) async {
    Get.put(BerandaController(), permanent: true);
    await tester.pumpWidget(const MyApp());

    // Verifikasi judul aplikasi tampil
    expect(find.text('EWS Bok Malang'), findsOneWidget);

    // Verifikasi tombol "Mulai Pantau" tersedia
    expect(find.text('Mulai Pantau'), findsOneWidget);

    // Tap tombol "Mulai Pantau" harus bisa tanpa error
    await tester.tap(find.text('Mulai Pantau'));
    await tester.pump();
  });

  testWidgets('SplashScreen merender logo & subtitle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    // Subtitle info peringatan dini
    expect(find.text('Peringatan Dini Banjir Real-Time'), findsOneWidget);

    // Info lokasi
    expect(find.text('Kali Piring · Pilangbango'), findsOneWidget);
    expect(find.text('Kota Madiun'), findsOneWidget);
  });

  testWidgets('onMulaiPantauPressed terpanggil saat tombol ditekan', (
    WidgetTester tester,
  ) async {
    var called = false;

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(onMulaiPantauPressed: (context) => called = true),
      ),
    );

    expect(called, isFalse);

    await tester.tap(find.text('Mulai Pantau'));
    await tester.pump();

    expect(called, isTrue);
  });

  testWidgets(
    'siklus Beranda membuka darurat dan mempertahankan navigasi offline',
    (WidgetTester tester) async {
      Get.reset();
      final controller = Get.put(BerandaController());
      addTearDown(Get.reset);

      await tester.pumpWidget(const GetMaterialApp(home: ShellScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('AMAN'));
      await tester.pumpAndSettle();
      expect(controller.statusAir.name, 'siaga');

      await tester.tap(find.text('SIAGA'));
      await tester.pumpAndSettle();
      expect(find.text('PERINGATAN DARURAT'), findsOneWidget);

      await tester.ensureVisible(find.text('Hubungi BPBD sekarang'));
      await tester.tap(find.text('Hubungi BPBD sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Nomor Darurat'), findsOneWidget);
      Get.back<void>();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Saya mengerti, lihat Beranda'));
      await tester.tap(find.text('Saya mengerti, lihat Beranda'));
      await tester.pumpAndSettle();
      expect(controller.statusAir.name, 'bahaya');

      controller.siklusSimulasiStatus();
      await tester.pumpAndSettle();
      expect(find.text('Tidak ada internet'), findsOneWidget);
      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Riwayat'), findsOneWidget);
      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('Pengaturan'), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(controller.statusAir.name, 'normal');
      expect(controller.isOffline.value, isFalse);
      expect(find.text('AMAN'), findsOneWidget);
    },
  );
}
