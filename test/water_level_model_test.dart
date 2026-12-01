import 'package:ews_banjir_app/controllers/beranda_controller.dart';
import 'package:ews_banjir_app/models/water_level_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StatusAir.dariKetinggian', () {
    test('menggunakan batas normal dan siaga dengan tepat', () {
      expect(StatusAir.dariKetinggian(119.99), StatusAir.normal);
      expect(StatusAir.dariKetinggian(120), StatusAir.siaga);
      expect(StatusAir.dariKetinggian(159.99), StatusAir.siaga);
      expect(StatusAir.dariKetinggian(160), StatusAir.bahaya);
    });

    test('menyediakan judul, deskripsi, dan warna status', () {
      expect(StatusAir.normal.judul, 'AMAN');
      expect(StatusAir.normal.warnaHex, '#2DD4A0');
      expect(StatusAir.siaga.judul, 'SIAGA');
      expect(StatusAir.siaga.warnaHex, '#FFC43D');
      expect(StatusAir.bahaya.judul, 'BAHAYA');
      expect(StatusAir.bahaya.warnaHex, '#FF6B73');
      expect(StatusAir.normal.deskripsiPeringatan, isNotEmpty);
      expect(StatusAir.siaga.deskripsiPeringatan, isNotEmpty);
      expect(StatusAir.bahaya.deskripsiPeringatan, isNotEmpty);
    });
  });

  test('setSimulasiStatus mengubah status dan titik tren terakhir', () {
    final controller = BerandaController();
    expect(controller.selisihDiAtasBahayaCm.value, 0);

    controller.setSimulasiStatus(StatusAir.normal);
    expect(controller.statusAir, StatusAir.normal);
    expect(controller.ketinggianAir.value, 85.0);
    expect(controller.selisihDiAtasBahayaCm.value, 0);
    expect(controller.lajuPerubahan.value, 0.0);
    expect(controller.tren6Jam, [82, 82, 83, 83, 84, 84, 85]);

    controller.setSimulasiStatus(StatusAir.siaga);
    expect(controller.statusAir, StatusAir.siaga);
    expect(controller.ketinggianAir.value, 140.0);
    expect(controller.lajuPerubahan.value, 6.0);
    expect(controller.tren6Jam, [96, 101, 108, 116, 124, 132, 140]);

    controller.setSimulasiStatus(StatusAir.bahaya);
    expect(controller.statusAir, StatusAir.bahaya);
    expect(controller.ketinggianAir.value, 175.0);
    expect(controller.selisihDiAtasBahayaCm.value, 15);
    expect(controller.lajuPerubahan.value, 9.0);
    expect(controller.tren6Jam, [95, 101, 112, 126, 143, 160, 175]);
  });

  test('cobaLagi mengembalikan status online ke Aman', () {
    final controller = BerandaController()..setSimulasiStatus(StatusAir.bahaya);
    controller.isOffline.value = true;
    controller.isSensorOnline.value = false;

    controller.cobaLagi();

    expect(controller.isOffline.value, isFalse);
    expect(controller.isSensorOnline.value, isTrue);
    expect(controller.statusAir, StatusAir.normal);
    expect(controller.ketinggianAir.value, 85);
    expect(controller.selisihDiAtasBahayaCm.value, 0);
  });
}
