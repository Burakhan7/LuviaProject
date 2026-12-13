import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/wardrobe_item.dart';
import '../services/api_service.dart';
import '../services/weather_service.dart';
import '../theme.dart';
import '../utils/luvia_icons.dart';
import '../utils/wardrobe_labels.dart';
import '../widgets/common.dart';

class StudioScreen extends StatefulWidget {
  final VoidCallback? onOpenWardrobe;
  const StudioScreen({super.key, this.onOpenWardrobe});

  @override
  State<StudioScreen> createState() => StudioScreenState();
}

class StudioScreenState extends State<StudioScreen> {
  final _api = ApiService();

  List<WardrobeItem>? _wardrobe; // null = yükleniyor
  bool _failed = false;
  bool _evaluating = false;
  bool _withDress = false;

  /// Her bölümde seçili parçanın id'si. Çarklarda seçim yoksa ilk parça geçerli.
  final _selected = <ItemGroup, String>{};

  AppLocalizations get _t => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    try {
      final items = await _api.getWardrobe();
      if (!mounted) return;
      setState(() {
        _wardrobe = items.where((i) => i.isAvailable).toList();
        _failed = false;
      });
    } catch (e) {
      debugPrint('Stüdyo gardırobu yüklenemedi: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() => _failed = false);
    refresh();
  }

  List<WardrobeItem> _items(ItemGroup g) =>
      (_wardrobe ?? const <WardrobeItem>[]).inGroup(g);

  bool get _hasDress => _items(ItemGroup.dress).isNotEmpty;
  bool get _hasSeparates =>
      _items(ItemGroup.upper).isNotEmpty || _items(ItemGroup.lower).isNotEmpty;

  /// Elbise varsa üst + alt yerine elbise seçilebilir.
  bool get _dressMode => _hasDress && (_withDress || !_hasSeparates);

  List<ItemGroup> get _wheels => [
    if (_dressMode) ItemGroup.dress else ...[ItemGroup.upper, ItemGroup.lower],
    ItemGroup.shoes,
  ];

  WardrobeItem? _current(ItemGroup g, {required bool fallbackToFirst}) {
    final items = _items(g);
    for (final i in items) {
      if (i.id == _selected[g]) return i;
    }
    return fallbackToFirst ? items.firstOrNull : null;
  }

  Future<void> _pickExtra(ItemGroup g) async {
    final items = _items(g);
    if (items.isEmpty) {
      showMessage(context, _t.noItemInCategory(_t.groupLabel(g)));
      return;
    }
    final picked = await showModalBottomSheet<WardrobeItem>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Text(
                _t.pickSlot(_t.groupLabel(g)),
                style: context.lv.section,
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 130,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => Navigator.pop(sheetContext, items[i]),
                  child: ItemTile(items[i], cacheWidth: 300),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selected[g] = picked.id);
    }
  }

  Future<void> _evaluate() async {
    final ids = [
      for (final g in _wheels) _current(g, fallbackToFirst: true)?.id,
      _current(ItemGroup.accessory, fallbackToFirst: false)?.id,
      _current(ItemGroup.jewelry, fallbackToFirst: false)?.id,
    ].nonNulls.toList();

    if (ids.length < 2) {
      showMessage(context, _t.degerlendirmeIcinEn);
      return;
    }

    setState(() => _evaluating = true);
    try {
      final result = await _api.evaluateOutfit(
        ids,
        WeatherService.seasonFromMonth(),
      );
      if (mounted) _showResult(result.score, result.comments);
    } catch (e) {
      debugPrint('Değerlendirme yapılamadı: $e');
      if (mounted) showMessage(context, _t.errGeneric);
    } finally {
      if (mounted) setState(() => _evaluating = false);
    }
  }

  void _showResult(int score, List<String> comments) {
    final title = score >= 80
        ? _t.scoreGreat
        : (score >= 60 ? _t.scoreOk : _t.scoreLow);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(
                  text: '$score',
                  style: context.lv.title.copyWith(fontSize: 52),
                  children: [
                    TextSpan(
                      text: ' / 100',
                      style: context.lv.secondary.copyWith(
                        fontSize: 18,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(title, style: context.lv.section.copyWith(fontSize: 20)),
              const SizedBox(height: 16),
              for (final c in comments) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(_t.reasonText(c), style: context.lv.body),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: Text(_t.close),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Görünüm ──

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(_t.kombinStudyosu, style: context.lv.title),
          ),
          Expanded(child: _content()),
        ],
      ),
    );
  }

  Widget _content() {
    final wardrobe = _wardrobe;
    if (wardrobe == null) {
      return _failed
          ? StateMessage.error(context, _retry)
          : const Center(child: CircularProgressIndicator());
    }
    if (wardrobe.isEmpty) {
      return StateMessage(
        message: _t.studioEmpty,
        actionLabel: _t.goToWardrobe,
        onAction: widget.onOpenWardrobe,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_hasDress && _hasSeparates)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PillRow(
              children: [
                ChoicePill(
                  label: _t.studioSeparates,
                  icon: ItemGroup.upper.icon,
                  selected: !_dressMode,
                  onTap: () => setState(() => _withDress = false),
                ),
                ChoicePill(
                  label: _t.filterDress,
                  icon: ItemGroup.dress.icon,
                  selected: _dressMode,
                  onTap: () => setState(() => _withDress = true),
                ),
              ],
            ),
          ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(vertical: 8),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: context.lv.tile,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                for (final g in _wheels)
                  Expanded(
                    flex: g == ItemGroup.dress ? 2 : 1,
                    child: _wheel(g),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Row(
            spacing: 10,
            children: [
              _extraSlot(ItemGroup.accessory),
              _extraSlot(ItemGroup.jewelry),
              Expanded(
                child: BusyButton(
                  label: _t.degerlendir,
                  busy: _evaluating,
                  onPressed: _evaluate,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _wheel(ItemGroup g) {
    final items = _items(g);
    if (items.isEmpty) {
      return Center(
        child: Text(
          _t.noItemInCategory(_t.groupLabel(g)),
          style: context.lv.secondary.copyWith(color: context.lv.onTile),
        ),
      );
    }
    return _ItemWheel(
      // Gardırop değişince çark baştan kurulsun
      key: ValueKey('$g-${items.map((i) => i.id).join()}'),
      items: items,
      initialId: _selected[g],
      onSelected: (item) => _selected[g] = item.id,
    );
  }

  /// Aksesuar ve takı isteğe bağlı: dokununca seçilir, dolu iken kaldırılır.
  Widget _extraSlot(ItemGroup g) {
    final item = _current(g, fallbackToFirst: false);
    final label = _t.groupLabel(g);
    return Semantics(
      button: true,
      label: item == null ? label : '${_t.removeItem}: ${_t.itemName(item)}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: item == null
            ? () => _pickExtra(g)
            : () => setState(() => _selected.remove(g)),
        child: SizedBox.square(
          dimension: 72,
          child: item == null
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.lv.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.lv.line),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(g.icon, size: 26),
                      const SizedBox(height: 2),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            style: context.lv.label.copyWith(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    ItemTile(item, cacheWidth: 200),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: CircleAvatar(
                        radius: 9,
                        backgroundColor: context.lv.ink,
                        child: Icon(
                          LuviaIcons.close,
                          size: 12,
                          color: context.lv.onInk,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Yatay çark: ortadaki parça seçilidir, yandakiler soluk görünür.
class _ItemWheel extends StatefulWidget {
  final List<WardrobeItem> items;
  final String? initialId;
  final ValueChanged<WardrobeItem> onSelected;

  const _ItemWheel({
    super.key,
    required this.items,
    required this.initialId,
    required this.onSelected,
  });

  @override
  State<_ItemWheel> createState() => _ItemWheelState();
}

class _ItemWheelState extends State<_ItemWheel> {
  late int _current;
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    final i = widget.items.indexWhere((e) => e.id == widget.initialId);
    _current = i < 0 ? 0 : i;
    _controller = PageController(initialPage: _current, viewportFraction: 0.42);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _controller,
      itemCount: widget.items.length,
      onPageChanged: (i) {
        setState(() => _current = i);
        widget.onSelected(widget.items[i]);
      },
      itemBuilder: (context, i) {
        final selected = i == _current;
        return GestureDetector(
          onTap: () => _controller.animateToPage(
            i,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          ),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: selected ? 1 : 0.3,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 180),
              scale: selected ? 1 : 0.75,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: ItemImage(widget.items[i]),
              ),
            ),
          ),
        );
      },
    );
  }
}
