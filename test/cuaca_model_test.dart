import 'package:flutter_test/flutter_test.dart';

import 'package:ews_banjir_app/models/cuaca_model.dart';

void main() {
  group('CuacaResponse.fromJson', () {
    test('parses flat Firebase payload (ews_cuaca)', () {
      final resp = CuacaResponse.fromJson({
        'status_peringatan': 'NORMAL',
        'pesan_peringatan': 'Kondisi AMAN.',
        'deskripsi_cuaca': 'Cerah Berawan',
        'curah_hujan': 0.3,
        'suhu': 33.0,
        'prakiraan_24_jam': [
          {'waktu': '13:00', 'deskripsi': 'Cerah Berawan', 'suhu': 33.0},
          {'waktu': '16:00', 'deskripsi': 'Berawan', 'suhu': 29.0},
        ],
      });
      expect(resp.deskripsiCuaca, 'Cerah Berawan');
      expect(resp.suhu, 33.0);
      expect(resp.curahHujan, 0.3);
      expect(resp.prakiraan24Jam.length, 2);
      expect(resp.prakiraan24Jam[0].waktu, '13:00');
      expect(resp.prakiraan24Jam[1].waktu, '16:00');
      expect(resp.prakiraan24Jam[1].deskripsi, 'Berawan');
    });

    test('handles empty response gracefully', () {
      final resp = CuacaResponse.fromJson({
        'status_peringatan': 'NORMAL',
        'ringkasan_wilayah': {
          'tengah': {
            'curah_hujan_saat_ini': 0.0,
          },
        },
      });
      expect(resp.deskripsiCuaca, 'Cerah Berawan');
      expect(resp.prakiraan24Jam, isEmpty);
    });
  });
}
