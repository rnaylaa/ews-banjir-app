import 'package:flutter_test/flutter_test.dart';

import 'package:ews_banjir_app/models/water_level_model.dart';

void main() {
  group('StatusAir.dariJarak', () {
    test('menggunakan batas bahaya dan siaga dengan tepat', () {
      expect(StatusAir.dariJarak(50.0), StatusAir.bahaya);
      expect(StatusAir.dariJarak(49.99), StatusAir.bahaya);
      expect(StatusAir.dariJarak(100.0), StatusAir.siaga);
      expect(StatusAir.dariJarak(100.01), StatusAir.normal);
      expect(StatusAir.dariJarak(150.0), StatusAir.normal);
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

  test('batas ambang konstan sesuai spesifikasi sensor', () {
    expect(StatusAir.batasSiagaCm, 100.0);
    expect(StatusAir.batasBahayaCm, 50.0);
  });
}
