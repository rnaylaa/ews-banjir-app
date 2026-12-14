import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../controllers/beranda_controller.dart';
import '../widgets/beranda/beranda_header.dart';
import '../widgets/beranda/beranda_styles.dart';
import '../widgets/beranda/beranda_offline_view.dart';
import '../widgets/beranda/cuaca_card.dart';
import '../widgets/beranda/emergency_button.dart';
import '../widgets/beranda/status_banner_card.dart';
import '../widgets/beranda/trend_card.dart';
import '../widgets/beranda/water_level_card.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({
    super.key,
    this.onRiwayatTap,
    this.onNotifikasiTap,
  });

  final VoidCallback? onRiwayatTap;
  final VoidCallback? onNotifikasiTap;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BerandaController>();
    return Scaffold(
      backgroundColor: berandaBackground,
      body: Obx(() {
        if (controller.isOffline.value) {
          final status = controller.statusAir;
          return SafeArea(
            bottom: true,
            child: BerandaOfflineView(
              statusTerakhir: _formatStatus(status.judul),
              jarakTerakhirCm: controller.jarakSensor.value,
              waktuTerakhir: controller.waktuTerakhir.value,
              warnaStatusTerakhir: warnaStatus(status),
              onCobaLagi: controller.cobaLagi,
            ),
          );
        }

        return SafeArea(
          bottom: true,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BerandaHeader(controller: controller, onNotifikasiTap: onNotifikasiTap),
                const SizedBox(height: 18),
                StatusBannerCard(controller: controller),
                const SizedBox(height: 12),
                CuacaCard(controller: controller),
                const SizedBox(height: 12),
                WaterLevelCard(controller: controller),
                const SizedBox(height: 16),
                TrendCard(controller: controller, onRiwayatTap: onRiwayatTap),
                const SizedBox(height: 16),
                EmergencyButton(controller: controller),
              ],
            ),
          ),
        );
      }),
    );
  }

  String _formatStatus(String status) {
    return '${status[0]}${status.substring(1).toLowerCase()}';
  }
}
