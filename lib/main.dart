import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skycast/core/theme/app_theme.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/providers/settings_provider.dart';
import 'package:skycast/features/auth/screens/api/auth_service.dart';
import 'package:skycast/features/auth/screens/login_screen.dart';
import 'package:skycast/features/home/screens/home_screen.dart';
import 'package:skycast/features/onboarding/screens/splash_screen.dart';
import 'package:skycast/data/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        ChangeNotifierProvider<LanguageProvider>(
          create: (_) => LanguageProvider(),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(),
        ),
        ChangeNotifierProvider.value(value: notificationService),
      ],
      child: const SkyCastApp(),
    ),
  );
}

class SkyCastApp extends StatefulWidget {
  const SkyCastApp({super.key});

  @override
  State<SkyCastApp> createState() => _SkyCastAppState();
}

class _SkyCastAppState extends State<SkyCastApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, SettingsProvider>(
      builder: (context, languageProvider, settingsProvider, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'SkyCast',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsProvider.effectiveThemeMode,
          home: const _AppStartGate(),
        );
      },
    );
  }
}

class _AppStartGate extends StatelessWidget {
  const _AppStartGate();

  Future<Map<String, dynamic>> _loadStartState() async {
    final prefs = await SharedPreferences.getInstance();
    final seenOnboarding = prefs.getBool('has_completed_onboarding') ?? false;
    final userId = prefs.getInt('user_id');
    return {
      'seenOnboarding': seenOnboarding,
      'isLoggedIn': userId != null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _loadStartState(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        final data = snapshot.data ?? {};
        final seenOnboarding = data['seenOnboarding'] == true;
        final isLoggedIn = data['isLoggedIn'] == true;

        if (!seenOnboarding) {
          return const SplashScreen();
        }
        return isLoggedIn ? const HomeScreen() : const LoginScreen();
      },
    );
  }
}
