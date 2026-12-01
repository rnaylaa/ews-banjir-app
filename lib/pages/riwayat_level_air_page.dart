import 'package:material_ui/material_ui.dart';
import '../widgets/bottom_nav_bar.dart';

enum RiwayatMode {
  normal,
  kosong,
  gagal,
}

class RiwayatLevelAirPage extends StatefulWidget {
  final ValueChanged<int>? onNavigationTap;
  final RiwayatMode mode;

  // Dipakai ShellScreen agar tidak menggambar BottomNavBar dua kali.
  final bool showBottomNav;

  const RiwayatLevelAirPage({
    super.key,
    this.onNavigationTap,
    this.mode = RiwayatMode.normal,
    this.showBottomNav = true,
  });

  @override
  State<RiwayatLevelAirPage> createState() =>
      _RiwayatLevelAirPageState();
}

class _RiwayatLevelAirPageState
    extends State<RiwayatLevelAirPage> {

  int selectedPeriod = 0;

  static const Color bg = Color(0xFF1F1F1F);
  static const Color card = Color(0xFF101B2F);
  static const Color border = Color(0xFF203752);
  static const Color cyan = Color(0xFF31C3EA);
  static const Color white = Color(0xFFF0F4FC);
  static const Color grey = Color(0xFFA8B9D1);
  static const Color yellow = Color(0xFFFFC43D);
  static const Color red = Color(0xFFFF6370);

  final List<String> periods = [
    'Harian',
    'Mingguan',
    'Bulanan',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        bottom: false,
        child: widget.mode == RiwayatMode.normal
            ? _buildHistory()
            : _buildSpecialState(),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? BottomNavBar(
              currentIndex: 1,
              onTap: (index) {
                widget.onNavigationTap?.call(index);
              },
            )
          : null,
    );
  }

  // =========================
  // HALAMAN RIWAYAT NORMAL
  // =========================

  Widget _buildHistory() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        const Text(
          'Bok Malang, Kali Piring',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: grey,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Riwayat Level Air',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: white,
          ),
        ),

        const SizedBox(height: 12),

        _buildPeriodSelector(),

        const SizedBox(height: 8),

        _buildChart(),

        const SizedBox(height: 8),

        _buildStatistics(),

        const SizedBox(height: 10),

        const Text(
          'Kejadian Siaga & Bahaya',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: white,
          ),
        ),

        const SizedBox(height: 10),

        ..._buildEvents(),
      ],
    );
  }

  // =========================
  // TAB PERIODE
  // =========================

  Widget _buildPeriodSelector() {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: List.generate(3, (index) {
          final active = selectedPeriod == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedPeriod = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active
                      ? cyan
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  periods[index],
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: active ? Colors.black : grey,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // =========================
  // GRAFIK LEVEL AIR
  // =========================

  Widget _buildChart() {
    final titles = [
      '22 November 2026 · cm',
      '16–22 November 2026',
      '1–30 November 2026 · cm',
    ];

    final labels = [
      ['00', '06', '12', '18', '23'],
      ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
      ['01', '08', '15', '22', '30'],
    ];

    final footers = [
      '24 jam · satu titik per jam',
      '',
      '30 hari · satu titik per hari',
    ];

    final isWeekly = selectedPeriod == 1;

    return Container(
      height: isWeekly ? 258 : 299,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                titles[selectedPeriod],
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: white,
                ),
              ),

              if (isWeekly)
                const Text(
                  'cm',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: grey,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: WaterHistoryPainter(
                      period: selectedPeriod,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: labels[selectedPeriod].map((e) {
                    return Text(
                      e,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        color: grey,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          if (footers[selectedPeriod].isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              footers[selectedPeriod],
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: grey,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================
  // STATISTIK
  // =========================

  Widget _buildStatistics() {
    final average = ['93 cm', '94 cm', '105 cm'];
    final highest = ['140 cm', '142 cm', '168 cm'];
    final events = ['1', '1', '2'];

    return Row(
      children: [
        Expanded(
          child: _statCard(
            'Rata-rata',
            average[selectedPeriod],
            white,
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: _statCard(
            'Tertinggi',
            highest[selectedPeriod],
            yellow,
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: _statCard(
            'Kejadian',
            events[selectedPeriod],
            white,
          ),
        ),
      ],
    );
  }

  Widget _statCard(
    String title,
    String value,
    Color valueColor,
  ) {
    return Container(
      height: 69,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: grey,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // DAFTAR KEJADIAN
  // =========================

  List<Widget> _buildEvents() {
    if (selectedPeriod == 0) {
      return [
        _eventCard(
          title: 'Siaga · 140 cm',
          date: '22 Nov 2026 · 12.00',
          color: yellow,
        ),
      ];
    }

    if (selectedPeriod == 1) {
      return [
        _eventCard(
          title: 'Siaga',
          date: '19 Nov 2026 · 17.40',
          value: '142 cm',
          color: yellow,
          icon: Icons.warning_amber_rounded,
        ),

        const SizedBox(height: 14),

        _eventCard(
          title: 'Bahaya',
          date: '15 Nov 2026 · 15.50',
          value: '168 cm',
          color: red,
          icon: Icons.warning_amber_rounded,
        ),
      ];
    }

    return [
      _eventCard(
        title: 'Bahaya · 168 cm',
        date: '25 Nov 2026 · 15.50',
        color: red,
      ),
    ];
  }

  Widget _eventCard({
    required String title,
    required String date,
    required Color color,
    String? value,
    IconData? icon,
  }) {
    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 12),
          ],

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value == null ? '△ $title' : title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: value == null ? color : white,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  date,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: grey,
                  ),
                ),
              ],
            ),
          ),

          if (value != null)
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
        ],
      ),
    );
  }

  // =========================
  // KONDISI KOSONG / GAGAL
  // =========================

  Widget _buildSpecialState() {
    final isEmpty = widget.mode == RiwayatMode.kosong;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        Text(
          'BOK MALANG, KALI PIRING',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: grey,
          ),
        ),

        const SizedBox(height: 18),

        Text(
          isEmpty
              ? 'Riwayat Level Air'
              : 'Status pemantauan',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: white,
          ),
        ),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline,
                color: isEmpty ? cyan : red,
                size: 40,
              ),

              const SizedBox(height: 20),

              Text(
                isEmpty
                    ? 'Belum ada riwayat kejadian'
                    : 'Gagal memuat data',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: white,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                isEmpty
                    ? 'Belum ada kejadian Siaga atau Bahaya'
                    : 'Data sensor belum dapat ditampilkan. Silakan coba muat ulang beberapa saat lagi.',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: grey,
                ),
              ),

              if (isEmpty) ...[
                const SizedBox(height: 16),

                const Text(
                  'Kejadian akan tersimpan otomatis saat air melewati ambang 120 cm atau 160 cm.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: grey,
                  ),
                ),
              ],

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cyan,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),

                  onPressed: () {
                    if (isEmpty) {
                      widget.onNavigationTap?.call(0);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Silakan hubungkan kembali sumber data sensor.',
                          ),
                        ),
                      );
                    }
                  },

                  child: Text(
                    isEmpty
                        ? 'Kembali ke Beranda'
                        : 'Muat ulang',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (!isEmpty) ...[
          const SizedBox(height: 18),

          const Text(
            'Jika masalah berlanjut, buka Bantuan untuk melaporkan sensor bermasalah.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: grey,
            ),
          ),
        ],
      ],
    );
  }
}

// ===================================
// CUSTOM PAINTER GRAFIK RIWAYAT AIR
// ===================================

class WaterHistoryPainter extends CustomPainter {
  final int period;

  WaterHistoryPainter({
    required this.period,
  });

  static const Color cyan = Color(0xFF31C3EA);
  static const Color yellow = Color(0xFFFFC43D);
  static const Color red = Color(0xFFFF6370);
  static const Color line = Color(0xFF263D5C);
  static const Color grey = Color(0xFFA8B9D1);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final dangerPaint = Paint()
      ..color = red
      ..strokeWidth = 1.5;

    final warningPaint = Paint()
      ..color = yellow
      ..strokeWidth = 1.5;

    final basePaint = Paint()
      ..color = line
      ..strokeWidth = 1.5;

    final waterPaint = Paint()
      ..color = cyan
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Garis ambang bahaya dan siaga
    _drawDashed(
      canvas,
      Offset(0, h * 0.25),
      Offset(w, h * 0.25),
      dangerPaint,
    );

    _drawDashed(
      canvas,
      Offset(0, h * 0.42),
      Offset(w, h * 0.42),
      warningPaint,
    );

    // Sumbu dasar
    canvas.drawLine(
      Offset(0, h * 0.87),
      Offset(w, h * 0.87),
      basePaint,
    );

    // Posisi garis air berdasarkan periode.
    final List<List<double>> values = [
      [
        .68, .68, .69, .67, .65, .61,
        .58, .55, .51, .45, .36, .20,
        .32, .43, .50, .55, .58, .60,
        .62, .63, .64, .64, .64, .64,
      ],
      [
        .70, .66, .48, .24, .38, .54, .56,
      ],
      [
        .68, .64, .67, .62, .65, .59,
        .57, .49, .48, .37, .20, .33,
        .45, .50, .56, .61, .57, .49,
        .44, .30, .08, .27, .49, .61,
        .66,
      ],
    ];

    final points = values[period];
    final path = Path();

    for (int i = 0; i < points.length; i++) {
      final x = w * i / (points.length - 1);
      final y = h * points[i];

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, waterPaint);

    // Titik tertinggi dan titik terbaru pada grafik mingguan.
    if (period == 1) {
      final dotPaint = Paint()..color = yellow;
      final latestPaint = Paint()..color = cyan;

      canvas.drawCircle(
        Offset(w * 0.50, h * 0.24),
        4,
        dotPaint,
      );

      canvas.drawCircle(
        Offset(w, h * 0.56),
        4,
        latestPaint,
      );
    }

    // Label ambang grafik.
    _drawLabel(
      canvas,
      'Bahaya 160',
      const Offset(0, 0),
      red,
    );

    _drawLabel(
      canvas,
      'Siaga 120',
      Offset(0, h * 0.25 + 3),
      yellow,
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 10,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    painter.layout();
    painter.paint(canvas, offset);
  }

  void _drawDashed(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
  ) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;

    double x = start.dx;

    while (x < end.dx) {
      final next = (x + dashWidth).clamp(
        start.dx,
        end.dx,
      );

      canvas.drawLine(
        Offset(x, start.dy),
        Offset(next, end.dy),
        paint,
      );

      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(
    covariant WaterHistoryPainter oldDelegate,
  ) {
    return oldDelegate.period != period;
  }
}
