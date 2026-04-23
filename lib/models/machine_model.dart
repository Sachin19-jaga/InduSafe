// lib/models/machine_model.dart
import 'dart:convert';

class Machine {
  final String id, name, zone, icon, status;
  final double? temp, vibration, pressure;
  final String? failureMsg;
  final String uptime, lastChecked;
  final int healthScore;
  final List<Map<String, dynamic>> history;

  Machine({
    required this.id, required this.name, required this.zone,
    required this.icon, required this.status,
    this.temp, this.vibration, this.pressure, this.failureMsg,
    required this.uptime, required this.lastChecked,
    required this.healthScore, required this.history,
  });

  String get aiRecommendation {
    final t = temp ?? 0;
    if (t >= 90) return 'Shut down immediately';
    if (t >= 70) return 'Check cooling system';
    return 'Normal operation';
  }

  factory Machine.fromJson(Map<String, dynamic> j) => Machine(
    id:          j['id']?.toString()     ?? '',
    name:        j['name']?.toString()   ?? '',
    zone:        j['zone']?.toString()   ?? '',
    icon:        j['icon']?.toString()   ?? '⚙️',
    status:      j['status']?.toString() ?? 'offline',
    temp:        _toDouble(j['temp']),
    vibration:   _toDouble(j['vibration']),
    pressure:    _toDouble(j['pressure']),
    failureMsg:  j['failureMsg']?.toString(),
    uptime:      j['uptime']?.toString()      ?? '0h',
    lastChecked: j['lastChecked']?.toString() ?? '',
    healthScore: _toInt(j['healthScore']),
    history: (j['history'] as List<dynamic>? ?? [])
        .map((e) {
          final map = Map<String, dynamic>.from(e as Map);
          // Normalize 'v' to double regardless of whether it arrived as String or num
          if (map['v'] != null && map['v'] is! num) {
            map['v'] = double.tryParse(map['v'].toString()) ?? 0.0;
          }
          return map;
        }).toList(),
  );

  static double? _toDouble(dynamic v) =>
      v == null ? null : double.tryParse(v.toString());
  static int _toInt(dynamic v) =>
      v == null ? 50 : int.tryParse(v.toString()) ?? 50;

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'zone': zone, 'icon': icon,
    'status': status, 'temp': temp, 'vibration': vibration,
    'pressure': pressure, 'failureMsg': failureMsg,
    'uptime': uptime, 'lastChecked': lastChecked, 'healthScore': healthScore,
  };

  String toJsonString() => jsonEncode(toJson());
}

// Simplified AlertLog — matches offline local storage format
class AlertLog {
  final String machineName, action, status;
  final DateTime timestamp;

  AlertLog({
    required this.machineName,
    required this.action,
    required this.status,
    required this.timestamp,
  });

  factory AlertLog.fromJson(Map<String, dynamic> j) => AlertLog(
    machineName: j['machineName']?.toString() ?? '',
    action:      j['action']?.toString()      ?? '',
    status:      j['status']?.toString()      ?? '',
    timestamp:   DateTime.tryParse(j['timestamp']?.toString() ?? '') ?? DateTime.now(),
  );
}
