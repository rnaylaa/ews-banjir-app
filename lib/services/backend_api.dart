import 'dart:convert';
import 'package:http/http.dart' as http;

class BackendApi {
  BackendApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  /// Langsung ambil data dari Firebase hasil proses backend
  final String firebaseBaseUrl =
      'https://asdfghjkl-524ca-default-rtdb.asia-southeast1.firebasedatabase.app';

  Future<HistoryPayload> fetchHistory() async {
    final response = await _client
        .get(Uri.parse('$firebaseBaseUrl/processed_data.json'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data (${response.statusCode})');
    }

    final data = jsonDecode(response.body);
    if (data == null) {
      return const HistoryPayload(readings: [], stats: HistoryStats.empty());
    }

    return HistoryPayload.fromJson(data as Map<String, dynamic>);
  }

  /// Ambil data sensor terbaru dari node ews_realtime di Firebase.
  Future<RealtimeReading> fetchRealtime() async {
    final response = await _client
        .get(Uri.parse('$firebaseBaseUrl/ews_realtime.json'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data realtime (${response.statusCode})');
    }

    final data = jsonDecode(response.body);
    if (data == null) {
      return const RealtimeReading(jarakCm: 0, status: 'Normal', waktu: '');
    }
    return RealtimeReading.fromJson(data as Map<String, dynamic>);
  }
}

class RealtimeReading {
  const RealtimeReading({
    required this.jarakCm,
    required this.status,
    required this.waktu,
    this.baterai,
    this.panelSurya,
    this.wifiRssi,
  });

  final double jarakCm;
  final String status;
  final String waktu;

  /// Persentase baterai sensor (0-100) yang dikirim langsung ke Firebase node
  /// `ews_realtime` sebagai angka murni tanpa tanda "%".
  final double? baterai;

  /// Status panel surya dari Firebase (`panel_surya`, mis. "Aktif" / "Tidak aktif").
  final String? panelSurya;

  /// Kekuatan sinyal WiFi dalam dBm dari Firebase (`wifi_rssi`, mis. -62).
  final double? wifiRssi;

  factory RealtimeReading.fromJson(Map<String, dynamic> json) {
    return RealtimeReading(
      jarakCm: (json['jarak_cm'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'Normal',
      waktu: json['waktu'] as String? ?? '',
      baterai: (json['baterai'] as num?)?.toDouble(),
      panelSurya: json['panel_surya'] as String?,
      wifiRssi: (json['wifi_rssi'] as num?)?.toDouble(),
    );
  }
}

class HistoryPayload {
  const HistoryPayload({required this.readings, required this.stats});

  final List<ReadingItem> readings;
  final HistoryStats stats;

  factory HistoryPayload.fromJson(Map<String, dynamic> json) {
    final readingsRaw = json['readings'] as List<dynamic>? ?? const [];
    return HistoryPayload(
      readings: readingsRaw
          .map((e) => ReadingItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      stats: HistoryStats.fromJson(
        json['stats'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

class ReadingItem {
  const ReadingItem({
    required this.level,
    required this.timestamp,
    required this.status,
    this.waktu = '',
  });

  final double level;
  final DateTime timestamp;
  final String status;
  final String waktu;

  factory ReadingItem.fromJson(Map<String, dynamic> json) {
    return ReadingItem(
      level: (json['level'] as num?)?.toDouble() ?? 0,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      status: json['status'] as String? ?? 'Normal',
      waktu: json['waktu'] as String? ?? '',
    );
  }
}

class HistoryStats {
  const HistoryStats({
    required this.average,
    required this.highest,
    required this.lowest,
    required this.totalEvents,
    required this.siagaCount,
    required this.bahayaCount,
  });

  const HistoryStats.empty()
      : average = 0,
        highest = 0,
        lowest = 0,
        totalEvents = 0,
        siagaCount = 0,
        bahayaCount = 0;

  final double average;
  final double highest;
  final double lowest;
  final int totalEvents;
  final int siagaCount;
  final int bahayaCount;

  factory HistoryStats.fromJson(Map<String, dynamic> json) {
    return HistoryStats(
      average: (json['average'] as num?)?.toDouble() ?? 0,
      highest: (json['highest'] as num?)?.toDouble() ?? 0,
      lowest: (json['lowest'] as num?)?.toDouble() ?? 0,
      totalEvents: (json['total_events'] as num?)?.toInt() ?? 0,
      siagaCount: (json['siaga_count'] as num?)?.toInt() ?? 0,
      bahayaCount: (json['bahaya_count'] as num?)?.toInt() ?? 0,
    );
  }
}
