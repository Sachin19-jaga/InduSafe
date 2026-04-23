// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'services/voice_service.dart';
import 'theme/app_theme.dart';
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // System UI
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:            Colors.transparent,
    statusBarIconBrightness:   Brightness.light,
    systemNavigationBarColor:  Color(0xFF0B0C18),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Voice init (async, non-blocking)
  VoiceService.init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child:  const InduSafeApp(),
    ),
  );
}

class InduSafeApp extends StatelessWidget {
  const InduSafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    return MaterialApp(
      title:                       'InduSafe HMI',
      debugShowCheckedModeBanner:  false,
      theme:                       AppTheme.light(),
      darkTheme:                   AppTheme.dark(),
      themeMode:                   p.isDark ? ThemeMode.dark : ThemeMode.light,
      home:                        const DashboardScreen(),
    );
  }
}
