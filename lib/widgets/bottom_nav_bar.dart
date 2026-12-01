import 'package:material_ui/material_ui.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const Color backgroundColor = Color(0xFF0B1423);
  static const Color activeBackground = Color(0xFF102E42);
  static const Color activeColor = Color(0xFF36C6F4);
  static const Color inactiveColor = Color(0xFF97ABC7);
  static const Color gestureColor = Color(0xFFCBD7EA);

  final List<String> labels = const [
    'Beranda',
    'Riwayat',
    'Notifikasi',
    'Pengaturan',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: Container(
        color: backgroundColor,
        child: Stack(
          children: [
            Positioned(
              left: 10,
              right: 10,
              top: 8,
              height: 57,
              child: Row(
                children: [
                  for (int i = 0; i < labels.length; i++) ...[
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          decoration: BoxDecoration(
                            color: currentIndex == i
                                ? activeBackground
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(22, 22),
                                painter: _NavIconPainter(
                                  index: i,
                                  color: currentIndex == i
                                      ? activeColor
                                      : inactiveColor,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                labels[i],
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 10.5,
                                  height: 15 / 10.5,
                                  fontWeight: currentIndex == i
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: currentIndex == i
                                      ? activeColor
                                      : inactiveColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (i != labels.length - 1)
                      const SizedBox(width: 3),
                  ],
                ],
              ),
            ),

            // Indikator gestur bawah (terpusat horizontal)
            Positioned(
              left: 0,
              right: 0,
              bottom: 1,
              child: Center(
                child: Container(
                  width: 108,
                  height: 4,
                  decoration: BoxDecoration(
                    color: gestureColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIconPainter extends CustomPainter {
  final int index;
  final Color color;

  _NavIconPainter({
    required this.index,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();

    switch (index) {
      case 0: // Beranda
        path
          ..moveTo(0, 6.4167)
          ..lineTo(8.25, 0)
          ..lineTo(16.5, 6.4167)
          ..lineTo(16.5, 16.5)
          ..lineTo(11, 16.5)
          ..lineTo(11, 10.0833)
          ..lineTo(5.5, 10.0833)
          ..lineTo(5.5, 16.5)
          ..lineTo(0, 16.5)
          ..close();
        break;

      case 1: // Riwayat
        path
          ..moveTo(0, 0)
          ..lineTo(0, 16.5)
          ..lineTo(16.5, 16.5)
          ..moveTo(3.6667, 11)
          ..lineTo(8.25, 6.4167)
          ..lineTo(11.9167, 9.1667)
          ..lineTo(16.5, 1.8333);
        break;

      case 2: // Notifikasi
        path
          ..moveTo(6.4167, 17.4167)
          ..lineTo(10.0833, 17.4167)
          ..moveTo(13.75, 5.5)
          ..cubicTo(13.75, 2.462, 11.288, 0, 8.25, 0)
          ..cubicTo(5.212, 0, 2.75, 2.462, 2.75, 5.5)
          ..cubicTo(2.75, 11.9167, 0, 11.9167, 0, 13.75)
          ..lineTo(16.5, 13.75)
          ..cubicTo(16.5, 11.9167, 13.75, 11.9167, 13.75, 5.5)
          ..close();
        break;

      case 3: // Pengaturan
        path
          ..moveTo(2.75, 0)
          ..lineTo(2.75, 7.3333)
          ..moveTo(2.75, 11)
          ..lineTo(2.75, 16.5)
          ..moveTo(8.25, 0)
          ..lineTo(8.25, 1.8333)
          ..moveTo(8.25, 5.5)
          ..lineTo(8.25, 16.5)
          ..moveTo(13.75, 0)
          ..lineTo(13.75, 11)
          ..moveTo(13.75, 14.6667)
          ..lineTo(13.75, 16.5)
          ..moveTo(0, 7.3333)
          ..lineTo(5.5, 7.3333)
          ..moveTo(5.5, 1.8333)
          ..lineTo(11, 1.8333)
          ..lineTo(16.5, 11);
        break;
    }

    canvas.save();
    canvas.translate(2.75, 2.75);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NavIconPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.index != index;
  }
}
