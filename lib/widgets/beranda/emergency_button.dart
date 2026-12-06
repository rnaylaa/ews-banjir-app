import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/beranda_controller.dart';
import '../../models/water_level_model.dart';
import '../../services/emergency_contact_store.dart';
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
          onTap: () => showEmergencyContactsBottomSheet(context),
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
}

void showEmergencyContactsBottomSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: berandaCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _EmergencyContactsSheet(),
  );
}

class _EmergencyContactsSheet extends StatefulWidget {
  const _EmergencyContactsSheet();

  @override
  State<_EmergencyContactsSheet> createState() =>
      _EmergencyContactsSheetState();
}

class _EmergencyContactsSheetState extends State<_EmergencyContactsSheet> {
  late Future<List<EmergencyContact>> _contactsFuture;

  @override
  void initState() {
    super.initState();
    _contactsFuture = EmergencyContactStore.load();
  }

  Future<void> _call(EmergencyContact contact) async {
    if (contact.phone.isEmpty) {
      _showMessage('Atur nomor kontak terlebih dahulu di Pengaturan.');
      return;
    }

    try {
      final launched = await launchUrl(contact.phoneUri);
      if (!launched && mounted) {
        _showMessage('Perangkat tidak dapat membuka aplikasi telepon.');
      }
    } on Object catch (error) {
      if (mounted) _showMessage('Gagal membuka aplikasi telepon: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
              'Kontak Darurat',
              style: teksPoppins(
                color: Colors.white,
                size: 17,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<EmergencyContact>>(
              future: _contactsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: CircularProgressIndicator(color: berandaCyan),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kontak gagal dimuat: ${snapshot.error}',
                        style: teksPoppins(color: berandaDescription, size: 12),
                      ),
                      TextButton(
                        onPressed: () => setState(
                          () => _contactsFuture = EmergencyContactStore.load(),
                        ),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  );
                }

                final contacts = snapshot.data ?? const <EmergencyContact>[];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < contacts.length; i++) ...[
                      if (i > 0)
                        const Divider(color: Colors.white12, height: 20),
                      _EmergencyContact(
                        contact: contacts[i],
                        onTap: () => _call(contacts[i]),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Nomor yang belum diatur dapat ditambahkan di Pengaturan.',
              style: teksPoppins(color: berandaMuted, size: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyContact extends StatelessWidget {
  const _EmergencyContact({required this.contact, required this.onTap});

  final EmergencyContact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const Icon(
              Icons.phone_in_talk_outlined,
              color: Color(0xFF36C6F4),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: teksPoppins(
                      color: Colors.white,
                      size: 12,
                      weight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.phone.isEmpty
                        ? 'Nomor belum diatur'
                        : contact.phone,
                    style: teksPoppins(color: berandaMuted, size: 10),
                  ),
                ],
              ),
            ),
            if (contact.phone.isNotEmpty)
              const Icon(Icons.call, color: berandaCyan, size: 18),
          ],
        ),
      ),
    );
  }
}
