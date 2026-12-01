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
}
