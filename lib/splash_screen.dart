import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatefulWidget {
  final void Function(BuildContext context)? onMulaiPantauPressed;

  const SplashScreen({
    super.key,
    this.onMulaiPantauPressed,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Controller untuk animasi masuk (entrance)
  late final AnimationController _entranceController;

  // Controller untuk animasi berkelanjutan (mengambang / floating + pulse)
  late final AnimationController _loopController;

  // Animasi Masuk (spring/bounce effect)
  late final Animation<double> _logoScaleIn;
  late final Animation<double> _entranceFade;

  // Animasi Berkelanjutan (floating naik-turun & pulse ukuran)
  late final Animation<double> _floatAnimation;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Controller masuk dengan efek elastis/spring
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _entranceFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    );

    _logoScaleIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    // 2. Controller looping untuk animasi hidup (mengambang & berdenyut)
    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    // Efek mengambang (naik turun 12 pixel)
    _floatAnimation = Tween<double>(begin: -12.0, end: 12.0).animate(
      CurvedAnimation(
        parent: _loopController,
        curve: Curves.easeInOutSine,
      ),
    );

    // Efek berdenyut (skala 1.0 ke 1.15)
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _loopController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF090D16);
    const primaryCyan = Color(0xFF36C6F4); // Figma Cyan
    const cardBgCard = Color(0xFF111927);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Background Radar Circles (berdenyut halus)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (_pulseAnimation.value - 1.0) * 0.3,
                  child: CustomPaint(
                    painter: RadarBackgroundPainter(),
                  ),
                );
              },
            ),
          ),

          // Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: FadeTransition(
                opacity: _entranceFade,
                child: Column(
                  children: [
                    const Spacer(),

                    // Center Logo & App Title Section
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo dengan Animasi Mengambang (Floating) + Berdenyut (Pulse) + Masuk (Spring)
                        AnimatedBuilder(
                          animation: Listenable.merge([
                            _logoScaleIn,
                            _floatAnimation,
                            _pulseAnimation,
                          ]),
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, _floatAnimation.value),
                              child: Transform.scale(
                                scale: _logoScaleIn.value * _pulseAnimation.value,
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color: cardBgCard,
                                    borderRadius: BorderRadius.circular(32),
                                    border: Border.all(
                                      color: primaryCyan.withValues(alpha: 0.4),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryCyan.withValues(
                                          alpha: 0.25 * _pulseAnimation.value,
                                        ),
                                        blurRadius: 25 * _pulseAnimation.value,
                                        spreadRadius: 2,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(28),
                                  child: const WaterDropLogo(),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20), // Jarak logo -> judul (Figma 372-352)

                        // Title dengan sedikit animasi fade/scale
                        ScaleTransition(
                          scale: _logoScaleIn,
                          child: const Text(
                            'EWS Bok Malang',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26, // Figma
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 20), // Jarak judul -> subtitle (Figma 431-411)

                        // Subtitle
                        FadeTransition(
                          opacity: _entranceFade,
                          child: Text(
                            'Peringatan Dini Banjir Real-Time',
                            style: TextStyle(
                              color: primaryCyan.withValues(alpha: 0.85),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Bottom Action Section
                    FadeTransition(
                      opacity: _entranceFade,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // "Mulai Pantau" Button dengan efek hover/press
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () {
                                if (widget.onMulaiPantauPressed != null) {
                                  widget.onMulaiPantauPressed!(context);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryCyan,
                                foregroundColor: const Color(0xFF090D16),
                                elevation: 8,
                                shadowColor: primaryCyan.withValues(alpha: 0.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                'Mulai Pantau',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Location Info
                          Text(
                            'Kali Piring · Pilangbango',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Kota Madiun',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter to draw the radar/wave background rings
class RadarBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Radius list from inner to outer
    final radii = [80.0, 140.0, 200.0, 260.0, 320.0, 380.0, 440.0];

    for (int i = 0; i < radii.length; i++) {
      final opacity = (0.14 - (i * 0.015)).clamp(0.03, 0.18);
      paint.color = const Color(0xFF38C5F4).withValues(alpha: opacity);
      canvas.drawCircle(center, radii[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter to draw the Water Drop Icon with internal wave lines
class WaterDropLogo extends StatelessWidget {
  const WaterDropLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WaterDropPainter(),
      size: Size.infinite,
    );
  }
}

class _WaterDropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Gradient fill for water drop
    final dropGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFF38C5F4),
        Color(0xFF0091EA),
      ],
    );

    final dropPaint = Paint()
      ..shader = dropGradient.createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Draw Water Drop Path
    final dropPath = Path();
    dropPath.moveTo(w * 0.5, 0);

    // Right curve down
    dropPath.cubicTo(
      w * 0.95, h * 0.45,
      w * 0.95, h * 0.95,
      w * 0.5, h,
    );

    // Left curve up
    dropPath.cubicTo(
      w * 0.05, h * 0.95,
      w * 0.05, h * 0.45,
      w * 0.5, 0,
    );

    dropPath.close();

    canvas.drawPath(dropPath, dropPaint);

    // Draw 2 Wave Lines Inside Drop
    final wavePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round;

    // First (Upper) Wave
    final wavePath1 = Path();
    wavePath1.moveTo(w * 0.30, h * 0.53);
    wavePath1.quadraticBezierTo(
      w * 0.40, h * 0.45,
      w * 0.50, h * 0.53,
    );
    wavePath1.quadraticBezierTo(
      w * 0.60, h * 0.61,
      w * 0.70, h * 0.53,
    );
    canvas.drawPath(wavePath1, wavePaint);

    // Second (Lower) Wave
    final wavePath2 = Path();
    wavePath2.moveTo(w * 0.30, h * 0.68);
    wavePath2.quadraticBezierTo(
      w * 0.40, h * 0.60,
      w * 0.50, h * 0.68,
    );
    wavePath2.quadraticBezierTo(
      w * 0.60, h * 0.76,
      w * 0.70, h * 0.68,
    );
    canvas.drawPath(wavePath2, wavePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
