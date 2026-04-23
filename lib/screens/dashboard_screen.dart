// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/machine_model.dart';
import '../theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../services/api_service.dart';
import '../services/voice_service.dart';
import '../widgets/machine_card.dart';
import 'temperature_graph_screen.dart';
import 'alert_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override State<DashboardScreen> createState() => _DashboardState();
}

class _DashboardState extends State<DashboardScreen> {
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  // ── Snackbar toast ──
  void _toast(String msg, {bool err = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:         Text(msg, style: const TextStyle(fontSize: 13)),
      backgroundColor: err ? AppColors.critical : const Color(0xFF1A3A2A),
      behavior:        SnackBarBehavior.floating,
      margin:          const EdgeInsets.all(14),
      shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration:        const Duration(seconds: 3),
    ));
  }

  // ── Voice alert ──
  void _voice(AppProvider p) {
    final c = p.criticalList;
    final w = p.warningList;
    final issues = <String, String?>{
      for (final m in [...c, ...w]) m.name: m.failureMsg,
    };
    VoiceService.speak(
      criticals: c.map((m) => m.name).toList(),
      warnings:  w.map((m) => m.name).toList(),
      issues:    issues,
      lang:      p.lang,
    );
  }

  // ── Report issue ──
  Future<void> _report(Machine m, AppStrings s) async {
    final ok = await ApiService.reportIssue(m);
    _toast(ok ? s.reportOk : '⚠ Saved locally. Will sync when online.');
    context.read<AppProvider>().refreshLogs();
  }

  // ── Email modal ──
  void _emailModal(AppProvider p, AppStrings s, {Machine? machine}) {
    final ctrl   = TextEditingController(text: p.email);
    final isDark = p.isDark;

    showModalBottomSheet(
      context:             context,
      isScrollControlled:  true,
      backgroundColor:     Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color:        isDark ? AppColors.card : AppColors.lightCard,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20, right: 20, top: 6,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Handle bar
          Container(
            width: 36, height: 4, margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.border, borderRadius: BorderRadius.circular(2)),
          ),
          Text('📧 ${s.sendEmail}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.blue)),
          if (machine != null) ...[
            const SizedBox(height: 4),
            Text('${machine.icon} ${machine.name}',
                style: TextStyle(fontSize: 13,
                    color: isDark ? AppColors.textMuted : AppColors.lightMuted)),
          ],
          const SizedBox(height: 14),
          TextField(
            controller:  ctrl,
            keyboardType: TextInputType.emailAddress,
            autofocus:   false,
            style:       TextStyle(
                color: isDark ? AppColors.textPrimary : AppColors.lightText, fontSize: 14),
            decoration:  InputDecoration(
              hintText:     s.emailHint,
              prefixIcon:   const Icon(Icons.email_outlined, color: AppColors.accent, size: 18),
            ),
          ),
          const SizedBox(height: 12),
          if (machine != null) _SheetBtn(
            icon: Icons.notifications_active,
            label: s.selectedReport,
            color: AppColors.accent,
            onTap: () async {
              Navigator.pop(context);
              final r = await ApiService.sendEmail(
                  email: ctrl.text.trim(), machines: [machine], type: 'selected');
              _toast(r['success'] == true ? s.emailOk : '⚠ ${r['message']}',
                  err: r['success'] != true);
            },
          ),
          const SizedBox(height: 8),
          _SheetBtn(
            icon:  Icons.dashboard_outlined,
            label: s.fullReport,
            color: const Color(0xFF2A4A80),
            onTap: () async {
              Navigator.pop(context);
              final r = await ApiService.sendEmail(
                  email: ctrl.text.trim(), machines: p.machines, type: 'full');
              _toast(r['success'] == true ? s.emailOk : '⚠ ${r['message']}',
                  err: r['success'] != true);
            },
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel,
                style: TextStyle(color: isDark ? AppColors.textMuted : AppColors.lightMuted)),
          ),
        ]),
      ),
    );
  }

  // ── Settings modal ──
  void _settingsModal(AppProvider p, AppStrings s) {
    final ctrl   = TextEditingController(text: p.email);
    final isDark = p.isDark;

    showModalBottomSheet(
      context:             context,
      isScrollControlled:  true,
      backgroundColor:     Colors.transparent,
      builder: (_) => StatefulBuilder(builder: (ctx, setSt) {
        return Container(
          decoration: BoxDecoration(
            color:        isDark ? AppColors.card : AppColors.lightCard,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20, right: 20, top: 6,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 36, height: 4, margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                  color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            Text('⚙️ ${s.settings}',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.blue)),
            const SizedBox(height: 16),
            // Dark mode
            _SettingRow(
              label: s.darkMode,
              trailing: Switch(
                value: p.isDark, activeColor: AppColors.accent,
                onChanged: (_) { p.toggleDark(); Navigator.pop(ctx); },
              ),
              isDark: isDark,
            ),
            const SizedBox(height: 8),
            // Language
            _SettingRow(
              label: '🌐 Language',
              trailing: TextButton(
                onPressed: () { p.cycleLang(); Navigator.pop(ctx); },
                child: Text(s.language,
                    style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
              ),
              isDark: isDark,
            ),
            const SizedBox(height: 8),
            // Role
            _SettingRow(
              label: '👤 Role',
              trailing: DropdownButton<String>(
                value:         p.role,
                dropdownColor: isDark ? AppColors.card : AppColors.lightCard,
                underline:     const SizedBox(),
                items: ['operator', 'manager'].map((r) => DropdownMenuItem(
                  value: r,
                  child: Text(r == 'operator' ? '👷 ${s.operator_}' : '📊 ${s.manager}',
                      style: const TextStyle(color: AppColors.accent, fontSize: 13)),
                )).toList(),
                onChanged: (r) { if (r != null) { p.setRole(r); Navigator.pop(ctx); } },
              ),
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            // Email
            TextField(
              controller:  ctrl,
              keyboardType: TextInputType.emailAddress,
              autofocus:   false,
              style:       TextStyle(
                  color: isDark ? AppColors.textPrimary : AppColors.lightText, fontSize: 13),
              decoration:  InputDecoration(
                labelText:  '📧 Alert Email',
                labelStyle: const TextStyle(color: AppColors.accent, fontSize: 13),
                prefixIcon: const Icon(Icons.email_outlined, color: AppColors.accent, size: 18),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  padding:         const EdgeInsets.symmetric(vertical: 13),
                  shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final ok = await p.saveEmail(ctrl.text.trim());
                  Navigator.pop(ctx);
                  _toast(ok ? '✅ Email saved.' : '❌ Invalid email format.', err: !ok);
                },
                child: Text(s.save,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        );
      }),
    );
  }

  // ── Machine detail ──
  void _detail(Machine m, AppProvider p, AppStrings s) {
    final isDark = p.isDark;
    final sc     = AppColors.status(m.status);

    showModalBottomSheet(
      context:             context,
      isScrollControlled:  true,
      backgroundColor:     Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize:     0.92,
        minChildSize:     0.4,
        expand:           false,
        builder: (_, ctrl) => Container(
          decoration: BoxDecoration(
            color:        isDark ? AppColors.card : AppColors.lightCard,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: ctrl,
            padding:     const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(
                width: 36, height: 4, margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                    color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              )),
              Row(children: [
                Text('${m.icon} ', style: const TextStyle(fontSize: 24)),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.name, style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700, color: sc)),
                  Text(m.zone, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: sc.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                  child: Text(m.status.toUpperCase(),
                      style: TextStyle(color: sc, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ]),
              if (m.failureMsg != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: sc.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: sc.withOpacity(0.35)),
                  ),
                  child: Row(children: [
                    Icon(Icons.warning_amber_rounded, color: sc, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(m.failureMsg!,
                        style: TextStyle(color: sc, fontSize: 13))),
                  ]),
                ),
              ],
              const SizedBox(height: 16),
              Row(children: [
                _DStatBox(label: 'Temp',      val: '${m.temp?.toStringAsFixed(1) ?? "—"}°C',    color: sc),
                const SizedBox(width: 8),
                _DStatBox(label: 'Vibration', val: '${m.vibration?.toStringAsFixed(2) ?? "—"} mm/s', color: sc),
                const SizedBox(width: 8),
                _DStatBox(label: 'Pressure',  val: '${m.pressure?.toStringAsFixed(1) ?? "—"} bar',   color: sc),
              ]),
              const SizedBox(height: 12),
              Text('⏱ Uptime: ${m.uptime}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: sc,
                    side:            BorderSide(color: sc),
                    padding:         const EdgeInsets.symmetric(vertical: 12),
                    shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon:  const Icon(Icons.report_outlined, size: 16),
                  label: Text(s.reportIssue, style: const TextStyle(fontSize: 13)),
                  onPressed: () { Navigator.pop(context); _report(m, s); },
                )),
                const SizedBox(width: 10),
                Expanded(child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side:            const BorderSide(color: AppColors.accent),
                    padding:         const EdgeInsets.symmetric(vertical: 12),
                    shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon:  const Icon(Icons.email_outlined, size: 16),
                  label: Text(s.sendEmail, style: const TextStyle(fontSize: 13)),
                  onPressed: () { Navigator.pop(context); _emailModal(p, s, machine: m); },
                )),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p      = context.watch<AppProvider>();
    final s      = AppStrings.of(p.lang);
    final isDark = p.isDark;
    final bg     = isDark ? AppColors.bg      : AppColors.lightBg;
    final cardBg = isDark ? AppColors.card    : AppColors.lightCard;
    final txt    = isDark ? AppColors.textPrimary : AppColors.lightText;
    final muted  = isDark ? AppColors.textMuted   : AppColors.lightMuted;
    final border = isDark ? AppColors.border  : AppColors.lightBorder;
    final zones  = ['all', 'Zone A', 'Zone B', 'Zone C'];

    return GestureDetector(
      // ── Tap anywhere to unfocus search ──
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: bg,

        // ── AppBar ──
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.sidebar : AppColors.lightCard,
          elevation:       0,
          titleSpacing:    12,
          title: Row(children: [
            // Logo
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color:        AppColors.critical.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('🏭', style: TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 10),
            // Title + subtitle
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize:       MainAxisSize.min,
              children: [
                Text(s.title,
                    style: const TextStyle(color: AppColors.blue, fontSize: 15,
                        fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis),
                Text(s.subtitle,
                    style: TextStyle(color: muted, fontSize: 10),
                    overflow: TextOverflow.ellipsis),
              ],
            )),
            // Online indicator
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 7, height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.isOnline ? AppColors.normal : AppColors.critical,
                  boxShadow: [BoxShadow(
                    color: (p.isOnline ? AppColors.normal : AppColors.critical).withOpacity(0.5),
                    blurRadius: 5,
                  )],
                ),
              ),
              const SizedBox(width: 4),
              Text(p.isOnline ? s.online : 'Offline',
                  style: TextStyle(fontSize: 10,
                      color: p.isOnline ? AppColors.normal : AppColors.critical)),
            ]),
          ]),
          actions: [
            IconButton(
              icon: const Icon(Icons.show_chart, color: AppColors.accent, size: 20),
              tooltip:   'Temp Graph',
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const TemperatureGraphScreen())),
            ),
            IconButton(
              icon: const Icon(Icons.history, color: AppColors.accent, size: 20),
              tooltip:   'Alert History',
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AlertHistoryScreen())),
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: AppColors.accent, size: 20),
              tooltip:   'Settings',
              onPressed: () => _settingsModal(p, s),
            ),
          ],
        ),

        body: p.loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : RefreshIndicator(
                color:     AppColors.accent,
                onRefresh: p.fetch,
                child: CustomScrollView(
                  // ── Dismiss keyboard on scroll ──
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [

                    // ── Stats row ──
                    SliverToBoxAdapter(child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      child: Row(children: [
                        _StatCard(val: p.total,    label: s.totalMachines, color: AppColors.blue),
                        _StatCard(val: p.critical, label: s.critical,      color: AppColors.critical),
                        _StatCard(val: p.warnings, label: s.warnings,      color: AppColors.warning),
                        _StatCard(val: p.healthy,  label: s.healthy,       color: AppColors.normal),
                      ]),
                    )),

                    // ── Role + Voice row ──
                    SliverToBoxAdapter(child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: Row(children: [
                        _RoleBtn(
                          label:  '👷 ${s.operator_}',
                          active: p.role == 'operator',
                          onTap:  () => p.setRole('operator'),
                        ),
                        const SizedBox(width: 6),
                        _RoleBtn(
                          label:  '📊 ${s.manager}',
                          active: p.role == 'manager',
                          onTap:  () => p.setRole('manager'),
                        ),
                        const Spacer(),
                        // Voice button
                        GestureDetector(
                          onTap: () => _voice(p),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color:        const Color(0xFF1E2240),
                              borderRadius: BorderRadius.circular(20),
                              border:       Border.all(color: AppColors.accent.withOpacity(0.4)),
                            ),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.mic, color: AppColors.blue, size: 14),
                              const SizedBox(width: 5),
                              Text(s.voiceAlert,
                                  style: const TextStyle(color: AppColors.blue, fontSize: 11)),
                            ]),
                          ),
                        ),
                      ]),
                    )),

                    // ── Search bar ──
                    SliverToBoxAdapter(child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: TextField(
                        controller:  _searchCtrl,
                        focusNode:   _searchFocus,
                        autofocus:   false,  // ← fixes "always focused" bug
                        style:       TextStyle(color: txt, fontSize: 13),
                        onChanged:   p.setQuery,
                        decoration:  InputDecoration(
                          hintText:    s.search,
                          prefixIcon:  const Icon(Icons.search, color: AppColors.textMuted, size: 18),
                          suffixIcon:  _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 16, color: AppColors.textMuted),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    p.setQuery('');
                                    _searchFocus.unfocus();
                                  })
                              : null,
                        ),
                        onTapOutside: (_) => _searchFocus.unfocus(),
                      ),
                    )),

                    // ── Zone filter chips ──
                    SliverToBoxAdapter(child: SizedBox(
                      height: 44,
                      child: ListView(
                        padding:         const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        scrollDirection: Axis.horizontal,
                        children: zones.map((z) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: GestureDetector(
                            onTap: () => p.setZone(z),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color:        p.zone == z
                                    ? AppColors.accent.withOpacity(0.2) : Colors.transparent,
                                border:       Border.all(
                                  color: p.zone == z ? AppColors.accent : border),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(z == 'all' ? s.allZones : z,
                                  style: TextStyle(
                                    fontSize:   12,
                                    color:      p.zone == z ? AppColors.accent : muted,
                                    fontWeight: p.zone == z ? FontWeight.w700 : FontWeight.normal,
                                  )),
                            ),
                          ),
                        )).toList(),
                      ),
                    )),

                    // ── Manager inbox ──
                    if (p.role == 'manager')
                      SliverToBoxAdapter(child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        child: Container(
                          padding:    const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:        cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border:       Border.all(color: border),
                          ),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('📥 ${s.managerInbox}',
                                style: const TextStyle(fontSize: 13,
                                    fontWeight: FontWeight.w700, color: AppColors.blue)),
                            const SizedBox(height: 8),
                            if (p.logs.isEmpty)
                              Text(s.noReports, style: TextStyle(color: muted, fontSize: 12))
                            else ...p.logs.reversed.take(5).map((log) => Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: Row(children: [
                                Container(width: 3, height: 34,
                                    color: AppColors.status(log.status),
                                    margin: const EdgeInsets.only(right: 10)),
                                Expanded(child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(log.machineName, style: TextStyle(
                                          fontSize: 12, fontWeight: FontWeight.w600, color: txt),
                                          overflow: TextOverflow.ellipsis),
                                      Text('${log.action} — ${log.status}',
                                          style: TextStyle(fontSize: 11, color: muted)),
                                    ])),
                                Text(
                                  '${log.timestamp.hour.toString().padLeft(2,'0')}:${log.timestamp.minute.toString().padLeft(2,'0')}',
                                  style: TextStyle(fontSize: 10, color: muted)),
                              ]),
                            )),
                          ]),
                        ),
                      )),

                    // ── Machine list ──
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 80),
                      sliver: p.filtered.isEmpty
                          ? const SliverToBoxAdapter(child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40),
                                child:   Text('No machines found',
                                    style: TextStyle(color: AppColors.textMuted)),
                              ),
                            ))
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (_, i) {
                                  final m = p.filtered[i];
                                  return MachineCard(
                                    m:         m,
                                    s:         s,
                                    isDark:    isDark,
                                    onTap:     () => _detail(m, p, s),
                                    onReport:  () => _report(m, s),
                                    onHistory: () => Navigator.push(context,
                                        MaterialPageRoute(builder: (_) => const AlertHistoryScreen())),
                                    onEmail:   () => _emailModal(p, s, machine: m),
                                  );
                                },
                                childCount: p.filtered.length,
                              ),
                            ),
                    ),
                  ],
                ),
              ),

        // ── FAB (email dashboard) ──
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          elevation:       4,
          onPressed:       () => _emailModal(p, s),
          icon:            const Icon(Icons.email, size: 18),
          label:           Text(s.emailReport,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}

// ── Stat card ──
class _StatCard extends StatelessWidget {
  final int val; final String label; final Color color;
  const _StatCard({required this.val, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    margin: const EdgeInsets.only(right: 6),
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color:        AppColors.card,
      borderRadius: BorderRadius.circular(12),
      border:       Border.all(color: color.withOpacity(0.4)),
    ),
    child: Column(children: [
      Text('$val', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
          overflow: TextOverflow.ellipsis),
    ]),
  ));
}

// ── Role button ──
class _RoleBtn extends StatelessWidget {
  final String label; final bool active; final VoidCallback onTap;
  const _RoleBtn({required this.label, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color:        active ? AppColors.accent.withOpacity(0.15) : Colors.transparent,
        border:       Border.all(color: active ? AppColors.accent : AppColors.border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(label, style: TextStyle(
          fontSize: 12,
          color:      active ? AppColors.accent : AppColors.textMuted,
          fontWeight: active ? FontWeight.w700  : FontWeight.normal)),
    ),
  );
}

// ── Detail stat box ──
class _DStatBox extends StatelessWidget {
  final String label, val; final Color color;
  const _DStatBox({required this.label, required this.val, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color:        AppColors.bg,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
      const SizedBox(height: 3),
      Text(val, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
          overflow: TextOverflow.ellipsis),
    ]),
  ));
}

// ── Sheet button ──
class _SheetBtn extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _SheetBtn({required this.icon, required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.blue,
        side:            BorderSide(color: color.withOpacity(0.6)),
        padding:         const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        alignment:       Alignment.centerLeft,
        shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: color.withOpacity(0.08),
      ),
      icon:      Icon(icon, size: 16, color: AppColors.blue),
      label:     Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      onPressed: onTap,
    ),
  );
}

// ── Settings row ──
class _SettingRow extends StatelessWidget {
  final String label; final Widget trailing; final bool isDark;
  const _SettingRow({required this.label, required this.trailing, required this.isDark});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color:        isDark ? AppColors.bg : AppColors.lightBg,
      borderRadius: BorderRadius.circular(10),
      border:       Border.all(color: isDark ? AppColors.border : AppColors.lightBorder),
    ),
    child: Row(children: [
      Expanded(child: Text(label, style: TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600,
          color: isDark ? AppColors.textPrimary : AppColors.lightText))),
      trailing,
    ]),
  );
}
