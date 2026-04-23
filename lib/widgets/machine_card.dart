// lib/widgets/machine_card.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/machine_model.dart';
import '../theme/app_theme.dart';
import '../l10n/app_strings.dart';

class MachineCard extends StatefulWidget {
  final Machine m;
  final AppStrings s;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onReport;
  final VoidCallback onHistory;
  final VoidCallback onEmail;

  const MachineCard({
    super.key,
    required this.m, required this.s, required this.isDark,
    required this.onTap, required this.onReport,
    required this.onHistory, required this.onEmail,
  });

  @override
  State<MachineCard> createState() => _MachineCardState();
}

class _MachineCardState extends State<MachineCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    if (widget.m.status == 'critical') _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(MachineCard old) {
    super.didUpdateWidget(old);
    if (widget.m.status == 'critical') {
      if (!_ctrl.isAnimating) _ctrl.repeat(reverse: true);
    } else {
      _ctrl.stop();
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Color get sColor => AppColors.status(widget.m.status);
  Color get cardBg => widget.isDark ? AppColors.card : AppColors.lightCard;
  Color get txt    => widget.isDark ? AppColors.textPrimary : AppColors.lightText;
  Color get muted  => widget.isDark ? AppColors.textMuted   : AppColors.lightMuted;

  @override
  Widget build(BuildContext context) {
    final m = widget.m;
    final isCrit = m.status == 'critical';

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color:        cardBg,
          borderRadius: BorderRadius.circular(16),
          border:       Border.all(
            color: isCrit ? AppColors.critical : sColor.withOpacity(0.45),
            width: isCrit ? 2 : 1.5,
          ),
          boxShadow: [
            if (isCrit) BoxShadow(
              color:       AppColors.critical.withOpacity(_ctrl.value * 0.4),
              blurRadius:  12 + _ctrl.value * 8,
              spreadRadius: 1,
            ) else BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 6, offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      ),
      child: Material(
        color:        Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap:        widget.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _header(m),
                const SizedBox(height: 10),
                _healthBar(m),
                if (m.failureMsg != null) ...[
                  const SizedBox(height: 8),
                  _failureRow(m),
                ],
                const SizedBox(height: 10),
                _sensorRow(m),
                const SizedBox(height: 8),
                if (m.history.length >= 2) ...[
                  _chart(m),
                  const SizedBox(height: 8),
                ],
                if (m.temp != null) ...[
                  _aiRow(m),
                  const SizedBox(height: 8),
                ],
                _footer(m),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(Machine m) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: sColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(child: Text(m.icon, style: const TextStyle(fontSize: 20))),
      ),
      const SizedBox(width: 10),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(m.name,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: txt),
              overflow: TextOverflow.ellipsis),
          Text(m.zone, style: TextStyle(fontSize: 11, color: muted)),
        ],
      )),
      const SizedBox(width: 8),
      _Pill(label: _statusLabel(m.status), color: sColor),
    ],
  );

  Widget _healthBar(Machine m) {
    final color = AppColors.health(m.healthScore);
    final label = m.healthScore >= 80 ? 'Excellent'
        : m.healthScore >= 50 ? 'Fair'
        : m.healthScore >= 20 ? 'Poor' : 'Critical';
    return Column(children: [
      Row(children: [
        Text(widget.s.healthScore, style: TextStyle(fontSize: 10, color: muted)),
        const Spacer(),
        Text('${m.healthScore}% — $label',
            style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 4),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value:           m.healthScore / 100,
          minHeight:       5,
          backgroundColor: Colors.white12,
          valueColor:      AlwaysStoppedAnimation<Color>(color),
        ),
      ),
    ]);
  }

  Widget _failureRow(Machine m) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color:        sColor.withOpacity(0.08),
      borderRadius: BorderRadius.circular(8),
      border:       Border.all(color: sColor.withOpacity(0.35)),
    ),
    child: Row(children: [
      Icon(Icons.warning_amber_rounded, size: 14, color: sColor),
      const SizedBox(width: 6),
      Expanded(child: Text(m.failureMsg!,
          style: TextStyle(fontSize: 12, color: sColor),
          overflow: TextOverflow.ellipsis)),
    ]),
  );

  Widget _sensorRow(Machine m) => Row(children: [
    _SensorBox(label: widget.s.temp, val: m.temp?.toStringAsFixed(1), unit: '°C', muted: muted, txt: txt),
    const SizedBox(width: 6),
    _SensorBox(label: widget.s.vibration, val: m.vibration?.toStringAsFixed(2), unit: 'mm/s', muted: muted, txt: txt),
    const SizedBox(width: 6),
    _SensorBox(label: widget.s.pressure, val: m.pressure?.toStringAsFixed(1), unit: 'bar', muted: muted, txt: txt),
  ]);

  Widget _chart(Machine m) {
    final vals = m.history.map((h) {
      final v = h['v'];
      if (v is num) return v.toDouble();
      return double.tryParse(v?.toString() ?? '') ?? 0.0;
    }).toList();
    final mn = vals.reduce((a, b) => a < b ? a : b);
    final mx = vals.reduce((a, b) => a > b ? a : b);
    final spots = vals.asMap().entries.map((e) =>
        FlSpot(e.key.toDouble(), mx == mn ? 50 : (e.value - mn) / (mx - mn) * 100)).toList();

    return SizedBox(
      height: 40,
      child: LineChart(LineChartData(
        gridData:      const FlGridData(show: false),
        titlesData:    const FlTitlesData(show: false),
        borderData:    FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData:  [LineChartBarData(
          spots:        spots,
          isCurved:     true,
          color:        sColor,
          barWidth:     1.5,
          dotData:      const FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: sColor.withOpacity(0.08)),
        )],
      )),
    );
  }

  Widget _aiRow(Machine m) {
    final rec = m.aiRecommendation;
    Color c = AppColors.normal;
    if (rec.contains('Shut'))  c = AppColors.critical;
    if (rec.contains('Check')) c = AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color:        widget.isDark ? const Color(0xFF0D1520) : const Color(0xFFF0F6FF),
        borderRadius: BorderRadius.circular(7),
        border:       Border.all(color: widget.isDark ? const Color(0xFF1E2A3A) : AppColors.lightBorder),
      ),
      child: Row(children: [
        const Text('🧠 ', style: TextStyle(fontSize: 12)),
        Expanded(child: Text(rec, style: TextStyle(fontSize: 11, color: c),
            overflow: TextOverflow.ellipsis)),
      ]),
    );
  }

  Widget _footer(Machine m) => Row(children: [
    Icon(Icons.timer_outlined, size: 11, color: muted),
    const SizedBox(width: 3),
    Text(m.uptime, style: TextStyle(fontSize: 10, color: muted)),
    const Spacer(),
    _IconBtn(icon: Icons.history, label: widget.s.history, onTap: widget.onHistory),
    const SizedBox(width: 8),
    _IconBtn(icon: Icons.email_outlined, label: widget.s.emailReport, onTap: widget.onEmail),
    const SizedBox(width: 8),
    _IconBtn(icon: Icons.report_outlined, label: widget.s.reportIssue, onTap: widget.onReport),
  ]);

  String _statusLabel(String s) {
    switch (s) {
      case 'critical': return widget.s.critical;
      case 'warning':  return widget.s.warning;
      case 'normal':   return widget.s.normal;
      default:         return widget.s.offline;
    }
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  const _Pill({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color:        color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
      border:       Border.all(color: color.withOpacity(0.5)),
    ),
    child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
  );
}

class _SensorBox extends StatelessWidget {
  final String label;
  final String? val;
  final String unit;
  final Color muted, txt;
  const _SensorBox({required this.label, required this.val, required this.unit, required this.muted, required this.txt});
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
    decoration: BoxDecoration(
      color: Colors.black.withOpacity(0.1),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), style: TextStyle(fontSize: 9, color: muted, letterSpacing: 0.4)),
      const SizedBox(height: 2),
      RichText(text: TextSpan(children: [
        TextSpan(text: val ?? '—',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: txt)),
        TextSpan(text: ' $unit', style: TextStyle(fontSize: 9, color: muted)),
      ])),
    ]),
  ));
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color:        Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(7),
        border:       Border.all(color: Colors.white12),
      ),
      child: Icon(icon, size: 14, color: AppColors.accent),
    ),
  );
}
