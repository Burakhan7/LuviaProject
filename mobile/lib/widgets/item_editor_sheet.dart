import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/wardrobe_item.dart';
import '../theme.dart';
import '../utils/luvia_icons.dart';
import '../utils/wardrobe_labels.dart';
import 'common.dart';

/// Düzenleme ekranından dönen seçim.
class ItemEdit {
  final String category;
  final String color;
  final String season;
  final bool isAvailable;
  final bool attributesChanged;
  final bool delete;

  const ItemEdit({
    required this.category,
    required this.color,
    required this.season,
    required this.isAvailable,
    required this.attributesChanged,
    required this.delete,
  });
}

/// Kaydedilirse ya da silinmek istenirse sonucu, kapatılırsa null döner.
Future<ItemEdit?> showItemEditor(BuildContext context, WardrobeItem item) =>
    showModalBottomSheet<ItemEdit>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ItemEditor(item),
    );

class _ItemEditor extends StatefulWidget {
  final WardrobeItem item;
  const _ItemEditor(this.item);

  @override
  State<_ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends State<_ItemEditor> {
  late final String _initialSeason = widget.item.season ?? 'MidSeason';
  late String _category = widget.item.category;
  late String _color = widget.item.color;
  late String _season = _initialSeason;
  late bool _available = widget.item.isAvailable;

  bool get _attributesChanged =>
      _category != widget.item.category ||
      _color != widget.item.color ||
      _season != _initialSeason;

  bool get _changed =>
      _attributesChanged || _available != widget.item.isAvailable;

  void _close({required bool delete}) => Navigator.pop(
    context,
    ItemEdit(
      category: _category,
      color: _color,
      season: _season,
      isAvailable: _available,
      attributesChanged: _attributesChanged,
      delete: delete,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final item = widget.item;
    final isJewelry = item.group == ItemGroup.jewelry;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      height: 180,
                      child: ItemTile(item, padding: 16, cacheWidth: 800),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.itemName(item),
                                style: LuviaTheme.section.copyWith(
                                  fontSize: 20,
                                ),
                              ),
                              if (item.isLayered)
                                Text(
                                  t.layeredNote,
                                  style: LuviaTheme.secondary,
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          tooltip: t.close,
                          icon: const Icon(LuviaIcons.close),
                        ),
                      ],
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    value: _available,
                    onChanged: (v) => setState(() => _available = v),
                    title: Text(t.useInOutfits, style: LuviaTheme.body),
                    subtitle: Text(
                      t.useInOutfitsHint,
                      style: LuviaTheme.secondary,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Divider(),
                  ),
                  // Takının türü ve mevsimi düzenlenmez
                  if (!isJewelry) ...[
                    _heading(t.category),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _categoryField(t),
                    ),
                    const SizedBox(height: 20),
                  ],
                  _heading('${t.color}: ${t.colorLabel(_color)}'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Wrap(
                      children: [
                        for (final c in itemColors.entries)
                          _swatch(c.key, c.value, t.colorLabel(c.key)),
                      ],
                    ),
                  ),
                  if (!isJewelry) ...[
                    const SizedBox(height: 16),
                    _heading(t.season),
                    PillRow(
                      children: [
                        for (final s in itemSeasons)
                          ChoicePill(
                            label: t.seasonLabel(s),
                            icon: seasonIcon(s),
                            selected: s == _season,
                            onTap: () => setState(() => _season = s),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              spacing: 10,
              children: [
                OutlinedButton(
                  onPressed: () => _close(delete: true),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LuviaTheme.danger,
                  ),
                  child: Text(t.delete),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: _changed ? () => _close(delete: false) : null,
                    child: Text(t.save),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryField(AppLocalizations t) => DropdownButtonFormField<String>(
    initialValue: _category,
    isExpanded: true,
    borderRadius: BorderRadius.circular(LuviaTheme.radius),
    dropdownColor: LuviaTheme.surface,
    icon: const Icon(LuviaIcons.caretDown, size: 20),
    items: [
      // Listede olmayan bir kategori gelirse de alan boş kalmasın
      for (final c in {...editableCategories, widget.item.category})
        DropdownMenuItem(
          value: c,
          child: Text(t.categoryLabel(c), style: LuviaTheme.body),
        ),
    ],
    onChanged: (v) => setState(() => _category = v!),
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
    child: Text(
      text,
      style: LuviaTheme.label.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _swatch(String key, Color color, String label) {
    final selected = key == _color;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkResponse(
        onTap: () => setState(() => _color = key),
        radius: 24,
        child: Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? LuviaTheme.ink : Colors.transparent,
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: ColorDot(color, size: 26),
        ),
      ),
    );
  }
}
