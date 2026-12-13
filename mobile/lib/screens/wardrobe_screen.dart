import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../l10n/app_localizations.dart';
import '../models/wardrobe_item.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../utils/luvia_icons.dart';
import '../utils/wardrobe_labels.dart';
import '../widgets/common.dart';
import '../widgets/item_editor_sheet.dart';

class WardrobeScreen extends StatefulWidget {
  /// Gardırop her yüklendiğinde güncel listeyle çağrılır.
  final ValueChanged<List<WardrobeItem>>? onLoaded;

  const WardrobeScreen({super.key, this.onLoaded});

  @override
  State<WardrobeScreen> createState() => WardrobeScreenState();
}

class WardrobeScreenState extends State<WardrobeScreen> {
  final _api = ApiService();
  final _storage = StorageService();
  late Future<List<WardrobeItem>> _future;

  bool _uploading = false;
  bool _fabExpanded = true;
  int _uploadCurrent = 0;
  int _uploadTotal = 0;

  ItemGroup? _filter; // null = tümü
  int? _itemCount; // null = henüz yüklenmedi

  // Boş gardıropta ortadaki ekleme butonu; ipucu bunu gösterir
  final _addKey = GlobalKey();
  final _firstItemKey = GlobalKey();
  bool _cameraTutorialActive = false;
  bool _cameraTutorialDone = false; // oturumluk
  bool _cardTutorialShown = false;
  TutorialCoachMark? _cameraTutorial;

  AppLocalizations get _t => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _future = _load()..ignore();
  }

  Future<List<WardrobeItem>> _load() async {
    final items = await _api.getWardrobe();
    if (mounted) {
      setState(() => _itemCount = items.length);
      widget.onLoaded?.call(items);
    }
    return items;
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      _future = _load()..ignore();
    });
  }

  Future<void> _pullToRefresh() async {
    _refresh();
    try {
      await _future;
    } catch (_) {
      // Hata durumunu FutureBuilder gösteriyor
    }
  }

  void _snack(String text) {
    if (mounted) showMessage(context, text);
  }

  // ── İpuçları ──

  /// main'den çağrılır: sekmeye gelince boş gardırop için ekleme ipucu.
  Future<void> checkCameraTutorial() async {
    if (_itemCount != 0 || _cameraTutorialActive || _cameraTutorialDone) return;
    _cameraTutorialActive = true;

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted ||
        _itemCount != 0 ||
        _addKey.currentContext == null ||
        !Visibility.of(context)) {
      _cameraTutorialActive = false;
      return;
    }

    _cameraTutorial = TutorialCoachMark(
      targets: [
        _tip(
          _addKey,
          _t.cameraTutorial,
          ContentAlign.top,
          dismissible: false,
          radius: 32,
        ),
      ],
      colorShadow: LuviaPalette.light.ink,
      hideSkip: true,
      onClickTarget: (_) {
        _cameraTutorialDone = true;
        _cameraTutorial?.finish();
        showAddSheet();
      },
      onFinish: () => _cameraTutorialActive = false,
    )..show(context: context);
  }

  Future<void> _maybeShowCardTutorial() async {
    // Başka bir sekme açıkken ipucu çıkmasın
    if (_cardTutorialShown || !Visibility.of(context)) return;
    _cardTutorialShown = true;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('gallery_tutorial_done') ?? false) return;
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    if (_firstItemKey.currentContext == null || !Visibility.of(context)) {
      _cardTutorialShown = false;
      return;
    }

    void done() => prefs.setBool('gallery_tutorial_done', true);
    TutorialCoachMark(
      targets: [_tip(_firstItemKey, _t.cardTip, ContentAlign.bottom)],
      colorShadow: LuviaPalette.light.ink,
      textSkip: _t.skip,
      onFinish: done,
      onSkip: () {
        done();
        return true;
      },
    ).show(context: context);
  }

  TargetFocus _tip(
    GlobalKey key,
    String text,
    ContentAlign align, {
    bool dismissible = true,
    double radius = LuviaTheme.radius,
  }) => TargetFocus(
    identify: text,
    keyTarget: key,
    shape: ShapeLightFocus.RRect,
    radius: radius,
    enableOverlayTab: dismissible,
    enableTargetTab: true,
    contents: [
      TargetContent(
        align: align,
        child: Text(
          text,
          style: context.lv.body.copyWith(color: Colors.white, fontSize: 16),
        ),
      ),
    ],
  );

  // ── Ekleme ──

  /// Ana sayfadaki "Ekle" kısayolu da bunu açar.
  void showAddSheet() {
    if (_uploading) return;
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
              _addOption(
                sheetContext,
                title: _t.addSingleTitle,
                subtitle: _t.addSingleSubtitle,
                fullbody: false,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(),
              ),
              _addOption(
                sheetContext,
                title: _t.captureOutfitTitle,
                subtitle: _t.captureOutfitSubtitle,
                fullbody: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addOption(
    BuildContext sheetContext, {
    required String title,
    required String subtitle,
    required bool fullbody,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 12,
          children: [
            Icon(
              fullbody ? LuviaIcons.person : LuviaIcons.shirt,
              size: 30,
              color: context.lv.primary,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.lv.section),
                  Text(subtitle, style: context.lv.secondary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: context.lv.primarySoft,
                  foregroundColor: context.lv.primary,
                ),
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _addFromCamera(fullbody);
                },
                icon: const Icon(LuviaIcons.camera, size: 22),
                label: Text(_t.capture),
              ),
            ),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: context.lv.primarySoft,
                  foregroundColor: context.lv.primary,
                ),
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _addFromGallery(fullbody);
                },
                icon: const Icon(LuviaIcons.images, size: 22),
                label: Text(_t.gallery),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _submit(String url, bool fullbody) =>
      fullbody ? _api.addFullbody(url) : _api.addItem(url);

  Future<void> _addFromCamera(bool fullbody) async {
    setState(() {
      _uploading = true;
      _uploadCurrent = 1;
      _uploadTotal = 1;
    });
    try {
      final url = await _storage.pickAndUpload(source: ImageSource.camera);
      if (url == null) return; // kullanıcı vazgeçti
      await _submit(url, fullbody);
      _refresh();
      if (mounted) _snack(_t.itemAdded);
    } catch (e) {
      debugPrint('Parça eklenemedi: $e');
      if (mounted) _snack(_t.errGeneric);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _addFromGallery(bool fullbody) async {
    final maxCount = fullbody ? 3 : 5;
    final files = await _storage.pickMultiple(maxCount: maxCount);
    if (!mounted) return;
    if (files == null) {
      _showLimitDialog(maxCount);
      return;
    }
    if (files.isEmpty) return;

    var failed = 0;
    setState(() {
      _uploading = true;
      _uploadTotal = files.length;
    });
    for (var i = 0; i < files.length; i++) {
      if (!mounted) return;
      setState(() => _uploadCurrent = i + 1);
      try {
        final url = await _storage.uploadBytes(await files[i].readAsBytes());
        await _submit(url, fullbody);
        _refresh(); // eklenenler tek tek görünsün
      } catch (e) {
        failed++;
        debugPrint('Fotoğraf ${i + 1} eklenemedi: $e');
      }
    }
    if (!mounted) return;
    setState(() => _uploading = false);

    final added = files.length - failed;
    if (added == 0) {
      _snack(_t.errGeneric);
    } else {
      _snack(failed == 0 ? _t.bulkDone(added) : _t.bulkPartial(added, failed));
    }
  }

  void _showLimitDialog(int maxCount) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(_t.cokFazlaFotograf),
      content: Text(_t.tooManyPhotosContent(maxCount)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(_t.ok),
        ),
      ],
    ),
  );

  // ── Düzenleme ve silme ──

  Future<void> _openItem(WardrobeItem item) async {
    final edit = await showItemEditor(context, item);
    if (edit == null || !mounted) return;
    if (edit.delete) {
      await _confirmDelete(item);
      return;
    }
    try {
      if (edit.isAvailable != item.isAvailable) {
        await _api.setAvailability(item.id, edit.isAvailable);
      }
      if (edit.attributesChanged) {
        await _api.correctItem(item.id, edit.category, edit.color, edit.season);
      }
      if (mounted) _snack(_t.guncellendi);
    } catch (e) {
      debugPrint('Parça güncellenemedi: $e');
      if (mounted) _snack(_t.errGeneric);
    }
    _refresh();
  }

  Future<void> _confirmDelete(WardrobeItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t.deleteItemTitle),
        content: Text(_t.deleteItemBody(_t.itemName(item))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_t.vazgec),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: context.lv.danger),
            child: Text(_t.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _api.deleteItem(item.id);
      _refresh();
      if (mounted) _snack(_t.itemDeleted);
    } catch (e) {
      debugPrint('Parça silinemedi: $e');
      if (mounted) _snack(_t.errGeneric);
    }
  }

  // ── Görünüm ──

  void _setFilter(ItemGroup? g) => setState(() {
    _filter = g;
    _fabExpanded = true; // kısa listede geri kaydırmak mümkün olmayabilir
  });

  bool _onScroll(UserScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    final expanded = switch (n.direction) {
      ScrollDirection.reverse => false,
      ScrollDirection.forward => true,
      ScrollDirection.idle => _fabExpanded,
    };
    if (expanded != _fabExpanded) setState(() => _fabExpanded = expanded);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Boş gardıropta ekleme butonu zaten ekranın ortasında
      floatingActionButton: (_itemCount ?? 0) == 0
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              onPressed: _uploading ? null : showAddSheet,
              // Aşağı kaydırınca sadece ikon kalır, kıyafetlerin üstünü kapatmaz
              isExtended: _fabExpanded,
              extendedPadding: EdgeInsets.only(
                left: 16,
                right: _fabExpanded ? 20 : 16,
              ),
              tooltip: _t.fotografEkle,
              icon: _uploading
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        color: context.lv.onPrimary,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(LuviaIcons.cameraPlus, size: 24),
              label: Text(_t.addItem),
            ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: Text(_t.gardirobum, style: context.lv.title),
            ),
            PillRow(
              children: [
                ChoicePill(
                  label: _t.filterAll,
                  selected: _filter == null,
                  onTap: () => _setFilter(null),
                ),
                for (final g in ItemGroup.values)
                  ChoicePill(
                    label: _t.groupLabel(g),
                    icon: g.icon,
                    selected: _filter == g,
                    onTap: () => _setFilter(g),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (_uploading) _uploadStatus(),
            Expanded(
              child: NotificationListener<UserScrollNotification>(
                onNotification: _onScroll,
                child: FutureBuilder<List<WardrobeItem>>(
                  future: _future,
                  builder: (_, snap) => _content(snap),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _uploadStatus() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          _uploadTotal > 1
              ? _t.bulkProgress(_uploadCurrent, _uploadTotal)
              : _t.uploadingItem,
          style: context.lv.label,
        ),
        LinearProgressIndicator(
          // Tek fotoğrafta ilerleme bilinmiyor; çokluda biten fotoğraf sayısı
          value: _uploadTotal > 1 ? (_uploadCurrent - 1) / _uploadTotal : null,
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
          backgroundColor: context.lv.line,
        ),
      ],
    ),
  );

  Widget _content(AsyncSnapshot<List<WardrobeItem>> snap) {
    if (snap.hasError) return StateMessage.error(context, _refresh);
    if (!snap.hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    final all = snap.data!;
    if (all.isEmpty) {
      return StateMessage(
        title: _t.gardirobunBos,
        message: _t.ilkKiyafetiniEkle,
        actionLabel: _t.fotografEkle,
        actionIcon: LuviaIcons.cameraPlus,
        actionKey: _addKey,
        onAction: _uploading ? null : showAddSheet,
      );
    }
    final filter = _filter;
    final items = filter == null ? all : all.inGroup(filter);
    if (items.isEmpty) {
      return StateMessage(message: _t.noItemInFilter(_t.groupLabel(filter!)));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeShowCardTutorial();
    });

    return RefreshIndicator(
      onRefresh: _pullToRefresh,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 150,
          crossAxisSpacing: 12,
          mainAxisSpacing: 14,
          // Yazı boyutu büyütülünce etiket sığsın
          mainAxisExtent: 130 + MediaQuery.textScalerOf(context).scale(42),
        ),
        itemCount: items.length,
        itemBuilder: (_, i) =>
            _card(items[i], key: i == 0 ? _firstItemKey : null),
      ),
    );
  }

  Widget _card(WardrobeItem item, {Key? key}) {
    final off = !item.isAvailable;
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: () => _openItem(item),
      onLongPress: () => _confirmDelete(item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 124,
            child: Opacity(opacity: off ? 0.4 : 1, child: ItemTile(item)),
          ),
          const SizedBox(height: 6),
          Text(
            _t.itemName(item),
            maxLines: off ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: context.lv.label,
          ),
          if (off)
            Text(
              _t.musaitDegil,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.lv.secondary.copyWith(fontSize: 12),
            ),
        ],
      ),
    );
  }
}
