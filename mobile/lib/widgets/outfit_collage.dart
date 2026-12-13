import 'package:flutter/material.dart';
import '../models/wardrobe_item.dart';
import '../theme.dart';
import '../utils/wardrobe_labels.dart';
import 'common.dart';

/// Kombini düz bir yüzeye serilmiş gibi gösterir: solda giyilen ana parçalar,
/// sağda dış katman, ayakkabı ve tamamlayıcılar.
class OutfitCollage extends StatelessWidget {
  final List<WardrobeItem> items;
  final double height;

  const OutfitCollage({super.key, required this.items, this.height = 320});

  static const _outerwear = {'Jacket', 'Coat', 'Blazer', 'Cardigan'};

  @override
  Widget build(BuildContext context) {
    final dresses = items.inGroup(ItemGroup.dress);
    // İçteki parça önce gelsin, dış giyim yan sütuna kalsın
    final uppers = [
      ...items
          .inGroup(ItemGroup.upper)
          .where((i) => !_outerwear.contains(i.category)),
      ...items
          .inGroup(ItemGroup.upper)
          .where((i) => _outerwear.contains(i.category)),
    ];

    final main = <WardrobeItem>[
      ...dresses.take(1),
      if (dresses.isEmpty) ...uppers.take(1),
      ...items.inGroup(ItemGroup.lower).take(1),
    ];
    final side = <WardrobeItem>[
      ...uppers.where((i) => !main.contains(i)),
      ...items.inGroup(ItemGroup.shoes),
      ...items.inGroup(ItemGroup.accessory),
      ...items.inGroup(ItemGroup.jewelry),
    ];

    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuviaTheme.tile,
        borderRadius: BorderRadius.circular(LuviaTheme.radius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (main.isNotEmpty) Expanded(flex: 3, child: _column(main)),
          if (side.isNotEmpty) Expanded(flex: 2, child: _column(side)),
        ],
      ),
    );
  }

  Widget _column(List<WardrobeItem> column) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final item in column)
        Expanded(
          flex:
              item.group == ItemGroup.jewelry ||
                  item.group == ItemGroup.accessory
              ? 2
              : 3,
          child: ItemImage(item, cacheWidth: 600),
        ),
    ],
  );
}
