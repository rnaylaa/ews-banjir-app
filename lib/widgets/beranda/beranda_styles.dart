import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/water_level_model.dart';

const Color berandaBackground = Color(0xFF0B1220);
const Color berandaCard = Color(0xFF111B2E);
const Color berandaBorder = Color(0xFF1F2B44);
const Color berandaMuted = Color(0xFF8FA0BC);
const Color berandaCyan = Color(0xFF36C6F4);

Color warnaStatus(StatusAir status) {
  return Color(
    int.parse(status.warnaHex.substring(1), radix: 16) | 0xFF000000,
  );
}

TextStyle teksPoppins({
  required Color color,
  required double size,
  FontWeight weight = FontWeight.w400,
}) {
  return GoogleFonts.poppins(
    color: color,
    fontSize: size,
    fontWeight: weight,
  );
}

BoxDecoration dekorasiKartu({
  Color? borderColor,
}) {
  return BoxDecoration(
    color: berandaCard,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: borderColor ?? berandaBorder,
    ),
  );
}
