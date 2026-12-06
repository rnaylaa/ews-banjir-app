import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class NotificationEvent {
  NotificationEvent({
    required this.title,
    required this.body,
    required this.jarakCm,
    required this.status,
    required this.waktu,
    this.isRead = false,
  });

  final String title;
  final String body;
  final double jarakCm;
  final String status;
  final String waktu;
  bool isRead;

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'jarak_cm': jarakCm,
        'status': status,
        'waktu': waktu,
        'is_read': isRead,
      };

  factory NotificationEvent.fromJson(Map<String, dynamic> json) =>
      NotificationEvent(
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        jarakCm: (json['jarak_cm'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String? ?? '',
        waktu: json['waktu'] as String? ?? '',
        isRead: json['is_read'] as bool? ?? false,
      );
}

class NotificationStore {
  NotificationStore._();

  static const String _key = 'notification_history';
  static const int maxHistory = 50;

  static Future<List<NotificationEvent>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_key) ?? const <String>[];
    return jsonList
        .map((e) {
          try {
            final map = jsonDecode(e) as Map<String, dynamic>;
            return NotificationEvent.fromJson(map);
          } catch (_) {
            return null;
          }
        })
        .whereType<NotificationEvent>()
        .toList(growable: false)
        .reversed
        .toList(growable: false);
  }

  static Future<void> save(NotificationEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_key) ?? <String>[];
    jsonList.insert(0, jsonEncode(event.toJson()));
    if (jsonList.length > maxHistory) {
      jsonList.removeRange(maxHistory, jsonList.length);
    }
    await prefs.setStringList(_key, jsonList);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
