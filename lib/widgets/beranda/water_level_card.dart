import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../controllers/beranda_controller.dart';
import '../../models/water_level_model.dart';
import 'beranda_styles.dart';

class WaterLevelCard extends StatelessWidget {
  const WaterLevelCard({super.key, required this.controller});

  final BerandaController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.statusAir;
      final jarak = controller.jarakSensor.value;
      final accent = warnaStatus(status);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: dekorasiKartu(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _WaterTank(
              value: jarak,
              maxValue: 200,
              warningLimit: BerandaController.batasSiagaCm,
              dangerLimit: BerandaController.batasBahayaCm,
              status: status,
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'Jarak Sensor',
                    style: teksPoppins(color: berandaMuted, size: 15),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        jarak.round().toString(),
                        style: teksPoppins(
                          color: Colors.white,
                          size: 64,
                          weight: FontWeight.w700,
                        ).copyWith(height: 1.15),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'cm',
                        style: teksPoppins(color: berandaMuted, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status.deskripsiPeringatan.split('\n')[0],
                      style: teksPoppins(
                        color: accent,
                        size: 12,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Diperbarui ${_formatWaktu(controller.waktuTerakhir.value)}',
                    style: teksPoppins(color: berandaMuted, size: 11),
                  ),
                  const SizedBox(height: 6),
                  _LevelLegend(
                    color: const Color(0xFFFFC43D),
                    title: 'Siaga',
                    value: BerandaController.batasSiagaCm,
                    note: 'jarak ≤ 100 cm',
                  ),
                  const SizedBox(height: 2),
                  _LevelLegend(
                    color: const Color(0xFFFF6B73),
                    title: 'Bahaya',
                    value: BerandaController.batasBahayaCm,
                    note: 'jarak ≤ 50 cm',
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  String _formatWaktu(String waktu) {
    if (waktu.isEmpty) return '-';
    // Format "2026-12-01 10:16:43" → "10.16"
    try {
      final parts = waktu.split(' ');
      if (parts.length >= 2) {
        final jam = parts[1].split(':');
        return '${jam[0]}.${jam[1]} WIB';
      }
    } catch (_) {}
    return waktu;
  }
}

class _LevelLegend extends StatelessWidget {
  const _LevelLegend({
    required this.color,
    required this.title,
    required this.value,
    required this.note,
  });

  final Color color;
  final String title;
  final double value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '- -',
          style: teksPoppins(
            color: color,
            size: 12,
            weight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 70,
          child: Text(
            title,
            softWrap: false,
            style: teksPoppins(
              color: color,
              size: 12,
              weight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${value.round()} cm',
          style: teksPoppins(
            color: color,
            size: 12,
            weight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            note,
            softWrap: false,
            style: teksPoppins(
              color: berandaMuted,
              size: 10,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _WaterTank extends StatefulWidget {
  const _WaterTank({
    required this.value,
    required this.maxValue,
    required this.warningLimit,
    required this.dangerLimit,
    required this.status,
  });

  final double value;
  final double maxValue;
  final double warningLimit;
  final double dangerLimit;
  final StatusAir status;

  List<Color> get _gradient => switch (status) {
        StatusAir.normal => const [Color(0xFF36C6F4), Color(0xFF2196F3)],
        StatusAir.siaga => const [Color(0xFFFFC43D), Color(0xFFE08A12)],
        StatusAir.bahaya => const [Color(0xFFFF6B73), Color(0xFFE0485A)],
      };

  @override
  State<_WaterTank> createState() => _WaterTankState();
}

class _WaterTankState extends State<_WaterTank>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const tankWidth = 72.0;
    const tankHeight = 200.0;
    // thresholdY: posisi garis ambang di dalam tank (0=atas, tankHeight=bawah)
    double thresholdY(double limit) =>
        tankHeight * (1 - (limit / widget.maxValue).clamp(0.0, 1.0));

    // JARAK sensor: kecil = air tinggi (tank penuh), besar = air rendah (tank kosong)
    final fraction = (1 - (widget.value / widget.maxValue)).clamp(0.0, 1.0);

    return Container(
      width: tankWidth,
      height: tankHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tankWidth / 2),
        border: Border.all(color: const Color(0xFF3A4A66), width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tankWidth / 2 - 2),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: fraction, end: fraction),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          builder: (context, fraction, _) => AnimatedBuilder(
            animation: _waveController,
            builder: (context, _) => CustomPaint(
              painter: _TankPainter(
                fraction: fraction,
                gradient: widget._gradient,
                wavePhase: _waveController.value * 2 * math.pi,
                warningY: thresholdY(widget.warningLimit),
                dangerY: thresholdY(widget.dangerLimit),
                // Jarak <= limit = air mencapai batas itu
                warningCovered: widget.value <= widget.warningLimit,
                dangerCovered: widget.value <= widget.dangerLimit,
                status: widget.status,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TankPainter extends CustomPainter {
  const _TankPainter({
    required this.fraction,
    required this.gradient,
    required this.wavePhase,
    required this.warningY,
    required this.dangerY,
    required this.warningCovered,
    required this.dangerCovered,
    required this.status,
  });

  final double fraction;
  final List<Color> gradient;
  final double wavePhase;
  final double warningY;
  final double dangerY;
  final bool warningCovered;
  final bool dangerCovered;
  final StatusAir status;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0B1220),
    );
    final waterTop = size.height * (1 - fraction);
    final shaderRect = Rect.fromLTWH(
      0,
      waterTop - 5,
      size.width,
      size.height - waterTop + 5,
    );
    final secondaryGradient = gradient
        .map((color) => color.withValues(alpha: 0.35))
        .toList();
    _drawWaterLayer(
      canvas,
      size,
      waterTop,
      phase: wavePhase + 0.9,
      amplitude: 2.2,
      paint: Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: secondaryGradient,
        ).createShader(shaderRect),
    );
    _drawWaterLayer(
      canvas,
      size,
      waterTop,
      phase: wavePhase,
      amplitude: 3.5,
      paint: Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradient,
        ).createShader(shaderRect),
    );

    final warningColor = warningCovered
        ? (status == StatusAir.bahaya
            ? const Color(0xFFFFC43D)
            : Colors.white.withValues(alpha: 0.55))
        : const Color(0xFFFFC43D);
    final dangerColor =
        dangerCovered ? Colors.white : const Color(0xFFFF6B73);
    _drawDashedLine(canvas, size.width, warningY, warningColor);
    _drawDashedLine(canvas, size.width, dangerY, dangerColor);
  }

  void _drawWaterLayer(
    Canvas canvas,
    Size size,
    double waterTop, {
    required double phase,
    required double amplitude,
    required Paint paint,
  }) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, waterTop + math.sin(phase) * amplitude);
    for (double x = 1; x <= size.width; x += 1) {
      final y =
          waterTop +
          math.sin((x / size.width) * 2 * math.pi * 1.5 + phase) * amplitude;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawDashedLine(Canvas canvas, double width, double y, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    const dash = 5.0;
    const gap = 4.0;
    for (double x = 0; x < width; x += dash + gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TankPainter oldDelegate) {
    return oldDelegate.fraction != fraction ||
        oldDelegate.gradient != gradient ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.warningY != warningY ||
        oldDelegate.dangerY != dangerY ||
        oldDelegate.warningCovered != warningCovered ||
        oldDelegate.dangerCovered != dangerCovered ||
        oldDelegate.status != status;
  }
}
