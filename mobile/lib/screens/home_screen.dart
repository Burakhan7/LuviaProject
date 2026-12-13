import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../models/outfit.dart';
import '../models/wardrobe_item.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/weather_service.dart';
import '../theme.dart';
import '../utils/luvia_icons.dart';
import '../utils/wardrobe_labels.dart';
import '../widgets/common.dart';
import '../widgets/outfit_collage.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenWardrobe;
  final VoidCallback? onAddItem;

  const HomeScreen({super.key, this.onOpenWardrobe, this.onAddItem});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final _api = ApiService();
  final _weather = WeatherService();
  final _auth = AuthService();

  late Future<List<WardrobeItem>> _wardrobeFuture;
  late Future<void> _weatherReady;
  Future<Outfit?>? _dailyFuture;

  WeatherResult? _currentWeather;
  DailyForecast? _forecast;
  WeatherStatus? _forecastStatus; // tahmin yoksa nedeni
  bool _dailyOpened = false;
  bool _checkingDaily = true;

  AppLocalizations get _t => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _wardrobeFuture = _api.getWardrobe()..ignore();
    _weatherReady = _loadWeather();
    _checkDailyStatus();
  }

  Future<void> _loadWeather() async {
    final now = await _weather.getWeather();
    final today = await _weather.getTodayForecast();
    if (!mounted) return;
    setState(() {
      _currentWeather = now.result;
      _forecast = today.forecast;
      _forecastStatus = today.status;
    });
  }

  void refresh() {
    setState(() {
      _wardrobeFuture = _api.getWardrobe()..ignore();
    });
  }

  // ── Günün kombini ──

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> _checkDailyStatus() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _dailyOpened = prefs.getString('daily_outfit_date') == _todayKey();
      _checkingDaily = false;
    });
    if (_dailyOpened) _loadDailyOutfit();
  }

  void _loadDailyOutfit() {
    setState(() {
      _dailyFuture = _fetchDailyOutfit()..ignore();
    });
  }

  Future<Outfit?> _fetchDailyOutfit() async {
    // Kombin havaya göre seçiliyor; hava gecikirse de çok bekletme
    await _weatherReady.timeout(const Duration(seconds: 5), onTimeout: () {});
    final range = _forecast?.dayRange();
    return _api.getDailyOutfit(
      _forecast?.season ??
          _currentWeather?.season ??
          WeatherService.seasonFromMonth(),
      'Casual',
      minTemp: range?.$1,
      maxTemp: range?.$2,
      condition: range?.$3,
    );
  }

  Future<void> _openDailyOutfit() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('daily_outfit_date', _todayKey());
    if (!mounted) return;
    setState(() => _dailyOpened = true);
    _loadDailyOutfit();
  }

  // ── Eylemler ──

  Future<void> _openAuth() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AuthScreen()));
    if (mounted) refresh();
  }

  Future<void> _requestLocation() async {
    switch (_forecastStatus) {
      case WeatherStatus.serviceDisabled:
        await Geolocator.openLocationSettings();
      case WeatherStatus.deniedForever:
        await Geolocator.openAppSettings();
      default:
        await Geolocator.requestPermission();
    }
    if (mounted) _weatherReady = _loadWeather();
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return _t.greetingMorning;
    if (h >= 12 && h < 18) return _t.greetingDay;
    return _t.greetingEvening;
  }

  // ── Görünüm ──

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: FutureBuilder<List<WardrobeItem>>(
        future: _wardrobeFuture,
        builder: (context, snap) {
          return ListView(
            padding: const EdgeInsets.only(top: 20, bottom: 32),
            children: [
              _padded(_header()),
              const SizedBox(height: 20),
              _padded(_dailyOutfit()),
              ..._weatherSection(),
              if (_auth.isGuest && snap.hasData) ...[
                const SizedBox(height: 16),
                _padded(_guestNotice(snap.data!.length)),
              ],
              const SizedBox(height: 28),
              ..._recentSection(snap),
            ],
          );
        },
      ),
    );
  }

  Widget _padded(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: LuviaTheme.gutter),
    child: child,
  );

  Widget _header() {
    final weather = _currentWeather;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [
            _greeting,
            if (weather != null)
              '${weather.temp.round()}° ${weather.city ?? ''}'.trim(),
          ].join(' · '),
          style: context.lv.secondary.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 4),
        Text(_t.bugunNeGiysek, style: context.lv.title),
      ],
    );
  }

  Widget _dailyOutfit() {
    if (_checkingDaily) return const SizedBox(height: 200);
    if (!_dailyOpened) {
      return Panel(
        color: context.lv.rose,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _t.bugununKombini,
              style: context.lv.section.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 6),
            Text(_t.dailyPrompt, style: context.lv.body),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _openDailyOutfit,
              child: Text(_t.bugununKombininiGor),
            ),
          ],
        ),
      );
    }

    return FutureBuilder<Outfit?>(
      future: _dailyFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Container(
            height: 340,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.lv.surface,
              borderRadius: BorderRadius.circular(LuviaTheme.radius),
            ),
            child: const CircularProgressIndicator(),
          );
        }
        if (snap.hasError) {
          return Panel(
            child: StateMessage(
              message: _t.dailyError,
              actionLabel: _t.tryAgain,
              onAction: _loadDailyOutfit,
            ),
          );
        }
        final outfit = snap.data;
        if (outfit == null) {
          return Panel(
            child: StateMessage(
              message: _t.kombinOlusturmakIcin,
              actionLabel: _t.tryAgain,
              onAction: _loadDailyOutfit,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutfitCollage(items: outfit.items, height: 340),
            const SizedBox(height: 10),
            Text(_t.bugununKombini, style: context.lv.section),
            Text(_t.itemNames(outfit.items), style: context.lv.secondary),
          ],
        );
      },
    );
  }

  // ── Hava ──

  List<Widget> _weatherSection() {
    final forecast = _forecast;
    if (forecast != null) {
      return [const SizedBox(height: 24), _padded(_forecastPanel(forecast))];
    }
    // Hata durumunda sessiz kal; sadece kullanıcının çözebileceği durumda sor
    if (_forecastStatus == null || _forecastStatus == WeatherStatus.error) {
      return const [];
    }
    return [
      const SizedBox(height: 24),
      _padded(
        _notice(
          _forecastStatus == WeatherStatus.serviceDisabled
              ? _t.locationServiceOff
              : _t.locationPermissionAsk,
          _t.izinVer,
          _requestLocation,
        ),
      ),
    ];
  }

  Widget _forecastPanel(DailyForecast f) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(_tip(f), style: context.lv.label)),
              const SizedBox(width: 12),
              Text(
                '${f.minTemp.round()}° / ${f.maxTemp.round()}°',
                style: context.lv.label.copyWith(color: context.lv.inkSoft),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in f.slots.take(6))
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${s.hour.toString().padLeft(2, '0')}:00',
                        style: context.lv.secondary.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        _conditionIcon(s.condition, s.hour).$1,
                        size: 26,
                        color: _conditionIcon(s.condition, s.hour).$2,
                        semanticLabel: _conditionLabel(s.condition),
                      ),
                      const SizedBox(height: 6),
                      Text('${s.temp.round()}°', style: context.lv.label),
                      if (s.pop >= 20)
                        Text(
                          _t.rainChance(s.pop),
                          style: context.lv.secondary.copyWith(fontSize: 12),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _tip(DailyForecast f) {
    final rainy = f.slots.any((s) => s.pop >= 40);
    if (rainy) return f.minTemp < 16 ? _t.tipUmbrellaJacket : _t.tipUmbrella;
    if (f.maxTemp < 10) return _t.tipHeavy;
    if (f.minTemp < 16) return _t.tipLightJacket;
    if (f.maxTemp > 26) return _t.tipLight;
    return _t.tipNice;
  }

  (IconData, Color) _conditionIcon(String condition, int hour) =>
      switch (condition) {
        'Rain' || 'Drizzle' => (LuviaIcons.rainFill, const Color(0xFF4F7FB8)),
        'Snow' => (LuviaIcons.snowFill, const Color(0xFF7FA6C9)),
        'Thunderstorm' => (LuviaIcons.stormFill, const Color(0xFF8580A6)),
        'Clear' =>
          hour >= 6 && hour < 19
              ? (LuviaIcons.sunFill, const Color(0xFFE5A52F))
              : (LuviaIcons.moonFill, const Color(0xFF7A6BA8)),
        _ => (LuviaIcons.cloudFill, const Color(0xFFA9A3B5)),
      };

  String _conditionLabel(String condition) => switch (condition) {
    'Rain' || 'Drizzle' => _t.weatherRainy,
    'Snow' => _t.weatherSnowy,
    'Thunderstorm' => _t.weatherStorm,
    'Clear' => _t.weatherClear,
    _ => _t.weatherCloudy,
  };

  // ── Misafir ve bildirim satırları ──

  Widget _guestNotice(int count) => _notice(
    count == 0 ? _t.guestMode : _t.guestItemsWarn(count),
    _t.register,
    _openAuth,
  );

  Widget _notice(String text, String action, VoidCallback onTap) => Panel(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
    child: Row(
      children: [
        Expanded(child: Text(text, style: context.lv.secondary)),
        const SizedBox(width: 8),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    ),
  );

  // ── Son eklenenler ──

  List<Widget> _recentSection(AsyncSnapshot<List<WardrobeItem>> snap) {
    final items = snap.data ?? const <WardrobeItem>[];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
        child: Row(
          children: [
            Expanded(child: Text(_t.sonEklenenler, style: context.lv.section)),
            if (items.isNotEmpty)
              TextButton(
                onPressed: widget.onOpenWardrobe,
                child: Text(_t.seeAll),
              ),
          ],
        ),
      ),
      if (snap.hasError)
        StateMessage.error(context, refresh)
      else
        SizedBox(
          height: 108 + MediaQuery.textScalerOf(context).scale(44),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: LuviaTheme.gutter),
            children: [
              _addCard(),
              for (final item in items.take(10)) _recentCard(item),
            ],
          ),
        ),
    ];
  }

  Widget _recentCard(WardrobeItem item) => _stripCard(
    onTap: widget.onOpenWardrobe,
    label: _t.itemName(item),
    child: ItemTile(item, cacheWidth: 300),
  );

  Widget _addCard() => _stripCard(
    onTap: widget.onAddItem,
    label: _t.fotografEkle,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.lv.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: CircleAvatar(
          radius: 26,
          backgroundColor: context.lv.primary,
          foregroundColor: context.lv.onPrimary,
          child: Icon(LuviaIcons.cameraPlus, size: 26),
        ),
      ),
    ),
  );

  Widget _stripCard({
    required VoidCallback? onTap,
    required String label,
    required Widget child,
  }) => Padding(
    padding: const EdgeInsets.only(right: 12),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 100, height: 100, child: child),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.lv.label,
            ),
          ],
        ),
      ),
    ),
  );
}
