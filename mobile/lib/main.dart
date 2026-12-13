// lib/main.dart
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'utils/luvia_icons.dart';
import 'screens/home_screen.dart';
import 'screens/wardrobe_screen.dart';
import 'screens/outfits_screen.dart';
import 'screens/profile_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/studio_screen.dart';
import 'widgets/common.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const LuviaApp());
}

class LuviaApp extends StatefulWidget {
  const LuviaApp({super.key});

  // Her yerden dil değiştirmek için
  static void setLocale(BuildContext context, Locale locale) {
    context.findAncestorStateOfType<_LuviaAppState>()?.changeLanguage(locale);
  }

  static ThemeMode themeModeOf(BuildContext context) =>
      context.findAncestorStateOfType<_LuviaAppState>()?._themeMode ??
      ThemeMode.system;

  static void setThemeMode(BuildContext context, ThemeMode mode) {
    context.findAncestorStateOfType<_LuviaAppState>()?.changeTheme(mode);
  }

  @override
  State<LuviaApp> createState() => _LuviaAppState();
}

class _LuviaAppState extends State<LuviaApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale; // null = cihaz dili (otomatik)

  // build içinde kurulursa dil değişince bütün ekranlar sıfırlanır
  final _authState = FirebaseAuth.instance.authStateChanges();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final code = prefs.getString('app_locale');
    setState(() {
      if (code != null) _locale = Locale(code);
      _themeMode =
          ThemeMode.values.asNameMap()[prefs.getString('app_theme')] ??
          ThemeMode.system;
    });
  }

  Future<void> changeTheme(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme', mode.name);
  }

  Future<void> changeLanguage(Locale locale) async {
    setState(() => _locale = locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_locale', locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _locale, // ← dinamik dil (null=cihaz dili)
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('tr'), Locale('en')],
      title: 'Luvia',
      debugShowCheckedModeBanner: false,
      theme: LuviaTheme.light,
      darkTheme: LuviaTheme.dark,
      themeMode: _themeMode,
      scrollBehavior: const _DragScrollBehavior(),
      // Tarayıcı ve tablette telefon genişliğinde, ortada dur
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        // Durum çubuğundaki saat ve ikonlar temaya göre okunur kalsın
        value: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: ColoredBox(
          color: context.lv.backdrop,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: child,
            ),
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: _authState,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // Kullanıcı yoksa (ilk açılış) → arka planda anonim giriş yap
          if (!snapshot.hasData) {
            FirebaseAuth.instance.signInAnonymously();
            // Anonim giriş tamamlanana kadar kısa bir yükleme göster
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // Kullanıcı var (anonim veya gerçek) → direkt içeri
          // Hesap değişince ekranlar eski kullanıcının verisiyle kalmasın
          return MainShell(key: ValueKey(snapshot.data!.uid));
        },
      ),
    );
  }
}

/// Tarayıcıda listeler ve çarklar fareyle de sürüklenebilsin.
class _DragScrollBehavior extends MaterialScrollBehavior {
  const _DragScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _home = 0;
  static const _wardrobe = 1;
  static const _outfits = 2;
  static const _studio = 3;
  static const _profile = 4;

  int _index = _home;
  int _emptyWarnCount = 0; // gardırop boşken oturumda en fazla 2 kez uyar
  bool _wardrobeEmpty = false; // yüklenene kadar uyarma

  final _homeKey = GlobalKey<HomeScreenState>();
  final _wardrobeKey = GlobalKey<WardrobeScreenState>();
  final _studioKey = GlobalKey<StudioScreenState>();
  final _profileKey = GlobalKey<ProfileScreenState>();

  late final List<Widget> _screens = [
    HomeScreen(
      key: _homeKey,
      onOpenWardrobe: () => _onTabChanged(_wardrobe),
      onAddItem: () {
        setState(() => _index = _wardrobe);
        _wardrobeKey.currentState?.showAddSheet();
      },
    ),
    WardrobeScreen(
      key: _wardrobeKey,
      onLoaded: (items) => _wardrobeEmpty = items.isEmpty,
    ),
    const OutfitsScreen(),
    StudioScreen(
      key: _studioKey,
      onOpenWardrobe: () => _onTabChanged(_wardrobe),
    ),
    ProfileScreen(key: _profileKey),
  ];

  void _onTabChanged(int i) {
    // Diğer sekmeler boş durumu zaten kendi içinde anlatıyor
    if (_wardrobeEmpty && i == _outfits && _emptyWarnCount < 2) {
      _emptyWarnCount++;
      showMessage(context, AppLocalizations.of(context)!.addClothesFirst);
    }

    setState(() => _index = i);
    switch (i) {
      case _home:
        _homeKey.currentState?.refresh();
      case _wardrobe:
        _wardrobeKey.currentState?.checkCameraTutorial();
      case _studio:
        _studioKey.currentState?.refresh();
      case _profile:
        _profileKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.lv.line)),
        ),
        // Beş sekme dar ekranda sığsın diye etiketler sınırlı büyür
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _onTabChanged,
            destinations: [
              NavigationDestination(
                icon: const Icon(LuviaIcons.home),
                selectedIcon: const Icon(LuviaIcons.homeFill),
                label: t.navHome,
              ),
              NavigationDestination(
                icon: const Icon(LuviaIcons.hanger),
                selectedIcon: const Icon(LuviaIcons.hangerFill),
                label: t.navWardrobe,
              ),
              NavigationDestination(
                icon: const Icon(LuviaIcons.shirt),
                selectedIcon: const Icon(LuviaIcons.shirtFill),
                label: t.navOutfits,
              ),
              NavigationDestination(
                icon: const Icon(LuviaIcons.studio),
                selectedIcon: const Icon(LuviaIcons.studioFill),
                label: t.navStudio,
              ),
              NavigationDestination(
                icon: const Icon(LuviaIcons.user),
                selectedIcon: const Icon(LuviaIcons.userFill),
                label: t.navProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
