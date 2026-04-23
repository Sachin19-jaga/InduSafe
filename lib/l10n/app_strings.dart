// lib/l10n/app_strings.dart
class AppStrings {
  final String title, subtitle, dashboard, allZones, search;
  final String activeAlerts, noAlerts, temp, vibration, pressure;
  final String uptime, lastChecked, acknowledge, reportIssue, voiceAlert;
  final String totalMachines, critical, warnings, healthy, offline, normal, warning;
  final String healthScore, aiRec, history, alertHistory;
  final String viewReports, emailReport, settings, darkMode, language;
  final String operator_, manager, online, managerInbox, noReports;
  final String sendEmail, emailHint, selectedReport, fullReport, cancel, save;
  final String shutdown, checkCooling, normalOp, reportOk, emailOk;
  final String zoneA, zoneB, zoneC;

  const AppStrings({
    required this.title, required this.subtitle, required this.dashboard,
    required this.allZones, required this.search, required this.activeAlerts,
    required this.noAlerts, required this.temp, required this.vibration,
    required this.pressure, required this.uptime, required this.lastChecked,
    required this.acknowledge, required this.reportIssue, required this.voiceAlert,
    required this.totalMachines, required this.critical, required this.warnings,
    required this.healthy, required this.offline, required this.normal,
    required this.warning, required this.healthScore, required this.aiRec,
    required this.history, required this.alertHistory, required this.viewReports,
    required this.emailReport, required this.settings, required this.darkMode,
    required this.language, required this.operator_, required this.manager,
    required this.online, required this.managerInbox, required this.noReports,
    required this.sendEmail, required this.emailHint, required this.selectedReport,
    required this.fullReport, required this.cancel, required this.save,
    required this.shutdown, required this.checkCooling, required this.normalOp,
    required this.reportOk, required this.emailOk,
    required this.zoneA, required this.zoneB, required this.zoneC,
  });

  // Returns strings for given lang code: 'en', 'ta', 'hi'
  static AppStrings of(String lang) {
    if (lang == 'ta') return tamil;
    if (lang == 'hi') return hindi;
    return english;
  }

  // ── English ──────────────────────────────────────────────────────────────
  static const english = AppStrings(
    title: 'InduSafe HMI', subtitle: 'Machine Failure Detection',
    dashboard: 'Live Dashboard', allZones: 'All Zones',
    search: 'Search machine...', activeAlerts: 'Active Alerts',
    noAlerts: 'All systems normal', temp: 'Temperature',
    vibration: 'Vibration', pressure: 'Pressure',
    uptime: 'Uptime', lastChecked: 'Checked',
    acknowledge: 'Acknowledge', reportIssue: 'Report Issue',
    voiceAlert: 'Voice Alert', totalMachines: 'Total',
    critical: 'Critical', warnings: 'Warnings', healthy: 'Healthy',
    offline: 'Offline', normal: 'Normal', warning: 'Warning',
    healthScore: 'Health', aiRec: 'AI Tip', history: 'History',
    alertHistory: 'Alert History', viewReports: 'View Reports',
    emailReport: 'Email Report', settings: 'Settings',
    darkMode: 'Dark Mode', language: 'தமிழ் / हिंदी',
    operator_: 'Operator', manager: 'Manager', online: 'Online',
    managerInbox: 'Manager Inbox', noReports: 'No reports yet.',
    sendEmail: 'Send Email Alert', emailHint: 'Enter email address',
    selectedReport: 'Send Selected Machine', fullReport: 'Send Full Dashboard',
    cancel: 'Cancel', save: 'Save',
    shutdown: 'Shut down immediately', checkCooling: 'Check cooling system',
    normalOp: 'Normal operation',
    reportOk: '✅ Report stored successfully.',
    emailOk: '✅ Email saved offline.',
    zoneA: 'Zone A', zoneB: 'Zone B', zoneC: 'Zone C',
  );

  // ── Tamil ─────────────────────────────────────────────────────────────────
  static const tamil = AppStrings(
    title: 'InduSafe HMI', subtitle: 'இயந்திர தோல்வி கண்டறிதல்',
    dashboard: 'நேரடி டாஷ்போர்டு', allZones: 'அனைத்து மண்டலங்கள்',
    search: 'இயந்திரம் தேடுங்கள்...', activeAlerts: 'செயலில் எச்சரிக்கைகள்',
    noAlerts: 'அனைத்தும் சாதாரணம்', temp: 'வெப்பநிலை',
    vibration: 'அதிர்வு', pressure: 'அழுத்தம்',
    uptime: 'இயக்க நேரம்', lastChecked: 'சரிபார்த்தது',
    acknowledge: 'ஒப்புக்கொள்', reportIssue: 'சிக்கல் தெரிவிக்கவும்',
    voiceAlert: 'குரல் எச்சரிக்கை', totalMachines: 'மொத்தம்',
    critical: 'அவசரம்', warnings: 'எச்சரிக்கைகள்', healthy: 'நல்ல நிலை',
    offline: 'இணைப்பு இல்லை', normal: 'சாதாரண', warning: 'எச்சரிக்கை',
    healthScore: 'ஆரோக்கியம்', aiRec: 'AI பரிந்துரை', history: 'வரலாறு',
    alertHistory: 'எச்சரிக்கை வரலாறு', viewReports: 'அறிக்கைகள் காண்க',
    emailReport: 'மின்னஞ்சல் அறிக்கை', settings: 'அமைப்புகள்',
    darkMode: 'இரவு பயன்முறை', language: 'English / हिंदी',
    operator_: 'ஆபரேட்டர்', manager: 'மேலாளர்', online: 'இணைந்துள்ளது',
    managerInbox: 'மேலாளர் இன்பாக்ஸ்', noReports: 'இன்னும் அறிக்கைகள் இல்லை.',
    sendEmail: 'மின்னஞ்சல் அனுப்பு', emailHint: 'மின்னஞ்சல் முகவரி',
    selectedReport: 'தேர்ந்த இயந்திரம் அனுப்பு', fullReport: 'முழு அறிக்கை அனுப்பு',
    cancel: 'ரத்து செய்', save: 'சேமி',
    shutdown: 'உடனே நிறுத்தவும்', checkCooling: 'குளிரூட்டல் சரிபார்க்கவும்',
    normalOp: 'சாதாரண செயல்பாடு',
    reportOk: '✅ அறிக்கை சேமிக்கப்பட்டது.',
    emailOk: '✅ மின்னஞ்சல் ஆஃப்லைனில் சேமிக்கப்பட்டது.',
    zoneA: 'மண்டலம் A', zoneB: 'மண்டலம் B', zoneC: 'மண்டலம் C',
  );

  // ── Hindi ─────────────────────────────────────────────────────────────────
  static const hindi = AppStrings(
    title: 'InduSafe HMI', subtitle: 'मशीन विफलता पहचान',
    dashboard: 'लाइव डैशबोर्ड', allZones: 'सभी क्षेत्र',
    search: 'मशीन खोजें...', activeAlerts: 'सक्रिय अलर्ट',
    noAlerts: 'सभी सिस्टम सामान्य', temp: 'तापमान',
    vibration: 'कंपन', pressure: 'दबाव',
    uptime: 'चालू समय', lastChecked: 'जाँचा गया',
    acknowledge: 'स्वीकार करें', reportIssue: 'समस्या रिपोर्ट करें',
    voiceAlert: 'वॉयस अलर्ट', totalMachines: 'कुल',
    critical: 'गंभीर', warnings: 'चेतावनियाँ', healthy: 'स्वस्थ',
    offline: 'ऑफलाइन', normal: 'सामान्य', warning: 'चेतावनी',
    healthScore: 'स्वास्थ्य', aiRec: 'AI सुझाव', history: 'इतिहास',
    alertHistory: 'अलर्ट इतिहास', viewReports: 'रिपोर्ट देखें',
    emailReport: 'ईमेल रिपोर्ट', settings: 'सेटिंग्स',
    darkMode: 'डार्क मोड', language: 'தமிழ் / English',
    operator_: 'ऑपरेटर', manager: 'प्रबंधक', online: 'ऑनलाइन',
    managerInbox: 'प्रबंधक इनबॉक्स', noReports: 'अभी तक कोई रिपोर्ट नहीं।',
    sendEmail: 'ईमेल अलर्ट भेजें', emailHint: 'ईमेल पता दर्ज करें',
    selectedReport: 'चुनी मशीन भेजें', fullReport: 'पूरा डैशबोर्ड भेजें',
    cancel: 'रद्द करें', save: 'सहेजें',
    shutdown: 'तुरंत बंद करें', checkCooling: 'कूलिंग सिस्टम जाँचें',
    normalOp: 'सामान्य संचालन',
    reportOk: '✅ रिपोर्ट सहेजी गई।',
    emailOk: '✅ ईमेल ऑफलाइन सहेजा गया।',
    zoneA: 'क्षेत्र A', zoneB: 'क्षेत्र B', zoneC: 'क्षेत्र C',
  );
}
