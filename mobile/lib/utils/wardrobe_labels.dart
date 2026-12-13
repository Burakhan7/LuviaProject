import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/wardrobe_item.dart';
import 'luvia_icons.dart';

/// Parçaların ekranda gruplandığı bölümler.
enum ItemGroup {
  upper(LuviaIcons.shirt),
  lower(LuviaIcons.pants),
  dress(LuviaIcons.dress),
  shoes(LuviaIcons.sneaker),
  accessory(LuviaIcons.bag),
  jewelry(LuviaIcons.gem);

  final IconData icon;
  const ItemGroup(this.icon);
}

IconData seasonIcon(String season) => switch (season) {
  'Summer' => LuviaIcons.sun,
  'Winter' => LuviaIcons.snowflake,
  'MidSeason' => LuviaIcons.leaf,
  _ => LuviaIcons.calendar,
};

const _upperCategories = {
  'TShirt',
  'Shirt',
  'Sweater',
  'Hoodie',
  'Cardigan',
  'Jacket',
  'Coat',
  'Blazer',
};
const _lowerCategories = {'Jeans', 'Pants', 'Shorts', 'Skirt', 'Sweatpants'};

/// Düzenleme ekranında seçilebilen kategoriler (takının türü değiştirilmez).
const editableCategories = [
  'TShirt',
  'Shirt',
  'Sweater',
  'Hoodie',
  'Cardigan',
  'Jacket',
  'Coat',
  'Blazer',
  'Jeans',
  'Pants',
  'Shorts',
  'Skirt',
  'Sweatpants',
  'Dress',
  'Sneakers',
  'Boots',
  'Heels',
  'Sandals',
  'Hat',
  'Bag',
];

const itemSeasons = ['Summer', 'MidSeason', 'Winter', 'AllSeason'];

/// Backend renk adı → ekrandaki örnek renk.
const itemColors = <String, Color>{
  'Black': Color(0xFF1B1A1D),
  'White': Color(0xFFFFFFFF),
  'Gray': Color(0xFF97979C),
  'Navy': Color(0xFF1F2A4D),
  'Blue': Color(0xFF3A6FB5),
  'Turquoise': Color(0xFF3BA9A6),
  'Green': Color(0xFF3F7D4E),
  'Khaki': Color(0xFF7F7A4C),
  'Yellow': Color(0xFFEBC546),
  'Orange': Color(0xFFDF7F35),
  'Red': Color(0xFFC3313A),
  'Burgundy': Color(0xFF6B1F31),
  'Pink': Color(0xFFE79AB4),
  'Purple': Color(0xFF77509E),
  'Brown': Color(0xFF6E4A35),
  'Beige': Color(0xFFD6C3A5),
  'Cream': Color(0xFFF4EBD6),
};

extension WardrobeItemGroup on WardrobeItem {
  ItemGroup? get group {
    switch (kind) {
      case 'Shoes':
        return ItemGroup.shoes;
      case 'Accessory':
        return ItemGroup.accessory;
      case 'Jewelry':
        return ItemGroup.jewelry;
    }
    if (category == 'Dress') return ItemGroup.dress;
    if (_upperCategories.contains(category)) return ItemGroup.upper;
    if (_lowerCategories.contains(category)) return ItemGroup.lower;
    return null;
  }
}

extension WardrobeItems on Iterable<WardrobeItem> {
  List<WardrobeItem> inGroup(ItemGroup g) =>
      where((i) => i.group == g).toList();
}

/// Backend'in İngilizce enum adlarını seçili dile çevirir.
extension WardrobeLabels on AppLocalizations {
  String groupLabel(ItemGroup g) => switch (g) {
    ItemGroup.upper => upper,
    ItemGroup.lower => lower,
    ItemGroup.dress => filterDress,
    ItemGroup.shoes => shoes,
    ItemGroup.accessory => filterAccessory,
    ItemGroup.jewelry => filterJewelry,
  };

  String categoryLabel(String c) => switch (c) {
    'TShirt' => catTShirt,
    'Shirt' => catShirt,
    'Sweater' => catSweater,
    'Hoodie' => catHoodie,
    'Cardigan' => catCardigan,
    'Jacket' => catJacket,
    'Coat' => catCoat,
    'Blazer' => catBlazer,
    'Jeans' => catJeans,
    'Pants' => catPants,
    'Shorts' => catShorts,
    'Skirt' => catSkirt,
    'Dress' => catDress,
    'Sweatpants' => catSweatpants,
    'Sneakers' => catSneakers,
    'Boots' => catBoots,
    'Heels' => catHeels,
    'Sandals' => catSandals,
    'Hat' => catHat,
    'Bag' => catBag,
    'Necklace' => catNecklace,
    'Earrings' => catEarrings,
    'Ring' => catRing,
    'Bracelet' => catBracelet,
    'Watch' => catWatch,
    'Brooch' => catBrooch,
    _ => c,
  };

  String colorLabel(String c) => switch (c) {
    'Black' => colorBlack,
    'White' => colorWhite,
    'Gray' => colorGray,
    'Red' => colorRed,
    'Burgundy' => colorBurgundy,
    'Orange' => colorOrange,
    'Yellow' => colorYellow,
    'Green' => colorGreen,
    'Khaki' => colorKhaki,
    'Blue' => colorBlue,
    'Navy' => colorNavy,
    'Turquoise' => colorTurquoise,
    'Purple' => colorPurple,
    'Pink' => colorPink,
    'Brown' => colorBrown,
    'Beige' => colorBeige,
    'Cream' => colorCream,
    _ => c,
  };

  String seasonLabel(String s) => switch (s) {
    'Summer' => seasonSummer,
    'Winter' => seasonWinter,
    'MidSeason' => seasonMid,
    'AllSeason' => seasonAll,
    _ => s,
  };

  String formalityLabel(String f) => switch (f) {
    'Loungewear' => formalityHome,
    'Casual' => formalityCasual,
    'SmartCasual' => formalitySmart,
    'Business' => formalityBusiness,
    'Formal' => formalityFormal,
    _ => f,
  };

  String styleLabel(String s) => switch (s) {
    'Casual' => formalityCasual,
    'Sporty' => styleSporty,
    'Classic' => styleClassic,
    'Streetwear' => styleStreet,
    'Minimal' => styleMinimal,
    'Bohemian' => styleBohemian,
    'Surprise' => styleSurprise,
    _ => s,
  };

  /// "Siyah tişört"
  String itemName(WardrobeItem i) =>
      '${colorLabel(i.color)} ${categoryLabel(i.category).toLowerCase()}';

  /// "Lacivert kazak, mavi kot pantolon, bej mont"
  String itemNames(List<WardrobeItem> items) {
    final text = items.map((i) => itemName(i).toLowerCase()).join(', ');
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  /// Backend yorumlarının içinde geçen enum adlarını ("Navy ve Red") çevirir.
  String reasonText(String reason) =>
      reason.replaceAllMapped(RegExp(r'\b[A-Z][a-z]+\b'), (m) {
        final word = m[0]!;
        final color = colorLabel(word);
        return color != word ? color : styleLabel(word);
      });
}
