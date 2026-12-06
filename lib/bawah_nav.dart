import 'package:material_ui/material_ui.dart';

enum TabId { beranda, riwayat, notifikasi, pengaturan }

class BawahNav extends StatefulWidget {
  final TabId active;
  final void Function(TabId) onTabChanged;

  const BawahNav({
    super.key,
    required this.active,
    required this.onTabChanged,
  });

  @override
  State<BawahNav> createState() => _BawahNavState();
}

class _BawahNavState extends State<BawahNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _indicatorAnim;

  static const int _tabCount = 4;
  static const double _barHeight = 84.0;
  static const double _iconSize = 22.0;
  static const double _labelSize = 15.0;
  static const double _tabWidth = 90.25;
  static const double _paddingX = 10.0;
  static const double _gestureIndicatorWidth = 108.0;
  static const double _gestureIndicatorHeight = 4.0;

  // spaceEvenly gap = (availWidth - totalTabWidth) / (tabCount + 1)
  static const double _availWidth = 390 - 2 * _paddingX; // 370
  static const double _totalTabWidth = _tabCount * _tabWidth; // 361
  static const double _gap = (_availWidth - _totalTabWidth) / (_tabCount + 1); // 1.8

  static const Map<TabId, IconData> _icons = {
    TabId.beranda: Icons.home_outlined,
    TabId.riwayat: Icons.insert_chart_outlined,
    TabId.notifikasi: Icons.notifications_outlined,
    TabId.pengaturan: Icons.settings_outlined,
  };

  static const Map<TabId, String> _labels = {
    TabId.beranda: 'Beranda',
    TabId.riwayat: 'Riwayat',
    TabId.notifikasi: 'Notifikasi',
    TabId.pengaturan: 'Pengaturan',
  };

  @override
  void initState() {
    super.initState();
    _indicatorAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _syncIndicator();
  }

  @override
  void didUpdateWidget(BawahNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _syncIndicator();
    }
  }

  void _syncIndicator() {
    final target = TabId.values.indexOf(widget.active).toDouble();
    _indicatorAnim
      ..value = 0
      ..forward()
      ..animateTo(
        target,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
      );
  }

  double _indicatorLeft(double t) =>
      _paddingX + (_tabWidth + _gap) * t + _tabWidth / 2 -
      _gestureIndicatorWidth / 2;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: _barHeight,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 8,
            left: _paddingX,
            right: _paddingX,
            bottom: 8,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(_tabCount, (i) {
                final id = TabId.values[i];
                final isActive = id == widget.active;
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => widget.onTabChanged(id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: _tabWidth,
                    height: 57,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _icons[id]!,
                          color: isActive
                              ? const Color(0xFF38C5F4)
                              : Colors.white54,
                          size: _iconSize,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _labels[id]!,
                          style: TextStyle(
                            fontSize: _labelSize,
                            color: isActive
                                ? const Color(0xFF38C5F4)
                                : Colors.white54,
                            fontWeight: isActive
                                ? FontWeight.w500
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          Positioned(
            bottom: 8,
            child: AnimatedBuilder(
              animation: _indicatorAnim,
              builder: (context, child) {
                final left = _indicatorLeft(_indicatorAnim.value);
                return Transform.translate(
                  offset: Offset(left, 0),
                  child: Container(
                    width: _gestureIndicatorWidth,
                    height: _gestureIndicatorHeight,
                    decoration: BoxDecoration(
                      color: const Color(0xFF38C5F4),
                      borderRadius: BorderRadius.circular(
                        _gestureIndicatorHeight / 2,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _indicatorAnim.dispose();
    super.dispose();
  }
}
