import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/beranda_controller.dart';

class PengaturanSensorScreen extends StatefulWidget {
  const PengaturanSensorScreen({
    super.key,
    this.showBottomNav = true,
  });

  final bool showBottomNav;

  @override
  State<PengaturanSensorScreen> createState() =>
      _PengaturanSensorScreenState();
}

class _PengaturanSensorScreenState
    extends State<PengaturanSensorScreen> {
  int _selectedIndex = 3;

  bool _showDevice = false;
  bool _notification = true;
  bool _sound = true;

  // Nilai level baterai dibaca langsung dari BerandaController (state reaktif
  // GetX). Hanya baterai yang perlu disinkronkan ke widget lokal; status
  // online dibaca langsung lewat `isSensorOnline.value` saat render.
  late final BerandaController _controller;
  late final Worker _stateWorker;
  int _lastBateraiSeen = -1;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<BerandaController>();
    _lastBateraiSeen = _controller.levelBaterai.value?.round() ?? -1;
    _stateWorker = ever(_controller.levelBaterai, (double? value) {
      final persen = value?.round() ?? -1;
      if (persen != _lastBateraiSeen && mounted) {
        setState(() => _lastBateraiSeen = persen);
      }
    });
  }

  @override
  void dispose() {
    _stateWorker.dispose();
    super.dispose();
  }

  int get _bateraiLevel => _lastBateraiSeen;

  static const cyan = Color(0xFF38C5F4);
  static const darkBg = Color(0xFF090D16);
  static const darkCard = Color(0xFF111927);
  static const darkCard2 = Color(0xFF152135);

  Color get bg => darkBg;
  Color get card => darkCard;
  Color get card2 => darkCard2;
  Color get textColor => Colors.white;
  Color get secondary => const Color(0xFF9BAAC0);
  Color get borderColor => const Color(0xFF243247);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        bottom: false,
        child: _selectedIndex == 3
            ? (_showDevice ? _devicePage() : _settingsPage())
            : _placeholderPage(),
      ),
      bottomNavigationBar: widget.showBottomNav ? _bottomNav() : null,
    );
  }

  Widget _settingsPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _topLabel('EWS BOK MALANG'),
        const SizedBox(height: 12),
        Text(
          'Pengaturan',
          style: TextStyle(
            color: textColor,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),

        _deviceShortcut(),

        const SizedBox(height: 22),
        _sectionTitle('Preferensi aplikasi'),
        const SizedBox(height: 12),

        _settingTile(
          icon: Icons.notifications_none_rounded,
          title: 'Notifikasi',
          subtitle: _notification ? 'Aktif' : 'Nonaktif',
          trailing: Switch(
            value: _notification,
            activeColor: cyan,
            onChanged: (v) => setState(() => _notification = v),
          ),
        ),

        const SizedBox(height: 10),

        _settingTile(
          icon: Icons.volume_up_outlined,
          title: 'Suara alarm',
          subtitle: _sound ? 'Aktif' : 'Nonaktif',
          trailing: Switch(
            value: _sound,
            activeColor: cyan,
            onChanged: (v) => setState(() => _sound = v),
          ),
        ),

        const SizedBox(height: 10),

        _settingTile(
          icon: Icons.phone_in_talk_outlined,
          title: 'Daftar Kontak',
          subtitle: 'Atur batas air dan nomor darurat',
          onTap: () => Navigator.of(context).pushNamed('/kontak-darurat'),
          trailing: Icon(Icons.chevron_right, color: secondary),
        ),

        const SizedBox(height: 18),

        Text(
          'Pilangbango, Kota Madiun · Versi 1.0',
          textAlign: TextAlign.center,
          style: TextStyle(color: secondary, fontSize: 11),
        ),
      ],
    );
  }

  Widget _devicePage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => setState(() => _showDevice = false),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 8),
            _topLabel(_controller.isSensorOnline.value
                ? 'Perangkat · Online'
                : 'Perangkat · Offline'),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Perangkat & Sensor',
          style: TextStyle(
            color: textColor,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),

        _deviceCard(),

        const SizedBox(height: 12),

        _powerCard(),

        const SizedBox(height: 22),

        _sectionTitle('Kondisi perangkat'),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _conditionCard(
                Icons.wifi_rounded,
                'Sinyal WiFi',
                _controller.wifiRssi.value.isNaN
                    ? '—'
                    : '${_controller.wifiRssi.value.round()} dBm',
                _controller.isSensorOnline.value ? 'Terhubung' : 'Terputus',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _conditionCard(
                Icons.battery_6_bar_rounded,
                'Baterai',
                _lastBateraiSeen < 0 ? '—' : '${_lastBateraiSeen}%',
                _lastBateraiSeen < 0
                    ? 'Data belum ada'
                    : (_lastBateraiSeen <= 20 ? 'Kritis' : 'Daya tersedia'),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        _solarCard(),

        const SizedBox(height: 12),

        Obx(() {
          final isLoading = _controller.sedangMemuat.value;
          return SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _controller.cobaLagi(),
              style: ElevatedButton.styleFrom(
                backgroundColor: cyan,
                foregroundColor: darkBg,
                disabledBackgroundColor: cyan.withOpacity(0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: darkBg,
                      ),
                    )
                  : const Text(
                      'Segarkan status',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          );
        }),

        const SizedBox(height: 10),

        Text(
          _controller.isSensorOnline.value
              ? 'Pembaruan otomatis setiap 10 detik.'
              : 'Mode offline. Hubungkan perangkat untuk menerima data.',
          textAlign: TextAlign.center,
          style: TextStyle(color: secondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _deviceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBox(Icons.sensors_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sensor ultrasonik',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Jembatan Bok Malang',
                      style: TextStyle(color: secondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.circle,
                color: _controller.isSensorOnline.value
                    ? Colors.greenAccent
                    : Colors.orange,
                size: 9,
              ),
              const SizedBox(width: 6),
              Text(
                _controller.isSensorOnline.value
                    ? 'Online · Data diperbarui'
                    : 'Offline · Koneksi terputus',
                style: TextStyle(
                  color: _controller.isSensorOnline.value
                      ? Colors.greenAccent
                      : Colors.orange,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _controller.isSensorOnline.value
                ? 'Terhubung ke titik pemantauan.'
                : 'Terakhir terhubung: '
                    '${_controller.waktuTerakhir.value.isEmpty ? '—' : _controller.waktuTerakhir.value.substring(11, 16)}',
            style: TextStyle(color: secondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _powerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0B302F),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF154F4B),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.bolt_rounded, color: Colors.greenAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _controller.isSensorOnline.value
                      ? 'Listrik memadai'
                      : 'Data belum diperbarui',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _controller.isSensorOnline.value
                      ? 'Daya dari panel surya dan baterai.'
                      : 'Jangan gunakan data terakhir untuk memastikan kondisi.',
                  style: TextStyle(color: secondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _solarCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          const Icon(Icons.wb_sunny_outlined, color: Colors.orangeAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Panel surya',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _controller.panelSurya.value.isEmpty
                      ? 'Status tidak diketahui'
                      : _controller.panelSurya.value,
                  style: TextStyle(color: secondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '—',
            style: const TextStyle(
              color: Colors.greenAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _deviceShortcut() {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => setState(() => _showDevice = true),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            _iconBox(Icons.sensors_rounded),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Perangkat & sensor',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Bok Malang · Sensor Online · '
                    '${_bateraiLevel < 0 ? '—' : '$_bateraiLevel%'}',
                    style: TextStyle(color: secondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: secondary),
          ],
        ),
      ),
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Material(
      color: card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(icon, color: cyan, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(color: secondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _conditionCard(
    IconData icon,
    String title,
    String value,
    String subtitle,
  ) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: cyan, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: secondary, fontSize: 11),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(color: secondary, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF10243A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: cyan, size: 21),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    );
  }

  Widget _topLabel(String title) {
    return Text(
      title,
      style: TextStyle(
        color: secondary,
        fontSize: 11,
        letterSpacing: 0.4,
      ),
    );
  }

  Widget _placeholderPage() {
    final titles = ['Beranda', 'Riwayat', 'Notifikasi'];
    return Center(
      child: Text(
        'Halaman ${titles[_selectedIndex]}\n\n'
        'Bagian ini dikerjakan anggota lain.',
        textAlign: TextAlign.center,
        style: TextStyle(color: textColor),
      ),
    );
  }

  Widget _bottomNav() {
    return NavigationBar(
      backgroundColor: card,
      indicatorColor: cyan.withOpacity(0.16),
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        setState(() {
          _selectedIndex = index;
          _showDevice = false;
        });
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(Icons.show_chart_rounded),
          selectedIcon: Icon(Icons.show_chart_rounded),
          label: 'Riwayat',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_none_rounded),
          selectedIcon: Icon(Icons.notifications_rounded),
          label: 'Notifikasi',
        ),
        NavigationDestination(
          icon: Icon(Icons.tune_rounded),
          selectedIcon: Icon(Icons.tune_rounded),
          label: 'Pengaturan',
        ),
      ],
    );
  }
}
