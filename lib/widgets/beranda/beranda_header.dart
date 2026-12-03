import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../controllers/beranda_controller.dart';
import 'beranda_styles.dart';

class BerandaHeader extends StatelessWidget {
  const BerandaHeader({super.key, required this.controller});

  final BerandaController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PEMANTAUAN LEVEL AIR',
                style: teksPoppins(
                  color: berandaMuted,
                  size: 11,
                ).copyWith(letterSpacing: 0.6),
              ),
              const SizedBox(height: 2),
              Text(
                'Bok Malang, Kali Piring',
                style: teksPoppins(
                  color: Colors.white,
                  size: 20,
                  weight: FontWeight.w700,
                ).copyWith(height: 1.25),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Obx(() {
                final online = controller.isSensorOnline.value;
                final color = online
                    ? const Color(0xFF2DD4A0)
                    : const Color(0xFFFF6B73);
                return Tooltip(
                  message: 'Ketuk untuk muat ulang data realtime',
                  child: InkWell(
                    onTap: controller.cobaLagi,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            online ? 'Sensor Online' : 'Sensor Offline',
                            style: teksPoppins(color: berandaMuted, size: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const _NotificationButton(),
      ],
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 58,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: berandaCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: berandaBorder),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFFF6B73),
                shape: BoxShape.circle,
              ),
              child: Text(
                '2',
                style: teksPoppins(
                  color: Colors.white,
                  size: 11,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
