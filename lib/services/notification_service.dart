import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import '../models/water_level_model.dart';
import '../services/backend_api.dart';
import '../services/notification_store.dart';

class NotificationService extends GetxController {
  NotificationService({this.enabled = true});

  final bool enabled;
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Konfigurasi Toleransi (Debounce) - Bahaya harus bertahan 30 detik
  static const Duration toleranceSeconds = Duration(seconds: 30);
  StatusAir _statusTerakhir = StatusAir.normal;
  DateTime? _dangerStartTime;
  bool _notifSent = false;

  /// True saat kondisi bahaya sedang di-toleransi (belum/notifikasi belum dikirim).
  bool get isDangerPending => _dangerStartTime != null && !_notifSent;

  /// true jika notifikasi bahaya sudah pernah dikirim dalam siklus bahaya ini.
  bool get hasSentNotification => _notifSent;

  /// Cek apakah halaman Notifikasi sudah menampilkan riwayat ter-update.
  /// Sudah di-handle langsung oleh NotifikasiPage (timer periodic).

  @override
  void onInit() {
    super.onInit();
    if (enabled) {
      _initialize();
    }
  }

  Future<void> _initialize() async {
    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
      );
      await _notificationsPlugin.initialize(settings: settings);
    } catch (_) {
      // Diabaikan di lingkungan test
    }
  }

  /// Cek status sensor dan atur timer debounce jika masuk kondisi Bahaya
  void checkAndTrigger(RealtimeReading reading) {
    if (!enabled) return;
    final statusBaru = StatusAir.dariJarak(reading.jarakCm);

    if (statusBaru == StatusAir.bahaya) {
      if (_statusTerakhir != StatusAir.bahaya) {
        _dangerStartTime ??= DateTime.now();
      }

      // Jika sudah cukup lama (toleransi terpenuhi) dan belum mengirim notifikasi
      if (!_notifSent &&
          _dangerStartTime != null &&
          DateTime.now().difference(_dangerStartTime!) > toleranceSeconds) {
        _sendNotification(
          'PERINGATAN BAHAYA',
          'Jarak air ${reading.jarakCm.round()} cm. Segera menjauh dari bantaran sungai!',
        );
        _notifSent = true;
        _dangerStartTime = null;
        _simpanRiwayat(event: NotificationEvent(
          title: 'PERINGATAN BAHAYA',
          body: 'Jarak air ${reading.jarakCm.round()} cm. Segera menjauh dari bantaran sungai!',
          jarakCm: reading.jarakCm,
          status: 'Bahaya',
          waktu: reading.waktu,
        ));
      }
    } else {
      // Keluar dari bahaya: hanya simpan "Kembali Aman" jika sebelumnya pernah notifikasi
      if (_notifSent) {
        _simpanRiwayat(event: NotificationEvent(
          title: 'Kembali Aman',
          body: 'Jarak air sensor kembali normal. Pantau terus.',
          jarakCm: reading.jarakCm,
          status: 'Normal',
          waktu: reading.waktu,
        ));
      }
      _notifSent = false;
      _dangerStartTime = null;
    }

    _statusTerakhir = statusBaru;
  }

  Future<void> _simpanRiwayat({required NotificationEvent event}) async {
    try {
      await NotificationStore.save(event);
    } catch (e) {
      // Diabaikan: tidak boleh memblokir flow notifikasi kalau gagal simpan.
    }
  }

  Future<void> _sendNotification(String title, String body) async {
    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'ews_alerts',
        'Peringatan Banjir EWS',
        channelDescription: 'Notifikasi otomatis saat sensor mendeteksi Bahaya',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );
      const NotificationDetails notificationDetails =
          NotificationDetails(android: androidDetails);
      await _notificationsPlugin.show(
        id: 1,
        title: title,
        body: body,
        notificationDetails: notificationDetails,
      );
    } catch (_) {}
  }
}