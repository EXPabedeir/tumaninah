import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/adhkar_screen.dart';
import 'screens/home_screen.dart';
import 'screens/mushaf_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'services/quran_repository.dart';
import 'services/update_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/tuma_logo.dart';
import 'widgets/update_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TumaninahApp());
}

class TumaninahApp extends StatefulWidget {
  const TumaninahApp({super.key});

  @override
  State<TumaninahApp> createState() => _TumaninahAppState();
}

class _TumaninahAppState extends State<TumaninahApp> {
  final AppState _state = AppState();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait([
      _state.init(),
      QuranRepository.instance.load(),
    ]);
    if (mounted) {
      setState(() => _ready = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (_, _) {
        return MaterialApp(
          title: 'طمأنينة — Tuma’ninah',
          debugShowCheckedModeBanner: false,
          theme: TumaTheme.build(Brightness.light),
          darkTheme: TumaTheme.build(Brightness.dark),
          themeMode: _state.themeMode,
          locale: _state.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: !_ready
              ? const _SplashLoadingScreen()
              : (!_state.onboardingDone
                  ? OnboardingScreen(state: _state)
                  : _MainShell(state: _state)),
        );
      },
    );
  }
}

class _SplashLoadingScreen extends StatelessWidget {
  const _SplashLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TumaLogo(size: 96, animate: true),
            const SizedBox(height: 18),
            Text('طمأنينة', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: c.primary)),
            const SizedBox(height: 6),
            Text('جاري تجهيز المصحف والأذكار...', style: TextStyle(fontSize: 13, color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  final AppState state;
  const _MainShell({required this.state});

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _checkForAppUpdateSilently();
  }

  Future<void> _checkForAppUpdateSilently() async {
    await Future.delayed(const Duration(seconds: 2));
    final info = await UpdateService.checkForUpdate();
    if (info != null && mounted) {
      showUpdateAvailableSheet(context, info, isAr: widget.state.isAr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;

    final screens = [
      HomeScreen(
        state: widget.state,
        onOpenMushaf: () => setState(() => _tab = 1),
        onOpenAdhkar: () => setState(() => _tab = 2),
        onOpenSettings: () => setState(() => _tab = 3),
      ),
      MushafScreen(state: widget.state),
      AdhkarScreen(state: widget.state),
      SettingsScreen(state: widget.state),
    ];

    return Scaffold(
      body: IndexedStack(index: _tab, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        backgroundColor: c.surface,
        indicatorColor: c.surfaceEmerald,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: c.primary),
            label: ar ? 'الرئيسية' : 'Home',
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded, color: c.primary),
            label: ar ? 'المصحف' : 'Mushaf',
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded, color: c.primary),
            label: ar ? 'الأذكار' : 'Adhkar',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded, color: c.primary),
            label: ar ? 'الإعدادات' : 'Settings',
          ),
        ],
      ),
    );
  }
}
