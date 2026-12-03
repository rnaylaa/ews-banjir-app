import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../controllers/beranda_controller.dart';
import 'beranda_styles.dart';

class TrendCard extends StatelessWidget {
  const TrendCard({
    super.key,
    required this.controller,
    this.onRiwayatTap,
  });

  final BerandaController controller;
  final VoidCallback? onRiwayatTap;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final values = controller.tren6Jam.toList();
      final accent = warnaStatus(controller.statusAir);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 13),
        decoration: dekorasiKartu(),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Tren Jarak Sensor',
                    style: teksPoppins(
                      color: Colors.white,
                      size: 13,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onRiwayatTap,
                  child: Text(
                    'Riwayat ›',
                    style: teksPoppins(
                      color: berandaCyan,
                      size: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 56,
              width: double.infinity,
              child: CustomPaint(
                painter: _TrendPainter(values: values, color: accent),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Terlama', style: teksPoppins(color: berandaMuted, size: 11)),
                Text('Menengah', style: teksPoppins(color: berandaMuted, size: 11)),
                Text('Terbaru', style: teksPoppins(color: berandaMuted, size: 11)),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final range = maxValue == minValue ? 1.0 : maxValue - minValue;
    const verticalPadding = 10.0;
    const horizontalPadding = 4.0;
    final points = List<Offset>.generate(values.length, (index) {
      final x = horizontalPadding +
          (size.width - horizontalPadding * 2) * index / (values.length - 1);
      final normalized = maxValue == minValue
          ? 0.5
          : (values[index] - minValue) / range;
      final y = size.height -
          verticalPadding -
          (size.height - verticalPadding * 2) * normalized;
      return Offset(x, y);
    });

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final middleX = (previous.dx + current.dx) / 2;
      path.cubicTo(
        middleX,
        previous.dy,
        middleX,
        current.dy,
        current.dx,
        current.dy,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final last = points.last;
    canvas.drawCircle(last, 4.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.values != values;
  }
}
