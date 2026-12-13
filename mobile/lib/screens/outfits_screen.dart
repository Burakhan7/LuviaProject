import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../l10n/app_localizations.dart';
import '../models/outfit.dart';
import '../services/api_service.dart';
import '../services/weather_service.dart';
import '../theme.dart';
import '../utils/luvia_icons.dart';
import '../utils/wardrobe_labels.dart';
import '../widgets/common.dart';
import '../widgets/outfit_collage.dart';

class OutfitsScreen extends StatefulWidget {
  const OutfitsScreen({super.key});
  @override
  State<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends State<OutfitsScreen> {
  static const _seasons = ['Summer', 'MidSeason', 'Winter'];
  static const _formalities = [
    'Loungewear',
    'Casual',
    'SmartCasual',
    'Business',
    'Formal',
  ];
  static const _styles = [
    'Casual',
    'Sporty',
    'Classic',
    'Streetwear',
    'Minimal',
    'Bohemian',
    'Surprise',
  ];
  static const _pageSize = 5;
  static const _maxOffset = 10;

  final _api = ApiService();
  final _weather = WeatherService();
  final _resultsKey = GlobalKey();

  Future<OutfitResult>? _future;

  String _season = 'MidSeason';
  String _formality = 'Casual';
  String? _color; // null = fark etmez
  String? _style; // null = fark etmez

  bool _useWeather = false;
  bool _weatherLoading = false;
  WeatherResult? _weatherResult;
  DailyForecast? _forecast;

  int _offset = 0;
  bool _shown = false; // bu seçimlerle öneri alındı mı

  AppLocalizations get _t => AppLocalizations.of(context)!;

  /// Seçim değişince öneriler baştan başlar.
  void _select(VoidCallback change) => setState(() {
    change();
    _offset = 0;
    _shown = false;
  });

  void _generate() {
    if (_shown) {
      if (_offset >= _maxOffset) {
        showMessage(context, _t.buBaglamIcin);
        return;
      }
      _offset += _pageSize;
    }
    _shown = true;
    _fetch();
  }

  void _fetch() {
    final range = _useWeather ? _forecast?.fromNowRange() : null;
    setState(() {
      _future = _api.getOutfits(
        _season,
        _formality,
        preferredColor: _color,
        preferredStyle: _style,
        offset: _offset,
        minTemp: range?.$1,
        maxTemp: range?.$2,
        condition: range?.$3,
      )..ignore(); // hatayı FutureBuilder gösterir
    });
    // Sonuçlar seçimlerin altında kalıyor, görünür hale getir
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _resultsKey.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  // ── Hava ──

  Future<void> _toggleWeather(bool value) async {
    if (!value) {
      _select(() => _useWeather = false);
      return;
    }
    setState(() => _weatherLoading = true);
    final now = await _weather.getWeather();
    final today = await _weather.getTodayForecast();
    if (!mounted) return;
    setState(() => _weatherLoading = false);

    final result = now.result;
    if (now.status != WeatherStatus.ok || result == null) {
      _showWeatherError(now.status);
      return;
    }
    _select(() {
      _forecast = today.forecast;
      _weatherResult = result;
      _season = result.season;
      _useWeather = true;
    });
  }

  void _showWeatherError(WeatherStatus status) {
    final message = switch (status) {
      WeatherStatus.serviceDisabled => _t.locErrServiceOff,
      WeatherStatus.deniedForever => _t.locErrForever,
      WeatherStatus.denied => _t.locErrDenied,
      _ => _t.locErrUnknown,
    };
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t.konumIzni),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_t.ok),
          ),
          if (status == WeatherStatus.deniedForever)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Geolocator.openAppSettings();
              },
              child: Text(_t.ayarlariAc),
            ),
        ],
      ),
    );
  }

  // ── Görünüm ──

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 20, bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _padded(Text(_t.kombinOner, style: LuviaTheme.title)),
            const SizedBox(height: 12),
            _weatherSwitch(),
            const SizedBox(height: 12),
            _section(_t.season, [
              for (final s in _seasons)
                ChoicePill(
                  label: _t.seasonLabel(s),
                  icon: seasonIcon(s),
                  selected: s == _season,
                  // Hava açıkken mevsimi hava belirler
                  onTap: _useWeather ? null : () => _select(() => _season = s),
                ),
            ]),
            _section(_t.environment, [
              for (final f in _formalities)
                ChoicePill(
                  label: _t.formalityLabel(f),
                  selected: f == _formality,
                  onTap: () => _select(() => _formality = f),
                ),
            ]),
            _section(_t.colorPreference, [
              ChoicePill(
                label: _t.anyOption,
                selected: _color == null,
                onTap: () => _select(() => _color = null),
              ),
              for (final c in itemColors.entries)
                ChoicePill(
                  label: _t.colorLabel(c.key),
                  swatch: c.value,
                  selected: c.key == _color,
                  onTap: () => _select(() => _color = c.key),
                ),
            ]),
            _section(_t.stylePreference, [
              ChoicePill(
                label: _t.anyOption,
                selected: _style == null,
                onTap: () => _select(() => _style = null),
              ),
              for (final s in _styles)
                ChoicePill(
                  label: _t.styleLabel(s),
                  selected: s == _style,
                  onTap: () => _select(() => _style = s),
                ),
            ]),
            const SizedBox(height: 4),
            _padded(
              FilledButton(
                onPressed: _generate,
                child: Text(_shown ? _t.suggestAnother : _t.createOutfit),
              ),
            ),
            SizedBox(key: _resultsKey, height: 24),
            if (_future != null) _results(),
          ],
        ),
      ),
    );
  }

  Widget _padded(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: LuviaTheme.gutter),
    child: child,
  );

  Widget _section(String title, List<Widget> pills) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        _padded(Text(title, style: LuviaTheme.label.copyWith(fontSize: 14))),
        PillRow(children: pills),
      ],
    ),
  );

  Widget _weatherSwitch() {
    final weather = _weatherResult;
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      value: _useWeather,
      onChanged: _weatherLoading ? null : _toggleWeather,
      secondary: const Icon(LuviaIcons.cloudSun, size: 28),
      title: Text(_t.useWeather, style: LuviaTheme.body),
      subtitle: Text(
        _useWeather && weather != null
            ? _t.weatherOn(weather.temp.round(), _t.seasonLabel(_season))
            : _t.weatherHint,
        style: LuviaTheme.secondary,
      ),
    );
  }

  Widget _results() {
    return FutureBuilder<OutfitResult>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 320,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError) return StateMessage.error(context, _fetch);

        final result = snap.data!;
        if (result.missingMessage != null) {
          return StateMessage(message: result.missingMessage!);
        }
        if (result.outfits.isEmpty) {
          return StateMessage(message: _t.buBaglamaUygun);
        }
        return _padded(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 32,
            children: result.outfits.map(_outfit).toList(),
          ),
        );
      },
    );
  }

  Widget _outfit(Outfit outfit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutfitCollage(items: outfit.items),
        const SizedBox(height: 12),
        Text(
          _t.matchPercent((outfit.score * 100).round()),
          style: LuviaTheme.section,
        ),
        for (final reason in outfit.reasons)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(_t.reasonText(reason), style: LuviaTheme.secondary),
          ),
      ],
    );
  }
}
