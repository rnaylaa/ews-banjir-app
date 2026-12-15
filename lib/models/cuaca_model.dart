class CuacaResponse {
  const CuacaResponse({
    required this.statusPeringatan,
    required this.pesanPeringatan,
    required this.deskripsiCuaca,
    required this.curahHujan,
    required this.suhu,
    required this.prakiraan24Jam,
    this.updatedAt,
    this.isStale = false,
  });

  final String statusPeringatan;
  final String pesanPeringatan;
  final String deskripsiCuaca;
  final double curahHujan;
  final double suhu;
  final List<CuacaSlot> prakiraan24Jam;

  /// Waktu sinkronisasi terakhir ke Firebase (UTC, RFC 3339 dari backend).
  final DateTime? updatedAt;

  /// Data BMKG sudah lama (fetch BMKG gagal, pakai cache).
  final bool isStale;

  factory CuacaResponse.fromJson(Map<String, dynamic> json) {
    // Payload baru (Firebase `ews_cuaca`) bersifat flat, tapi tetap mendukung
    // format lama (ringkasan_wilayah.tengah.cuaca_saat_ini) supaya konsisten.
    final ringkasan = json['ringkasan_wilayah'] as Map<String, dynamic>? ?? {};
    final tengah =
        ringkasan['tengah'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final cuacaSkg = tengah['cuaca_saat_ini'] as Map<String, dynamic>?;

    final rawPrakiraan = json['prakiraan_24_jam'] as List<dynamic>? ?? const <dynamic>[];
    final prakiraan = rawPrakiraan
        .whereType<Map<String, dynamic>>()
        .map(CuacaSlot.fromJson)
        .toList();

    final desc =
        json['deskripsi_cuaca'] as String? ?? cuacaSkg?['weather_desc'] as String? ?? 'Cerah Berawan';

    DateTime? parseRfc3339(dynamic v) {
      if (v == null) return null;
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return null;
      }
    }

    return CuacaResponse(
      statusPeringatan:
          (json['status_peringatan'] as String? ?? 'NORMAL').toUpperCase(),
      pesanPeringatan: json['pesan_peringatan'] as String? ?? '',
      deskripsiCuaca: desc,
      curahHujan:
          (json['curah_hujan'] as num?)?.toDouble() ??
          (tengah['curah_hujan_saat_ini'] as num?)?.toDouble() ??
          0.0,
      suhu: (json['suhu'] as num?)?.toDouble() ??
          (cuacaSkg?['t'] as num?)?.toDouble() ??
          30.0,
      prakiraan24Jam: prakiraan,
      updatedAt: parseRfc3339(json['updated_at']),
      isStale: json['is_stale'] == true,
    );
  }
}

class CuacaSlot {
  const CuacaSlot({
    required this.waktu,
    required this.deskripsi,
    required this.suhu,
  });

  final String waktu;
  final String deskripsi;
  final double suhu;

  factory CuacaSlot.fromJson(Map<String, dynamic> json) {
    // Firebase format: waktu (misal "13:00"), deskripsi, suhu
    // API lama: local_datetime (misal "2026-12-08 13:00:00"), weather_desc, t
    final rawWaktu = json['waktu'] as String? ?? '';
    final rawDatetime = json['local_datetime'] as String? ?? '';
    final waktu = rawWaktu.isNotEmpty
        ? rawWaktu
        : (rawDatetime.contains(' ') ? rawDatetime.split(' ')[1] : rawDatetime);
    final jam = waktu.length >= 5 ? waktu.substring(0, 5) : waktu;

    final deskripsi =
        json['deskripsi'] as String? ?? json['weather_desc'] as String? ?? '';
    final suhu = (json['suhu'] as num?)?.toDouble() ??
        (json['t'] as num?)?.toDouble() ??
        0.0;

    return CuacaSlot(waktu: jam, deskripsi: deskripsi, suhu: suhu);
  }
}
