// lib/screens/alert_history_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/machine_model.dart';
import '../theme/app_theme.dart';
import '../l10n/app_strings.dart';

class AlertHistoryScreen extends StatefulWidget {
  const AlertHistoryScreen({super.key});
  @override State<AlertHistoryScreen> createState() => _AlertHistoryState();
}

class _AlertHistoryState extends State<AlertHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<AppProvider>().refreshLogs());
  }

  @override
  Widget build(BuildContext context) {
    final p      = context.watch<AppProvider>();
    final s      = AppStrings.of(p.lang);
    final isDark = p.isDark;
    final bg     = isDark ? AppColors.bg   : AppColors.lightBg;
    final card   = isDark ? AppColors.card : AppColors.lightCard;
    final text   = isDark ? AppColors.textPrimary : AppColors.lightText;
    final muted  = isDark ? AppColors.textMuted   : AppColors.lightMuted;
    final logs   = p.logs.take(20).toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.sidebar : AppColors.lightCard,
        title: Text('🔔 ${s.alertHistory}',
            style: const TextStyle(
                color: AppColors.blue, fontWeight: FontWeight.w700, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.accent, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [IconButton(
          icon: const Icon(Icons.refresh, color: AppColors.accent),
          onPressed: p.refreshLogs,
        )],
      ),
      body: logs.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.notifications_none_outlined,
                  size: 56, color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text(s.noReports, style: TextStyle(color: muted)),
            ]))
          : ListView.separated(
              padding:     const EdgeInsets.all(14),
              itemCount:   logs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _LogTile(
                  log: logs[i], isDark: isDark,
                  card: card, text: text, muted: muted),
            ),
    );
  }
}

class _LogTile extends StatelessWidget {
  final AlertLog log;
  final bool isDark;
  final Color card, text, muted;
  const _LogTile({required this.log, required this.isDark,
      required this.card, required this.text, required this.muted});

  @override
  Widget build(BuildContext context) {
    final sc = AppColors.status(log.status);
    final ts = log.timestamp;
    final timeStr =
        '${ts.day.toString().padLeft(2, '0')}/'
        '${ts.month.toString().padLeft(2, '0')}  '
        '${ts.hour.toString().padLeft(2, '0')}:'
        '${ts.minute.toString().padLeft(2, '0')}';

    return Container(
      decoration: BoxDecoration(
        color:        card,
        borderRadius: BorderRadius.circular(12),
        border:       Border(left: BorderSide(color: sc, width: 3)),
        boxShadow:    [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(log.machineName,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: text),
                overflow: TextOverflow.ellipsis)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: sc.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(log.status,
                  style: TextStyle(
                      color: sc, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.label_outline, size: 13, color: AppColors.accent),
            const SizedBox(width: 4),
            Text(log.action,
                style: const TextStyle(fontSize: 12, color: AppColors.accent)),
          ]),
          const SizedBox(height: 6),
          Text(timeStr, style: TextStyle(fontSize: 10, color: muted)),
        ]),
      ),
    );
  }
}
