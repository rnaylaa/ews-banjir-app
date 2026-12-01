import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/beranda_controller.dart';
import '../../models/water_level_model.dart';
import 'beranda_styles.dart';

class EmergencyButton extends StatelessWidget {
  const EmergencyButton({super.key, required this.controller});

  final BerandaController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.statusAir;
      final background = switch (status) {
        StatusAir.normal => Colors.transparent,
        StatusAir.siaga => const Color(0xFFFFC43D).withValues(alpha: 0.10),
        StatusAir.bahaya => const Color(0xFFD7263D),
      };
      final border = switch (status) {
        StatusAir.normal => const Color(0xFF2A3550),
        StatusAir.siaga => const Color(0xFFFFC43D).withValues(alpha: 0.65),
        StatusAir.bahaya => const Color(0xFFD7263D),
      };
      final foreground = status == StatusAir.siaga
          ? const Color(0xFFFFC43D)
          : Colors.white;
      return Material(
        color: background,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showEmergencySheet(context),
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.phone_in_talk_outlined, color: foreground, size: 20),
                const SizedBox(width: 12),
                Text(
                  'Hubungi BPBD / Darurat',
                  style: teksPoppins(
                    color: foreground,
                    size: 14,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  void _showEmergencySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: berandaCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Nomor Darurat',
                style: teksPoppins(
                  color: Colors.white,
                  size: 17,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _EmergencyContact(
                name: 'BPBD Kota Malang',
                number: 'Nomor sedang diperbarui',
                icon: Icons.location_city_outlined,
              ),
              const Divider(color: Colors.white12, height: 20),
              const _EmergencyContact(
                name: 'Layanan Darurat',
                number: '112',
                icon: Icons.phone_in_talk_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyContact extends StatelessWidget {
  const _EmergencyContact({
    required this.name,
    required this.number,
    required this.icon,
  });

  final String name;
  final String number;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF36C6F4), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            name,
            style: teksPoppins(
              color: Colors.white,
              size: 12,
              weight: FontWeight.w500,
            ),
          ),
        ),
        Text(number, style: teksPoppins(color: berandaMuted, size: 10)),
      ],
    );
  }
}
