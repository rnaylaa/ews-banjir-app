enum StatusAir {
  normal,
  siaga,
  bahaya;

  static StatusAir dariKetinggian(double ketinggian) {
    if (ketinggian < 120) {
      return StatusAir.normal;
    }
    if (ketinggian < 160) {
      return StatusAir.siaga;
    }
    return StatusAir.bahaya;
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
      StatusAir.normal => 'Air normal. Tetap pantau sungai.',
      StatusAir.siaga =>
        'Air melewati batas Siaga.\nWaspada dan siapkan kebutuhan.',
      StatusAir.bahaya =>
        'Potensi banjir. Segera menjauh\ndari bantaran sungai.',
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
