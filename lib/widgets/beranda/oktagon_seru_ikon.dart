import 'package:material_ui/material_ui.dart';

class OktagonSeruIkon extends StatelessWidget {
  const OktagonSeruIkon({super.key, required this.size, required this.warna});

  final double size;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _OktagonPainter(warna),
    );
  }
}

class _OktagonPainter extends CustomPainter {
  const _OktagonPainter(this.warna);

  final Color warna;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.055;
    final paint = Paint()
      ..color = warna
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final margin = stroke;
    final corner = (s - margin * 2) * 0.29;
    final path = Path()
      ..moveTo(margin + corner, margin)
      ..lineTo(s - margin - corner, margin)
      ..lineTo(s - margin, margin + corner)
      ..lineTo(s - margin, s - margin - corner)
      ..lineTo(s - margin - corner, s - margin)
      ..lineTo(margin + corner, s - margin)
      ..lineTo(margin, s - margin - corner)
      ..lineTo(margin, margin + corner)
      ..close();
    canvas.drawPath(path, paint);

    canvas.drawLine(Offset(s / 2, s * 0.30), Offset(s / 2, s * 0.58), paint);
    canvas.drawCircle(
      Offset(s / 2, s * 0.72),
      stroke * 0.55,
      Paint()..color = warna,
    );
  }

  @override
  bool shouldRepaint(covariant _OktagonPainter oldDelegate) {
    return oldDelegate.warna != warna;
  }
}
