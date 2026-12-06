import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ews_banjir_app/pages/kontak_darurat_page.dart';
import 'package:ews_banjir_app/pages/notifikasi_page.dart';
import 'package:ews_banjir_app/services/notification_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('notifikasi dapat ditandai sudah dibaca', (
    WidgetTester tester,
  ) async {
    final event = NotificationEvent(
      title: 'Test Notif',
      body: 'Body test',
      jarakCm: 40,
      status: 'Bahaya',
      waktu: '10.00',
      isRead: false,
    );

    SharedPreferences.setMockInitialValues({
      'notification_history': [jsonEncode(event.toJson())],
    });

    await tester.pumpWidget(const MaterialApp(home: NotifikasiPage()));
    await tester.pumpAndSettle();

    expect(find.text('1 belum dibaca'), findsOneWidget);
    await tester.tap(find.text('Tandai dibaca'));
    await tester.pumpAndSettle();

    expect(find.text('Semua sudah dibaca'), findsOneWidget);
    expect(find.text('Tandai dibaca'), findsNothing);
  });

  testWidgets('nomor kontak tersimpan dan tampil kembali', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: KontakDaruratPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Atur nomor ›').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '0812 3456 7890');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('0812 3456 7890'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('emergency_contact_bpbd'), '0812 3456 7890');
  });
}
