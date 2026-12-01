import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/beranda_controller.dart';
import '../../models/water_level_model.dart';
import 'beranda_styles.dart';

class StatusBannerCard extends StatelessWidget {
  const StatusBannerCard({super.key, required this.controller});

  final BerandaController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.statusAir;
      final color = warnaStatus(status);
      return GestureDetector(
        onTap: controller.siklusSimulasiStatus,
        child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(
                switch (status) {
                  StatusAir.normal => Icons.check_rounded,
                  StatusAir.siaga => Icons.warning_amber_rounded,
                  StatusAir.bahaya => Icons.report_outlined,
                },
                color: berandaBackground,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.judul,
                    style: teksPoppins(
                      color: color,
                      size: 28,
                      weight: FontWeight.w700,
                    ).copyWith(height: 1.1),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status.deskripsiPeringatan,
                    style: teksPoppins(
                      color: const Color(0xFFD5DCE9),
                      size: 13,
                    ).copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      );
    });
  }
}
