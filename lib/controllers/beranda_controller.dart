import 'package:get/get.dart';

import '../models/water_level_model.dart';
import '../widgets/beranda/peringatan_darurat_page.dart';

class BerandaController extends GetxController {
  final RxDouble ketinggianAir = 85.0.obs;
  final RxDouble lajuPerubahan = 0.0.obs;
  final RxDouble batasSiaga = 120.0.obs;
  final RxDouble batasBahaya = 160.0.obs;
  final RxBool isSensorOnline = true.obs;
  final RxBool isOffline = false.obs;
  final RxDouble selisihDiAtasBahayaCm = 0.0.obs;
  final RxList<double> tren6Jam = <double>[
    72.0,
    74.0,
    78.0,
    76.0,
    80.0,
    83.0,
    85.0,
  ].obs;

  StatusAir get statusAir => StatusAir.dariKetinggian(ketinggianAir.value);

  void siklusSimulasiStatus() {
    if (isOffline.value) {
      cobaLagi();
      return;
    }

    switch (statusAir) {
      case StatusAir.normal:
        setSimulasiStatus(StatusAir.siaga);
      case StatusAir.siaga:
        setSimulasiStatus(StatusAir.bahaya);
        Get.to<void>(
          () => PeringatanDaruratScreen(
            tinggiCm: ketinggianAir.value,
            selisihDiAtasBahayaCm: selisihDiAtasBahayaCm.value,
            sensorOnline: isSensorOnline.value,
          ),
        );
      case StatusAir.bahaya:
        isOffline.value = true;
        isSensorOnline.value = false;
    }
  }

  void setSimulasiStatus(StatusAir status) {
    final (ketinggian, laju, tren) = switch (status) {
      StatusAir.normal => (
        85.0,
        0.0,
        <double>[82.0, 82.0, 83.0, 83.0, 84.0, 84.0, 85.0],
      ),
      StatusAir.siaga => (
        140.0,
        6.0,
        <double>[96.0, 101.0, 108.0, 116.0, 124.0, 132.0, 140.0],
      ),
      StatusAir.bahaya => (
        175.0,
        9.0,
        <double>[95.0, 101.0, 112.0, 126.0, 143.0, 160.0, 175.0],
      ),
    };

    ketinggianAir.value = ketinggian;
    selisihDiAtasBahayaCm.value = ketinggian >= batasBahaya.value
        ? ketinggian - batasBahaya.value
        : 0;
    lajuPerubahan.value = laju;
    tren6Jam.assignAll(tren);
    isOffline.value = false;
    isSensorOnline.value = true;
  }

  void cobaLagi() {
    setSimulasiStatus(StatusAir.normal);
  }
}
