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
      expect(resp.updatedAt, isNull);
      expect(resp.isStale, isFalse);
    });

    test('parses updated_at and is_stale', () {
      final resp = CuacaResponse.fromJson({
        'updated_at': '2026-12-15T02:05:00.000Z',
        'is_stale': true,
        'status_peringatan': 'NORMAL',
      });
      expect(resp.updatedAt, isNotNull);
      expect(resp.updatedAt!.toUtc(), DateTime.utc(2026, 12, 15, 2, 5, 0));
      expect(resp.isStale, isTrue);
    });

    test('ignores malformed updated_at', () {
      final resp = CuacaResponse.fromJson({
        'updated_at': 'not-a-date',
        'status_peringatan': 'NORMAL',
      });
      expect(resp.updatedAt, isNull);
      expect(resp.isStale, isFalse);
    });

    test('parses backend RFC3339 with nanoseconds and +00:00 offset', () {
      final resp = CuacaResponse.fromJson({
        'updated_at': '2026-12-15T02:18:32.800999900+00:00',
        'status_peringatan': 'NORMAL',
      });
      expect(resp.updatedAt, isNotNull);
      expect(
        resp.updatedAt!.toUtc(),
        DateTime.utc(2026, 12, 15, 2, 18, 32, 800, 999),
      );
    });
  });
}
