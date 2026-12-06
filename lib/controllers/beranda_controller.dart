import 'dart:async';
import 'package:get/get.dart';

import '../models/water_level_model.dart';
import '../services/backend_api.dart';
import '../services/notification_service.dart';

class BerandaController extends GetxController {
  BerandaController({this.autoStart = true});

  /// Set false di unit/widget test agar tidak memulai polling / network.
  final bool autoStart;

  final BackendApi _api = BackendApi();
  late final NotificationService _notifService;

  // Data realtime dari Firebase ews_realtime
  final RxDouble jarakSensor = 0.0.obs;
  final Rx<double?> levelBaterai = Rx<double?>(null);
  final RxString statusText = 'Normal'.obs;
  final RxString waktuTerakhir = ''.obs;
  final RxBool isSensorOnline = true.obs;
  final RxBool isOffline = false.obs;
  final RxBool sedangMemuat = false.obs;
  final RxString panelSurya = ''.obs;
  final RxDouble wifiRssi = double.nan.obs;

  // Ambang batas (jarak cm) - selaras dengan model & backend
  static const double batasSiagaCm = 100.0;
  static const double batasBahayaCm = 50.0;

  // Tren jarak sensor dari processed_data (terlama -> terbaru)
  final RxList<double> tren6Jam = <double>[].obs;

  Timer? _timer;

  StatusAir get statusAir => StatusAir.dariJarak(jarakSensor.value);

  @override
  void onInit() {
    super.onInit();
    _notifService = Get.put(NotificationService(enabled: autoStart));
    if (autoStart) {
      muatRealtime();
      // Polling tiap 10 detik agar beranda selalu sinkron dengan ews_realtime
      _timer = Timer.periodic(
        const Duration(seconds: 10),
        (_) => muatRealtime(menandaiMemuat: false),
      );
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> muatRealtime({bool menandaiMemuat = true}) async {
    if (menandaiMemuat) sedangMemuat.value = true;
    try {
      final reading = await _api.fetchRealtime();
      jarakSensor.value = reading.jarakCm;
      statusText.value = reading.status;
      waktuTerakhir.value = reading.waktu;
      levelBaterai.value = reading.baterai;
      panelSurya.value = reading.panelSurya ?? '';
      wifiRssi.value = reading.wifiRssi ?? double.nan;
      isOffline.value = false;
      isSensorOnline.value = true;

      _notifService.checkAndTrigger(reading);
      await _muatTrend();
    } catch (_) {
      isOffline.value = true;
      isSensorOnline.value = false;
    } finally {
      if (menandaiMemuat) sedangMemuat.value = false;
    }
  }

  Future<void> _muatTrend() async {
    try {
      final payload = await _api.fetchHistory();
      if (payload.readings.isEmpty) return;
      final points = payload.readings
          .take(7)
          .toList()
          .reversed
          .map((r) => r.level)
          .toList();
      if (points.isNotEmpty) {
        tren6Jam.assignAll(points);
      }
    } catch (_) {
      // Abaikan kegagalan trend; data realtime tetap tampil.
    }
  }

  void cobaLagi() {
    muatRealtime();
  }
}
