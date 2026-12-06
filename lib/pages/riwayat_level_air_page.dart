import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/backend_api.dart';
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
  final BackendApi _api = BackendApi();
  HistoryPayload? _payload;
  bool _loading = true;
  String? _error;

  // Auto-refresh interval (ubah Duration(seconds: 1) jadi detik lain jika butuh)
  static const Duration _refreshInterval = Duration(seconds: 1);

  late Timer _refreshTimer;

  @override
  void initState() {
    super.initState();
    _load();
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(_refreshInterval, (_) => _refreshData());
  }

  Future<void> _refreshData() async {
    try {
      final data = await _api.fetchHistory();
      if (!mounted) return;
      setState(() => _payload = data);
      setState(() => _loading = false);
    } catch (e) {
      // Bisakah diabaikan atau log error, tapi jangan break UI
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.fetchHistory();
      if (!mounted) return;
      setState(() {
        _payload = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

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
        child: widget.mode == RiwayatMode.gagal
            ? _buildSpecialState()
            : widget.mode == RiwayatMode.kosong
                ? _buildSpecialState()
                : _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? _buildLoadError()
                        : (_payload == null || _payload!.readings.isEmpty)
                            ? _buildEmptyFromApi()
                            : _buildHistory(),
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
    // 1. Tentukan tanggal berdasarkan data terbaru dari API
    String dynamicDate = 'Tampilan Riwayat';
    if (_payload != null && _payload!.readings.isNotEmpty) {
      final latest = _payload!.readings.first.timestamp.toLocal();
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      dynamicDate = '${latest.day} ${months[latest.month - 1]} ${latest.year} · cm';
    }

    // 2. Judul periode
    final titles = [
      dynamicDate, // Harian: otomatis dari data
      'Minggu Ini · cm', // Mingguan
      'Bulan Ini · cm', // Bulanan
    ];

    final labels = [
      ['00', '06', '12', '18', '23'],
      ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
      ['01', '08', '15', '22', '30'],
    ];

    final footers = [
      'Sumbu = jarak sensor (cm) · makin kecil makin berbahaya',
      'Rekap mingguan',
      'Rekap bulanan',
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
                      // Kita tetap lewatkan data agar grafik bisa beradaptasi,
                      // namun logika gambar di dalam painter sudah kita rapikan.
                      readings: _payload?.readings ?? [],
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
    final stats = _payload?.stats;
    final average = stats == null ? '-' : '${stats.average.toStringAsFixed(0)} cm';
    // Jarak terkecil = permukaan air paling dekat dengan sensor = reading terberat
    final lowest = stats == null ? '-' : '${stats.lowest.toStringAsFixed(0)} cm';
    final events = stats == null
        ? '-'
        : '${stats.siagaCount + stats.bahayaCount}';

    return Row(
      children: [
        Expanded(
          child: _statCard(
            'Rata-rata',
            average,
            white,
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: _statCard(
            'Terberat',
            lowest,
            yellow,
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: _statCard(
            'Kejadian',
            events,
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
    final alerts = (_payload?.readings ?? const <ReadingItem>[])
        .where((r) => r.status != 'Normal')
        .toList();

    if (alerts.isEmpty) {
      return [
        const Text(
          'Belum ada kejadian Siaga atau Bahaya pada data saat ini.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: grey,
          ),
        ),
      ];
    }

    final widgets = <Widget>[];
    for (var i = 0; i < alerts.length; i++) {
      final item = alerts[i];
      final isBahaya = item.status == 'Bahaya';
      widgets.add(
        _eventCard(
          title: item.status,
          date: item.waktu.isNotEmpty ? item.waktu : _formatTime(item.timestamp),
          value: '${item.level.toStringAsFixed(0)} cm',
          color: isBahaya ? red : yellow,
          icon: Icons.warning_amber_rounded,
        ),
      );
      if (i != alerts.length - 1) {
        widgets.add(const SizedBox(height: 14));
      }
    }
    return widgets;
  }

  String _formatTime(DateTime time) {
    final local = time.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day} ${months[local.month - 1]} ${local.year} · $hh.$mm';
  }

  Widget _buildLoadError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Gagal memuat data dari backend',
              style: TextStyle(color: white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              _error ?? '',
              style: const TextStyle(color: grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _load,
              child: const Text('Muat ulang'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyFromApi() {
    return const Center(
      child: Text(
        'Belum ada riwayat di database',
        style: TextStyle(color: grey, fontSize: 14),
      ),
    );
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
                  'Kejadian tercatat otomatis saat jarak sensor mencapai batas SIAGA (100 cm) atau BAHAYA (50 cm).',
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
  final List<ReadingItem> readings;

  WaterHistoryPainter({
    required this.period,
    this.readings = const [],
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

    // 1. Pengaturan Warna & Gaya
    final dangerPaint = Paint()..color = red..strokeWidth = 1.5;
    final warningPaint = Paint()..color = yellow..strokeWidth = 1.5;
    final basePaint = Paint()..color = line..strokeWidth = 1.5;
    final waterPaint = Paint()
      ..color = cyan
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 2. Skala grafik: sumbu Y = JARAK sensor (cm).
    // Sumbu TERBALIK: 0 cm di atas (air menempel sensor = BAHAYA),
    // nilai maksimum di bawah (air jauh = aman).
    const double rangeCm = 150.0; // skala sumbu 0 .. 150 cm
    const double batasBahaya = 50.0; // jarak <= 50 -> BAHAYA
    const double batasSiaga = 100.0; // jarak <= 100 -> SIAGA

    final double topY = h * 0.10; // jarak 0 (paling berbahaya)
    final double baseY = h * 0.87; // jarak maksimum
    double yForDistance(double distCm) {
      final clamped = distCm.clamp(0.0, rangeCm);
      final ratio = clamped / rangeCm; // 0 -> atas, 1 -> bawah
      return topY + ratio * (baseY - topY);
    }

    final double dangerY = yForDistance(batasBahaya); // garis BAHAYA (50)
    final double siagaY = yForDistance(batasSiaga); // garis SIAGA (100)

    // Zona: di atas garis Bahaya = zona merah (jarak < 50)
    final zonePaint = Paint()..color = red.withValues(alpha: 0.08);
    canvas.drawRect(
      Rect.fromLTRB(0, topY, w, dangerY),
      zonePaint,
    );

    _drawDashed(canvas, Offset(0, dangerY), Offset(w, dangerY), dangerPaint);
    _drawDashed(canvas, Offset(0, siagaY), Offset(w, siagaY), warningPaint);
    canvas.drawLine(Offset(0, baseY), Offset(w, baseY), basePaint);

    // Label ambang menempel di atas garisnya
    _drawLabel(canvas, 'Bahaya 50', Offset(0, dangerY - 14), red);
    _drawLabel(canvas, 'Siaga 100', Offset(0, siagaY - 14), yellow);

    // 3. Gambar garis data jarak (urutan terlama -> terbaru, kiri -> kanan)
    if (readings.isEmpty) {
      final path = Path()
        ..moveTo(0, yForDistance(80))
        ..lineTo(w, yForDistance(80));
      canvas.drawPath(path, waterPaint);
      return;
    }

    final data = List.from(readings.reversed);
    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final double x = w * i / (data.length - 1);
      final double y = yForDistance(data[i].level);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, waterPaint);

    // Titik jarak terkecil = permukaan air terdekat = paling berbahaya (kuning)
    final mostDanger =
        data.reduce((a, b) => a.level < b.level ? a : b);
    final dangerIdx = data.indexOf(mostDanger);
    final dx = w * dangerIdx / (data.length - 1);
    final dy = yForDistance(mostDanger.level);
    canvas.drawCircle(Offset(dx, dy), 4, Paint()..color = yellow);

    // Titik data terbaru (biru)
    final lastY = yForDistance(data.last.level);
    canvas.drawCircle(Offset(w, lastY), 4, Paint()..color = cyan);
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
    // Selalu repaint agar grafik selalu menampilkan data terbaru dari API
    return true;
  }
}
