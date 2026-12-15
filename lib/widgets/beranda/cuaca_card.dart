import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../controllers/beranda_controller.dart';
import '../../models/cuaca_model.dart';
import 'beranda_styles.dart';

class CuacaCard extends StatelessWidget {
  const CuacaCard({super.key, required this.controller});

  final BerandaController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cuaca = controller.dataCuaca.value;

      // Error / belum ada data
      if (cuaca == null) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: dekorasiKartu(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.cloud_off_rounded,
                      color: berandaMuted, size: 22),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Data cuaca Pilangbango belum tersedia',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Data cuaca belum tersedia di Firebase. '
                'Sistem sedang menunggu sinkronisasi dari BMKG.',
                style: teksPoppins(color: berandaMuted, size: 10),
              ),
            ],
          ),
        );
      }

      final isBahaya = cuaca.statusPeringatan == 'AWAS';
      final isSiaga = cuaca.statusPeringatan == 'SIAGA';
      final isWaspada = cuaca.statusPeringatan == 'WASPADA';
      final statusColor = isBahaya
          ? berandaDanger
          : isSiaga
              ? berandaWarning
              : isWaspada
                  ? const Color(0xFFFFC43D)
                  : berandaSuccess;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 13),
        decoration: dekorasiKartu(
          borderColor: statusColor.withValues(alpha: 0.45),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud_queue_rounded,
                    color: berandaCyan, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cuaca Pilangbango (Kali Piring)',
                        style: teksPoppins(
                          color: Colors.white,
                          size: 13,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cuaca.deskripsiCuaca,
                        style: teksPoppins(
                          color: berandaMuted,
                          size: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.update_rounded,
                              color: berandaMuted, size: 10),
                          const SizedBox(width: 4),
                          Text(
                            'Diperbarui ${_waktuWib(cuaca.updatedAt)}'
                            '${cuaca.isStale ? ' (cache lama)' : ''}',
                            style: teksPoppins(
                              color: berandaMuted.withValues(alpha: 0.8),
                              size: 9,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${cuaca.suhu.round()}°C',
                      style: teksPoppins(
                        color: Colors.white,
                        size: 22,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text('${cuaca.curahHujan.round()} mm',
                        style:
                            teksPoppins(color: berandaMuted, size: 10)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _Badge(
                  label: cuaca.statusPeringatan,
                  color: statusColor,
                ),
                const SizedBox(width: 8),
                const Icon(Icons.bolt_rounded, color: berandaMuted, size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    cuaca.pesanPeringatan,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: teksPoppins(color: berandaMuted, size: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const _Divider(),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.schedule_rounded,
                    color: berandaCyan, size: 14),
                const SizedBox(width: 6),
                Text('Prakiraan 24 jam (8 slot)',
                    style: teksPoppins(
                        color: berandaMuted, size: 11)),
                const Spacer(),
                Text(
                  cuaca.prakiraan24Jam.isEmpty
                      ? '—'
                      : '${cuaca.prakiraan24Jam.first.waktu} – '
                          '${cuaca.prakiraan24Jam.last.waktu}',
                  style: teksPoppins(color: Colors.white54, size: 10),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (cuaca.prakiraan24Jam.isEmpty)
              Text(
                'Belum ada data prakiraan dari BMKG.',
                style: teksPoppins(color: berandaMuted, size: 10),
              )
            else
              _PrakiraanStrip(slots: cuaca.prakiraan24Jam),
          ],
        ),
      );
    });
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        label,
        style: teksPoppins(
          color: color,
          size: 9,
          weight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: berandaBorder);
  }
}

class _PrakiraanStrip extends StatelessWidget {
  const _PrakiraanStrip({required this.slots});

  final List<CuacaSlot> slots;

  @override
  Widget build(BuildContext context) {
    final shown = slots.take(8).toList();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        children: [
          for (final slot in shown) ...[
            _Slot(slot: slot),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.slot});

  final CuacaSlot slot;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(slot.waktu,
            style: teksPoppins(color: berandaMuted, size: 9)),
        const SizedBox(height: 4),
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF16233B),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '${slot.suhu.round()}°',
            style: teksPoppins(color: Colors.white, size: 11),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 50,
          child: Text(
            slot.deskripsi,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: teksPoppins(color: berandaMuted, size: 8),
          ),
        ),
      ],
    );
  }
}

String _waktuWib(DateTime? utc) {
  if (utc == null) return '-';
  final wib = utc.add(const Duration(hours: 7));
  return '${wib.day}/${wib.month} ${wib.hour.toString().padLeft(2, '0')}:${wib.minute.toString().padLeft(2, '0')} WIB';
}
