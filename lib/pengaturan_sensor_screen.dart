
import 'package:flutter/material.dart';

class PengaturanSensorScreen extends StatefulWidget {
  const PengaturanSensorScreen({super.key});

  @override
  State<PengaturanSensorScreen> createState() =>
      _PengaturanSensorScreenState();
}

class _PengaturanSensorScreenState
    extends State<PengaturanSensorScreen> {
  int _selectedIndex = 3;

  bool _isOnline = true;
  bool _showDevice = false;
  bool _notification = true;
  bool _sound = true;
  bool _darkMode = true;
  bool _largeFont = false;
  bool _solarActive = true;

  static const cyan = Color(0xFF38C5F4);
  static const darkBg = Color(0xFF090D16);
  static const darkCard = Color(0xFF111927);
  static const darkCard2 = Color(0xFF152135);

  Color get bg => _darkMode ? darkBg : const Color(0xFFF1F5FA);
  Color get card => _darkMode ? darkCard : Colors.white;
  Color get card2 => _darkMode ? darkCard2 : const Color(0xFFEAF2FA);
  Color get textColor => _darkMode ? Colors.white : const Color(0xFF172334);
  Color get secondary => _darkMode
      ? const Color(0xFF9BAAC0)
      : const Color(0xFF64748B);
  Color get borderColor =>
      _darkMode ? const Color(0xFF243247) : const Color(0xFFDCE5EF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
  child: _selectedIndex == 3
      ? (_showDevice ? _devicePage() : _settingsPage())
      : _placeholderPage(),
),
      bottomNavigationBar: _bottomNav(),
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
          subtitle: _notification
              ? 'Peringatan diterima'
              : 'Notifikasi tidak diterima',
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
          subtitle: _sound ? 'Alarm berbunyi saat bahaya' : 'Peringatan tanpa suara',
          trailing: Switch(
            value: _sound,
            activeColor: cyan,
            onChanged: (v) => setState(() => _sound = v),
          ),
        ),

        const SizedBox(height: 10),

        _settingTile(
          icon: Icons.dark_mode_outlined,
          title: 'Mode gelap',
          subtitle: _darkMode ? 'Tampilan terang aktif' : 'Tampilan terang aktif',
          trailing: Switch(
            value: _darkMode,
            activeColor: cyan,
            onChanged: (v) => setState(() => _darkMode = v),
          ),
        ),

        const SizedBox(height: 10),

        _settingTile(
          icon: Icons.text_fields_rounded,
          title: 'Ukuran huruf',
          subtitle: _largeFont ? 'Besar' : 'Normal',
          onTap: () => setState(() => _largeFont = !_largeFont),
          trailing: Icon(
            Icons.chevron_right,
            color: secondary,
          ),
        ),

        const SizedBox(height: 10),

        _settingTile(
          icon: Icons.info_outline_rounded,
          title: 'Notifikasi dan alarm',
          subtitle: 'Peringatan saat kondisi berbahaya',
          onTap: _showNotificationInfo,
          trailing: Icon(Icons.chevron_right, color: secondary),
        ),

        const SizedBox(height: 10),

        _settingTile(
          icon: Icons.tune_rounded,
          title: 'Ambang batas & kontak',
          subtitle: 'Atur batas air dan nomor darurat',
          onTap: _showThresholdInfo,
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
        _topLabel(_isOnline ? 'Perangkat · Online' : 'Perangkat · Offline'),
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
                _isOnline ? 'Kuat' : 'Terputus',
                _isOnline ? '-59 dBm' : 'Cek jaringan',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _conditionCard(
                Icons.battery_6_bar_rounded,
                'Baterai',
                '82%',
                'Daya tersedia',
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        _solarCard(),

        const SizedBox(height: 12),

        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              setState(() => _isOnline = !_isOnline);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _isOnline
                        ? 'Perangkat berhasil terhubung'
                        : 'Perangkat disimulasikan offline',
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: cyan,
              foregroundColor: darkBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              _isOnline ? 'Segarkan status' : 'Coba hubungkan lagi',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),

        const SizedBox(height: 10),

        Text(
          _isOnline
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
                _isOnline ? Icons.circle : Icons.circle,
                color: _isOnline ? Colors.greenAccent : Colors.orange,
                size: 9,
              ),
              const SizedBox(width: 6),
              Text(
                _isOnline ? 'Online · Data diperbarui' : 'Offline · Koneksi terputus',
                style: TextStyle(
                  color: _isOnline ? Colors.greenAccent : Colors.orange,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _isOnline
                ? 'Terhubung ke titik pemantauan.'
                : 'Terakhir terhubung: 09.31',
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
        color: _darkMode
            ? const Color(0xFF0B302F)
            : const Color(0xFFE2F7F2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _darkMode
              ? const Color(0xFF154F4B)
              : const Color(0xFFB8E5D9),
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
                  _isOnline ? 'Listrik memadai' : 'Data belum diperbarui',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isOnline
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
                  _solarActive ? 'Mengisi baterai' : 'Status tidak diketahui',
                  style: TextStyle(color: secondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            _solarActive && _isOnline ? 'Aktif' : '—',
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
                    'Bok Malang · Sensor Online · 82%',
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
                        fontSize: _largeFont ? 17 : 14,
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
        color: _darkMode ? const Color(0xFF10243A) : const Color(0xFFE0F5FF),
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
        'Halaman ${titles[_selectedIndex]}\\n\\n'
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

  void _showNotificationInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: card,
        title: Text('Notifikasi dan alarm', style: TextStyle(color: textColor)),
        content: Text(
          'Pengaturan notifikasi dan suara alarm digunakan '
          'untuk memberikan peringatan saat kondisi level air berbahaya.',
          style: TextStyle(color: secondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showThresholdInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: card,
        title: Text('Ambang batas & kontak', style: TextStyle(color: textColor)),
        content: Text(
          'Pengaturan ambang batas dan kontak darurat '
          'dapat dikembangkan untuk mengatur batas level air '
          'dan nomor penerima peringatan.',
          style: TextStyle(color: secondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
