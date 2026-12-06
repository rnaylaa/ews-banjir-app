import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:ews_banjir_app/services/backend_api.dart';
import 'package:ews_banjir_app/services/notification_service.dart';

RealtimeReading _reading(double jarakCm) =>
    RealtimeReading(jarakCm: jarakCm, status: 'Normal', waktu: '');

void main() {
  tearDown(Get.reset);

  test('Notifikasi tidak langsung muncul saat bahaya < 30 detik', () {
    final service = NotificationService(enabled: false);
    service.checkAndTrigger(_reading(40.0)); // masuk bahaya, < 30 detik
    expect(service.hasSentNotification, isFalse); // belum mengirim
  });

  test('Keluar dari bahaya me-reset state toleransi', () {
    final service = NotificationService(enabled: false);
    service.checkAndTrigger(_reading(40.0));
    service.checkAndTrigger(_reading(80.0)); // kembali normal
    expect(service.hasSentNotification, isFalse);
  });

  test('Konstanta toleransi adalah 30 detik', () {
    expect(NotificationService.toleranceSeconds, const Duration(seconds: 30));
  });
}
