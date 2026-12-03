import 'package:shared_preferences/shared_preferences.dart';

class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.description,
    this.phone = '',
  });

  final String id;
  final String name;
  final String description;
  final String phone;

  Uri get phoneUri => Uri(
    scheme: 'tel',
    path: phone.replaceAll(RegExp(r'[\s-]'), ''),
  );

  EmergencyContact copyWith({String? phone}) => EmergencyContact(
    id: id,
    name: name,
    description: description,
    phone: phone ?? this.phone,
  );
}

class EmergencyContactStore {
  EmergencyContactStore._();

  static const List<EmergencyContact> defaults = [
    EmergencyContact(
      id: 'bpbd',
      name: 'BPBD Kota Madiun',
      description: 'Penanganan banjir dan evakuasi',
    ),
    EmergencyContact(
      id: 'rt19',
      name: 'Ketua RT 19',
      description: 'Koordinasi warga sekitar sungai',
    ),
    EmergencyContact(
      id: 'rt20',
      name: 'Ketua RT 20',
      description: 'Koordinasi warga sekitar sungai',
    ),
  ];

  static String _key(String id) => 'emergency_contact_$id';

  static Future<List<EmergencyContact>> load() async {
    final preferences = await SharedPreferences.getInstance();
    return defaults
        .map(
          (contact) => contact.copyWith(
            phone: preferences.getString(_key(contact.id)) ?? '',
          ),
        )
        .toList(growable: false);
  }

  static Future<void> save(String id, String phone) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_key(id), phone.trim());
    if (!saved) {
      throw StateError('Nomor kontak gagal disimpan di perangkat.');
    }
  }
}
