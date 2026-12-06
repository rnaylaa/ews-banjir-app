import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/emergency_contact_store.dart';
import '../widgets/beranda/beranda_styles.dart';

class KontakDaruratPage extends StatefulWidget {
  const KontakDaruratPage({super.key});

  @override
  State<KontakDaruratPage> createState() => _KontakDaruratPageState();
}

class _KontakDaruratPageState extends State<KontakDaruratPage> {
  List<EmergencyContact> _contacts = const [];
  Object? _loadError;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final contacts = await EmergencyContactStore.load();
      if (!mounted) return;
      setState(() {
        _contacts = contacts;
        _isLoading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  Future<void> _editContact(EmergencyContact contact) async {
    final phone = await showDialog<String>(
      context: context,
      builder: (context) => _EditContactDialog(contact: contact),
    );
    if (phone == null) return;

    try {
      await EmergencyContactStore.save(contact.id, phone);
      if (!mounted) return;
      setState(() {
        _contacts = _contacts
            .map(
              (item) => item.id == contact.id ? item.copyWith(phone: phone) : item,
            )
            .toList(growable: false);
      });
      _showMessage('Nomor kontak berhasil disimpan di perangkat ini.');
    } on Object catch (error) {
      if (!mounted) return;
      _showMessage('Gagal menyimpan nomor kontak: $error');
    }
  }

  Future<void> _callContact(EmergencyContact contact) async {
    if (contact.phone.isEmpty) {
      _showMessage('Atur nomor kontak terlebih dahulu.');
      return;
    }

    try {
      final launched = await launchUrl(contact.phoneUri);
      if (!launched && mounted) {
        _showMessage('Perangkat tidak dapat membuka aplikasi telepon.');
      }
    } on Object catch (error) {
      if (mounted) {
        _showMessage('Gagal membuka aplikasi telepon: $error');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: berandaBackground,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: berandaCyan),
              )
            : _loadError != null
            ? _buildLoadError()
            : _buildContacts(),
      ),
    );
  }

  Widget _buildLoadError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Kontak gagal dimuat: $_loadError',
              textAlign: TextAlign.center,
              style: teksPoppins(color: berandaDescription, size: 13),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _loadContacts,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContacts() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                tooltip: 'Kembali ke Pengaturan',
                icon: const Icon(
                  Icons.chevron_left,
                  color: berandaCyan,
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              Text(
                'Pengaturan',
                style: teksPoppins(color: berandaCyan, size: 13),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Kontak Darurat',
            style: teksPoppins(
              color: const Color(0xFFEDF3FF),
              size: 25,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF103046),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Siapkan kontak sebelum darurat',
                  style: teksPoppins(
                    color: const Color(0xFF9BDAF3),
                    size: 13,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Nomor belum tersedia pada data contoh. '
                  'Masukkan nomor resmi yang sudah diverifikasi.',
                  style: teksPoppins(
                    color: berandaDescription,
                    size: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final contact in _contacts) ...[
            _ContactCard(
              contact: contact,
              onEdit: () => _editContact(contact),
              onCall: () => _callContact(contact),
            ),
            const SizedBox(height: 14),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2A1520),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: berandaDanger.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Utamakan keselamatan',
                  style: teksPoppins(
                    color: berandaDangerLight,
                    size: 14,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Jauhi bantaran sungai dan ikuti arahan petugas. '
                  'Jangan menunggu air naik.',
                  style: teksPoppins(color: berandaDescription, size: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.contact,
    required this.onEdit,
    required this.onCall,
  });

  final EmergencyContact contact;
  final VoidCallback onEdit;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
      decoration: dekorasiKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: onCall,
                tooltip: 'Hubungi ${contact.name}',
                icon: const Icon(
                  Icons.phone_outlined,
                  color: berandaCyan,
                  size: 21,
                ),
                padding: const EdgeInsets.only(right: 10),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: teksPoppins(
                        color: const Color(0xFFEDF3FF),
                        size: 14,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      contact.description,
                      style: teksPoppins(color: berandaMuted, size: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  contact.phone.isEmpty ? 'Nomor belum diatur' : contact.phone,
                  style: teksPoppins(
                    color: contact.phone.isEmpty
                        ? berandaMuted
                        : berandaDescription,
                    size: 11,
                  ),
                ),
              ),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  foregroundColor: berandaCyan,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(40, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  contact.phone.isEmpty ? 'Atur nomor ›' : 'Ubah nomor ›',
                  style: teksPoppins(
                    color: berandaCyan,
                    size: 12,
                    weight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditContactDialog extends StatefulWidget {
  const _EditContactDialog({required this.contact});

  final EmergencyContact contact;

  @override
  State<_EditContactDialog> createState() => _EditContactDialogState();
}

class _EditContactDialogState extends State<_EditContactDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.contact.phone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Nomor telepon wajib diisi.';
    if (!RegExp(r'^\+?[0-9][0-9\s-]{5,14}$').hasMatch(phone)) {
      return 'Masukkan nomor telepon yang valid.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: berandaCard,
      title: Text(
        'Atur ${widget.contact.name}',
        style: teksPoppins(
          color: Colors.white,
          size: 17,
          weight: FontWeight.w600,
        ),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Nomor telepon',
            hintText: 'Contoh: 08xxxxxxxxxx',
            prefixIcon: Icon(Icons.phone_outlined),
          ),
          validator: _validatePhone,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _phoneController.text.trim());
  }
}
