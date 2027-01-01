import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/adhkar_screen.dart';
import 'screens/home_screen.dart';
import 'screens/mushaf_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'services/mutashabihat_service.dart';
import 'services/quran_repository.dart';
import 'services/update_service.dart';
import 'services/widget_sync_service.dart';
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
    // Pre-warm Mutashabihat index once after load so first Mushaf page swipe is 0ms instant!
    Future.microtask(() => MutashabihatService.instance.ensureBuilt());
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

class _MainShellState extends State<_MainShell> with WidgetsBindingObserver {
  int _tab = 0;
  bool _sideNavOpen = false;
  Timer? _periodicUpdateTimer;
  String? _promptedVersion;
  final ValueNotifier<String?> _adhkarCategoryNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<int> _openBookmarksTrigger = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetSyncService.setOnOpenTabHandler((tab) {
      if (mounted && tab >= 0 && tab <= 3) {
        setState(() => _tab = tab);
      }
    });
    _syncFromNativeWidgets();
    _checkAndSilentDownloadUpdate(force: true);
    _periodicUpdateTimer = Timer.periodic(
      const Duration(hours: 4),
      (_) => _checkAndSilentDownloadUpdate(force: false),
    );
  }

  @override
  void dispose() {
    _periodicUpdateTimer?.cancel();
    _adhkarCategoryNotifier.dispose();
    _openBookmarksTrigger.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncFromNativeWidgets();
      _checkAndSilentDownloadUpdate(force: false);
    }
  }

  Future<void> _syncFromNativeWidgets() async {
    final tab = await WidgetSyncService.consumePendingTab();
    if (tab != null && mounted && tab >= 0 && tab <= 3) {
      setState(() => _tab = tab);
    }
    final delta = await WidgetSyncService.consumeWidgetTasbihDelta();
    if (delta > 0 && mounted) {
      widget.state.recordWidgetTasbihDelta(delta);
    }
  }

  /// Checks GitHub Releases periodically, silently downloads the APK in the background,
  /// and presents a 1-tap instant install sheet only once the APK is fully ready!
  Future<void> _checkAndSilentDownloadUpdate({required bool force}) async {
    if (!UpdateService.isSupportedPlatform) return;
    if (force) {
      await Future.delayed(const Duration(seconds: 2));
    } else {
      final due = await UpdateService.shouldRunPeriodicCheck();
      if (!due) return;
    }

    final info = await UpdateService.checkForUpdate();
    if (info == null || !mounted) return;
    if (_promptedVersion == info.latestVersion) return;

    // Silently pre-download APK in the background while the user reads!
    final apkPath = await UpdateService.downloadSilentlyToCache(info);
    if (!mounted) return;
    _promptedVersion = info.latestVersion;
    showUpdateAvailableSheet(
      context,
      info,
      isAr: widget.state.isAr,
      preDownloadedApkPath: apkPath,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;

    final screens = [
      HomeScreen(
        state: widget.state,
        onOpenMushaf: () => setState(() => _tab = 1),
        onOpenAdhkar: () => setState(() => _tab = 2),
        onOpenAdhkarCategory: (catId) {
          _adhkarCategoryNotifier.value = null;
          _adhkarCategoryNotifier.value = catId;
          setState(() => _tab = 2);
        },
        onOpenBookmarks: () {
          setState(() => _tab = 1);
          _openBookmarksTrigger.value++;
        },
        onOpenSettings: () => setState(() => _tab = 3),
      ),
      MushafScreen(state: widget.state, openBookmarksTrigger: _openBookmarksTrigger),
      AdhkarScreen(state: widget.state, categoryNotifier: _adhkarCategoryNotifier),
      SettingsScreen(state: widget.state),
    ];

    final navItems = [
      (icon: Icons.home_outlined, active: Icons.home_rounded, label: ar ? 'الرئيسية' : 'Home'),
      (icon: Icons.menu_book_outlined, active: Icons.menu_book_rounded, label: ar ? 'المصحف' : 'Mushaf'),
      (icon: Icons.auto_awesome_outlined, active: Icons.auto_awesome_rounded, label: ar ? 'الأذكار' : 'Adhkar'),
      (icon: Icons.settings_outlined, active: Icons.settings_rounded, label: ar ? 'الإعدادات' : 'Settings'),
    ];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(index: _tab, children: screens),
          ),

          // Landscape Mode: Collapsible Floating Liquid Glass Side Navigation (closed by default for maximum reading area!)
          if (isLandscape) ...[
            if (_sideNavOpen)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => _sideNavOpen = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    color: Colors.black.withValues(alpha: 0.22),
                  ),
                ),
              ),

            // Subtle Edge Handle when collapsed
            AnimatedPositionedDirectional(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              start: _sideNavOpen ? -56 : 0,
              top: 0,
              bottom: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () => setState(() => _sideNavOpen = true),
                  child: ClipRRect(
                    borderRadius: const BorderRadiusDirectional.only(
                      topEnd: Radius.circular(18),
                      bottomEnd: Radius.circular(18),
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        width: 32,
                        height: 68,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.surface.withValues(alpha: 0.72),
                          borderRadius: const BorderRadiusDirectional.only(
                            topEnd: Radius.circular(18),
                            bottomEnd: Radius.circular(18),
                          ),
                          border: Border.all(color: c.accentGold.withValues(alpha: 0.4), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          ar ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                          color: c.primary,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Expanded Floating Liquid Glass Side Rail
            AnimatedPositionedDirectional(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              start: _sideNavOpen ? 12 : -116,
              top: 12,
              bottom: 12,
              child: SafeArea(
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        width: 84,
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                        decoration: BoxDecoration(
                          color: c.surface.withValues(alpha: 0.86),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: c.accentGold.withValues(alpha: 0.35), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (int i = 0; i < navItems.length; i++) ...[
                                InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () => setState(() {
                                    _tab = i;
                                    _sideNavOpen = false;
                                  }),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                    decoration: BoxDecoration(
                                      color: _tab == i ? c.surfaceEmerald : Colors.transparent,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _tab == i ? navItems[i].active : navItems[i].icon,
                                          size: 22,
                                          color: _tab == i ? c.primary : c.textSecondary,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          navItems[i].label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: _tab == i ? FontWeight.bold : FontWeight.w500,
                                            color: _tab == i ? c.primary : c.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (i < navItems.length - 1) const SizedBox(height: 4),
                              ],
                              const SizedBox(height: 6),
                              InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: () => setState(() => _sideNavOpen = false),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: c.surfaceSubtle.withValues(alpha: 0.7),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    ar ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                                    size: 18,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: isLandscape
          ? null
          : Container(
              color: c.surface,
              child: SafeArea(
                top: false,
                child: NavigationBar(
                  selectedIndex: _tab,
                  backgroundColor: c.surface,
                  indicatorColor: c.surfaceEmerald,
                  onDestinationSelected: (i) => setState(() => _tab = i),
                  destinations: navItems
                      .map((n) => NavigationDestination(
                            icon: Icon(n.icon),
                            selectedIcon: Icon(n.active, color: c.primary),
                            label: n.label,
                          ))
                      .toList(),
                ),
              ),
            ),
    );
  }
}
