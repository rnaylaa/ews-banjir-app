import 'package:material_ui/material_ui.dart';

import 'beranda_styles.dart';

/// Kartu status baterai sensor.
///
/// Menampilkan persentase baterai (0-100) sebagai angka murni dari Firebase
/// (`ews_realtime.baterai`), disusun dengan ikon baterai dan animasi terowongan
/// bila persentasenya rendah sehingga menarik perhatian pengguna.
class BateraiCard extends StatefulWidget {
  const BateraiCard({super.key, this.level});

  /// Persentase baterai (0-100). `null` bila data belum tersedia.
  final double? level;

  @override
  State<BateraiCard> createState() => _BateraiCardState();
}

class _BateraiCardState extends State<BateraiCard>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _fillController;

  late final double _percent;

  @override
  void initState() {
    super.initState();
    final value = widget.level;
    _percent = (value ?? 0).clamp(0.0, 100.0);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
      value: 0,
    )..forward();

    _pulseController.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant BateraiCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.level;
    final next = (value ?? 0).clamp(0.0, 100.0);
    if (next != _percent) {
      setState(() {
        _percent = next;
        _fillController.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fillController.dispose();
    super.dispose();
  }

  Color get _warna =>
      _percent >= 80 ? berandaSuccess : (_percent >= 40 ? berandaWarning : berandaDanger);

  IconData get _ikon => switch (_percent) {
        >= 80 => Icons.battery_full_rounded,
        >= 60 => Icons.battery_5_bar_rounded,
        >= 40 => Icons.battery_4_bar_rounded,
        >= 20 => Icons.battery_2_bar_rounded,
        _ => Icons.battery_alert_rounded,
      };

  bool get _isLow => _percent <= 20;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: berandaCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isLow ? _warna.withValues(alpha: 0.75) : berandaBorder,
        ),
        boxShadow: _isLow
            ? [
                BoxShadow(
                  color: _warna.withValues(alpha: 0.22),
                  blurRadius: 18,
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) => Transform.scale(
              scale: 1.0 + (_isLow ? _pulseController.value * 0.14 : 0),
              child: child,
            ),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: _warna.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(_ikon, color: _warna, size: 28),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Baterai Sensor',
                  style: teksPoppins(
                    color: berandaMuted,
                    size: 12,
                    weight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Row(
                    key: ValueKey<double>(_percent.roundToDouble()),
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        _percent <= 0 ? '—' : '${_percent.round()}%',
                        style: teksPoppins(
                          color: _percent <= 0 ? berandaMuted : Colors.white,
                          size: 34,
                          weight: FontWeight.w700,
                        ).copyWith(height: 1.05),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _percent <= 0 ? 'data belum ada' : 'Sisa baterai',
                        style: teksPoppins(
                          color: berandaMuted,
                          size: 12,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: _percent / 100.0,
                    ),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, _) => Container(
                      height: 9,
                      decoration: BoxDecoration(
                        color: berandaBorder,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Stack(
                        children: [
                          FractionallySizedBox(
                            widthFactor: t,
                            alignment: Alignment.centerLeft,
                            child: Container(
                              height: 9,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    _warna.withValues(alpha: 0.75),
                                    _warna,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}