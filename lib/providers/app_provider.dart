// lib/providers/app_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/machine_model.dart';
import '../services/api_service.dart';

class AppProvider extends ChangeNotifier {
  List<Machine>  machines   = [];
  List<AlertLog> logs       = [];
  bool loading    = true;
  bool isOnline   = false;
  bool isDark     = true;
  String lang     = 'en';   // 'en' | 'ta' | 'hi'
  String role     = 'operator';
  String email    = '';
  String zone     = 'all';
  String query    = '';
  DateTime lastUpdated = DateTime.now();
  Timer? _timer;

  AppProvider() {
    _loadPrefs();
    _poll();
  }

  List<Machine> get filtered => machines.where((m) {
    final zOk = zone == 'all' || m.zone == zone;
    final qOk = query.isEmpty || m.name.toLowerCase().contains(query.toLowerCase());
    return zOk && qOk;
  }).toList();

  int get total    => machines.length;
  int get critical => machines.where((m) => m.status == 'critical').length;
  int get warnings => machines.where((m) => m.status == 'warning').length;
  int get healthy  => machines.where((m) => m.status == 'normal').length;

  List<Machine> get criticalList => machines.where((m) => m.status == 'critical').toList();
  List<Machine> get warningList  => machines.where((m) => m.status == 'warning').toList();

  void _poll() {
    fetch();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => fetch());
  }

  Future<void> fetch() async {
    isOnline = false; // fully offline
    try {
      machines    = await ApiService.fetchMachines();
      lastUpdated = DateTime.now();
    } catch (_) {}
    if (loading) {
      loading = false;
      logs = await ApiService.fetchLogs();
    }
    notifyListeners();
  }

  Future<void> refreshLogs() async {
    logs = await ApiService.fetchLogs();
    notifyListeners();
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    isDark = p.getBool('dark')    ?? true;
    lang   = p.getString('lang')  ?? 'en';
    role   = p.getString('role')  ?? 'operator';
    email  = p.getString('email') ?? '';
    notifyListeners();
  }

  void toggleDark() async {
    isDark = !isDark;
    (await SharedPreferences.getInstance()).setBool('dark', isDark);
    notifyListeners();
  }

  // Cycles through: en → ta → hi → en
  void cycleLang() async {
    if (lang == 'en')      lang = 'ta';
    else if (lang == 'ta') lang = 'hi';
    else                   lang = 'en';
    (await SharedPreferences.getInstance()).setString('lang', lang);
    notifyListeners();
  }

  void setRole(String r) async {
    role = r;
    (await SharedPreferences.getInstance()).setString('role', r);
    notifyListeners();
  }

  Future<bool> saveEmail(String v) async {
    final ok = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v);
    if (!ok) return false;
    email = v;
    (await SharedPreferences.getInstance()).setString('email', v);
    notifyListeners();
    return true;
  }

  void setZone(String z) { zone = z; notifyListeners(); }
  void setQuery(String q) { query = q; notifyListeners(); }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }
}
