enum StatusAir {
  normal,
  siaga,
  bahaya;

  // Batas ambang sensor (satuan: jarak cm dari sensor ke permukaan air).
  // Semakin kecil jarak = permukaan air makin dekat sensor = makin berbahaya.
  static const double batasSiagaCm = 100.0; // jarak <= 100 -> SIAGA
  static const double batasBahayaCm = 50.0; // jarak <= 50  -> BAHAYA

  static StatusAir dariJarak(double jarakCm) {
    if (jarakCm <= batasBahayaCm) {
      return StatusAir.bahaya;
    }
    if (jarakCm <= batasSiagaCm) {
      return StatusAir.siaga;
    }
    return StatusAir.normal;
  }

  String get judul {
    return switch (this) {
      StatusAir.normal => 'AMAN',
      StatusAir.siaga => 'SIAGA',
      StatusAir.bahaya => 'BAHAYA',
    };
  }

  String get deskripsiPeringatan {
    return switch (this) {
      StatusAir.normal =>
        'Air terjangkau. Sensor menunjukkan jarak aman. '
        'Pantau tetap dilakukan setiap jam.',
      StatusAir.siaga =>
        'Sensor menunjukkan jarak SIAGA (≤100 cm). '
        'Waspada dan siapkan kebutuhan penampungan.',
      StatusAir.bahaya =>
        'Sensor menunjukkan jarak BAHAYA (≤50 cm). '
        'Potensi banjir. Segera menjauh dari bantaran sungai.',
    };
  }

  String get warnaHex {
    return switch (this) {
      StatusAir.normal => '#2DD4A0',
      StatusAir.siaga => '#FFC43D',
      StatusAir.bahaya => '#FF6B73',
    };
  }
}
