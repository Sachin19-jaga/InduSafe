// lib/screens/temperature_graph_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class TemperatureGraphScreen extends StatefulWidget {
  const TemperatureGraphScreen({super.key});
  @override State<TemperatureGraphScreen> createState() => _TempGraphState();
}

class _TempGraphState extends State<TemperatureGraphScreen> {
  final Map<String, List<FlSpot>> _hist = {};
  int _tick = 0;
  String _sel = 'all';
  Timer? _t;

  static const _colors = [
    AppColors.normal, AppColors.warning, AppColors.critical,
    AppColors.accent, Color(0xFFAA44FF), Color(0xFFFF8844),
  ];

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 4), (_) => _update());
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  void _update() {
    final p = context.read<AppProvider>();
    setState(() {
      for (final m in p.machines) {
        if (m.temp == null) continue;
        final s = _hist[m.id] ?? [];
        s.add(FlSpot(_tick.toDouble(), m.temp!));
        if (s.length > 20) s.removeAt(0);
        _hist[m.id] = s;
      }
      _tick++;
    });
  }

  @override
  void dispose() { _t?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final p  = context.watch<AppProvider>();
    final isDark = p.isDark;
    final bg = isDark ? AppColors.bg : AppColors.lightBg;
    final cardBg = isDark ? AppColors.card : AppColors.lightCard;
    final muted = isDark ? AppColors.textMuted : AppColors.lightMuted;
    final hasSensors = p.machines.where((m) => m.temp != null).toList();

    final bars = <LineChartBarData>[];
    for (int i = 0; i < hasSensors.length; i++) {
      final m = hasSensors[i];
      if (_sel != 'all' && m.id != _sel) continue;
      final s = _hist[m.id];
      if (s == null || s.isEmpty) continue;
      bars.add(LineChartBarData(
        spots:        s,
        isCurved:     true,
        color:        _colors[i % _colors.length],
        barWidth:     2,
        dotData:      const FlDotData(show: false),
        belowBarData: BarAreaData(show: true, color: _colors[i % _colors.length].withOpacity(0.08)),
      ));
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.sidebar : AppColors.lightCard,
        title: const Text('🌡 Temperature Graph',
            style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.w700, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.accent, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          // Filter chips
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _Chip(label: 'All', sel: _sel == 'all', color: AppColors.accent,
                    onTap: () => setState(() => _sel = 'all')),
                ...hasSensors.asMap().entries.map((e) =>
                    _Chip(label: e.value.name.split(' ').first,
                        sel: _sel == e.value.id,
                        color: _colors[e.key % _colors.length],
                        onTap: () => setState(() => _sel = e.value.id))),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Chart
          Expanded(child: Container(
            padding: const EdgeInsets.fromLTRB(8, 12, 16, 8),
            decoration: BoxDecoration(
              color:        cardBg,
              borderRadius: BorderRadius.circular(14),
              border:       Border.all(color: isDark ? AppColors.border : AppColors.lightBorder),
            ),
            child: bars.isEmpty
                ? Center(child: Text('Waiting for data...', style: TextStyle(color: muted)))
                : LineChart(LineChartData(
                    minY: 0, maxY: 140,
                    gridData: FlGridData(
                      show: true, drawVerticalLine: false, horizontalInterval: 20,
                      getDrawingHorizontalLine: (_) =>
                          FlLine(color: muted.withOpacity(0.15), strokeWidth: 1),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(sideTitles: SideTitles(
                        showTitles: true, interval: 20, reservedSize: 32,
                        getTitlesWidget: (v, _) => Text('${v.toInt()}°',
                            style: TextStyle(color: muted, fontSize: 10)),
                      )),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData:   FlBorderData(show: false),
                    lineBarsData: bars,
                  )),
          )),
          const SizedBox(height: 10),
          // Legend
          if (_sel == 'all') Wrap(
            spacing: 10, runSpacing: 6,
            children: hasSensors.asMap().entries.map((e) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 10, height: 10, margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(color: _colors[e.key % _colors.length],
                        borderRadius: BorderRadius.circular(3))),
                Text(e.value.name, style: TextStyle(fontSize: 10, color: muted)),
              ],
            )).toList(),
          ),
          const SizedBox(height: 10),
          // Thresholds
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: const [
              _ThreshLabel('< 70°C', 'Normal',   AppColors.normal),
              _ThreshLabel('70–89°C', 'Warning',  AppColors.warning),
              _ThreshLabel('≥ 90°C',  'Critical', AppColors.critical),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label; final bool sel; final Color color; final VoidCallback onTap;
  const _Chip({required this.label, required this.sel, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color:        sel ? color.withOpacity(0.2) : Colors.transparent,
        border:       Border.all(color: sel ? color : Colors.white24),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(
          color: sel ? color : Colors.white54, fontSize: 12,
          fontWeight: sel ? FontWeight.w700 : FontWeight.normal)),
    ),
  );
}

class _ThreshLabel extends StatelessWidget {
  final String range, label; final Color color;
  const _ThreshLabel(this.range, this.label, this.color);
  @override
  Widget build(BuildContext context) => Column(children: [
    Container(width: 28, height: 3, color: color, margin: const EdgeInsets.only(bottom: 4)),
    Text(range, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
    Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
  ]);
}
