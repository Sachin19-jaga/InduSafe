// lib/services/api_service.dart
// FULLY OFFLINE — no backend, no internet needed.
// Simulates realistic live sensor drift every poll cycle.

import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/machine_model.dart';

class ApiService {
  static final _rng = Random();
  static final Map<String, _SensorState> _state = {};

  // ── Machines ──
  static Future<List<Machine>> fetchMachines() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _simulatedMachines();
  }

  // ── Logs stored locally ──
  static Future<List<AlertLog>> fetchLogs() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getStringList('local_logs') ?? [];
      final List<AlertLog> result = [];
      for (final s in raw.reversed) {
        final parts = s.split('||');
        result.add(AlertLog(
          machineName: parts.length > 1 ? parts[1] : 'Unknown',
          action:      parts.length > 2 ? parts[2] : '',
          status:      parts.length > 4 ? parts[4] : 'unknown',
          timestamp:   DateTime.tryParse(parts.length > 3 ? parts[3] : '') ?? DateTime.now(),
        ));
      }
      return result;
    } catch (_) {
      return [];
    }
  }

  // ── Report — save locally ──
  static Future<bool> reportIssue(Machine m) async {
    try {
      final p = await SharedPreferences.getInstance();
      final logs = p.getStringList('local_logs') ?? [];
      // format: id||name||action||timestamp||status
      final entry = '${m.id}||${m.name}||Reported||${DateTime.now().toIso8601String()}||${m.status}';
      logs.add(entry);
      if (logs.length > 50) logs.removeAt(0);
      await p.setStringList('local_logs', logs);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Acknowledge — save locally ──
  static Future<bool> acknowledge(String id) async {
    try {
      final p = await SharedPreferences.getInstance();
      final logs = p.getStringList('local_logs') ?? [];
      final entry = '$id||Machine $id||Acknowledged||${DateTime.now().toIso8601String()}||acknowledged';
      logs.add(entry);
      if (logs.length > 50) logs.removeAt(0);
      await p.setStringList('local_logs', logs);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Email — offline: just log locally ──
  static Future<Map<String, dynamic>> sendEmail({
    required String email,
    required List<Machine> machines,
    required String type,
  }) async {
    try {
      final p = await SharedPreferences.getInstance();
      final logs = p.getStringList('email_logs') ?? [];
      logs.add('$email||$type||${DateTime.now().toIso8601String()}');
      await p.setStringList('email_logs', logs);
    } catch (_) {}
    return {'success': true, 'message': 'Saved offline. Will send when connected.'};
  }

  // ── Health — always offline ──
  static Future<bool> health() async => false;

  // ── Simulated live machines ──
  static List<Machine> _simulatedMachines() {
    final specs = [
      _Spec('m1', 'CNC Lathe Unit',   'Zone A', '⚙️', 63.0,  0.6, 4.7, 90),
      _Spec('m2', 'Hydraulic Press',  'Zone A', '🔩', 84.0,  2.8, 3.1, 55),
      _Spec('m3', 'Conveyor Belt',    'Zone B', '📦', 108.0, 6.2, 1.5, 18),
      _Spec('m4', 'Welding Robot',    'Zone B', '🤖', 61.0,  0.5, 4.9, 92),
      _Spec('m5', 'Air Compressor',   'Zone C', '💨', 79.0,  3.1, 2.8, 60),
    ];

    final machines = specs.map((spec) {
      if (!_state.containsKey(spec.id)) {
        _state[spec.id] = _SensorState(
          temp: spec.baseTemp, vibration: spec.baseVib, pressure: spec.basePres,
        );
      }
      final s = _state[spec.id]!;
      final drift = spec.baseTemp >= 100 ? 0.8 : 0.4;
      s.temp      = _clamp(s.temp      + (_rng.nextDouble() - 0.45) * drift * 2,  spec.baseTemp - 6, spec.baseTemp + 6);
      s.vibration = _clamp(s.vibration + (_rng.nextDouble() - 0.45) * drift * 0.3, 0.1, spec.baseVib + 1.5);
      s.pressure  = _clamp(s.pressure  + (_rng.nextDouble() - 0.45) * drift * 0.2, 0.5, spec.basePres + 1);

      String status; String? failureMsg; int health;
      if (s.temp >= 100) {
        status = 'critical'; failureMsg = 'Overheating! Shutdown risk';
        health = 15 + _rng.nextInt(10);
      } else if (s.temp >= 72) {
        status = 'warning'; failureMsg = 'Temperature rising — check cooling';
        health = 45 + _rng.nextInt(15);
      } else {
        status = 'normal'; failureMsg = null;
        health = 85 + _rng.nextInt(10);
      }

      final history = List.generate(12, (i) {
        final past = s.temp - (12 - i) * 0.5 + (_rng.nextDouble() - 0.5) * 2;
        return <String, dynamic>{'t': '${(11 - i) * 5}m', 'v': past.toStringAsFixed(1)};
      });

      return Machine(
        id: spec.id, name: spec.name, zone: spec.zone,
        icon: spec.icon, status: status,
        temp:       double.parse(s.temp.toStringAsFixed(1)),
        vibration:  double.parse(s.vibration.toStringAsFixed(2)),
        pressure:   double.parse(s.pressure.toStringAsFixed(2)),
        failureMsg: failureMsg,
        uptime:      '${120 + specs.indexOf(spec) * 20}h',
        lastChecked: 'Just now',
        healthScore: health,
        history:     history,
      );
    }).toList();

    // Always add offline machine
    machines.add(Machine(
      id: 'm6', name: 'Coolant Pump', zone: 'Zone C',
      icon: '🌊', status: 'offline',
      temp: null, vibration: null, pressure: null,
      failureMsg: null, uptime: '0h',
      lastChecked: 'Offline', healthScore: 0, history: [],
    ));

    return machines;
  }

  static double _clamp(double v, double mn, double mx) =>
      v < mn ? mn : v > mx ? mx : v;
}

class _SensorState {
  double temp, vibration, pressure;
  _SensorState({required this.temp, required this.vibration, required this.pressure});
}

class _Spec {
  final String id, name, zone, icon;
  final double baseTemp, baseVib, basePres;
  final int baseHealth;
  const _Spec(this.id, this.name, this.zone, this.icon,
      this.baseTemp, this.baseVib, this.basePres, this.baseHealth);
}
