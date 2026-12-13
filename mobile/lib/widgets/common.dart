import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/wardrobe_item.dart';
import '../theme.dart';
import '../utils/luvia_icons.dart';
import '../utils/wardrobe_labels.dart';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Kıyafet görseli. Arka planı silinmiş olduğu için kırpılmadan gösterilir.
class ItemImage extends StatelessWidget {
  final WardrobeItem item;
  final int cacheWidth;

  const ItemImage(this.item, {super.key, this.cacheWidth = 400});

  /// Testlerde ağ yerine yerel görsel kullanabilmek için.
  @visibleForTesting
  static ImageProvider Function(String url)? testProvider;

  @override
  Widget build(BuildContext context) {
    final url = item.processedImageUrl;
    final fallback = Center(
      child: Icon(
        item.group?.icon ?? LuviaIcons.hanger,
        size: 28,
        color: LuviaTheme.inkSoft,
      ),
    );

    Widget image;
    if (url == null) {
      image = fallback;
    } else if (testProvider != null) {
      image = Image(image: testProvider!(url), fit: BoxFit.contain);
    } else {
      image = CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        memCacheWidth: cacheWidth,
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (_, _) => const SizedBox.expand(),
        errorWidget: (_, _, _) => fallback,
      );
    }
    return Semantics(
      label: AppLocalizations.of(context)!.itemName(item),
      image: true,
      child: image,
    );
  }
}

/// Düz zemin üzerinde kıyafet görseli.
class ItemTile extends StatelessWidget {
  final WardrobeItem item;
  final double padding;
  final int cacheWidth;

  const ItemTile(
    this.item, {
    super.key,
    this.padding = 8,
    this.cacheWidth = 400,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LuviaTheme.tile,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: SizedBox.expand(child: ItemImage(item, cacheWidth: cacheWidth)),
      ),
    );
  }
}

/// Tek seçimli hap. Seçili olan koyu dolguyla ayrılır.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color? swatch;
  final IconData? icon;

  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.swatch,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final foreground = selected
        ? Colors.white
        : (enabled ? LuviaTheme.ink : LuviaTheme.inkSoft);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected ? LuviaTheme.ink : LuviaTheme.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? LuviaTheme.ink : LuviaTheme.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 42),
            child: Padding(
              padding: EdgeInsets.only(
                left: swatch == null && icon == null ? 16 : 12,
                right: 16,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (swatch != null) ...[
                    ColorDot(swatch!),
                    const SizedBox(width: 8),
                  ],
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: foreground),
                    const SizedBox(width: 7),
                  ],
                  Text(
                    label,
                    style: LuviaTheme.label.copyWith(
                      fontSize: 14,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ekran kenarına kadar yatay kayan hap satırı.
class PillRow extends StatelessWidget {
  final List<Widget> children;
  const PillRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: LuviaTheme.gutter),
      child: Row(spacing: 8, children: children),
    );
  }
}

class ColorDot extends StatelessWidget {
  final Color color;
  final double size;
  const ColorDot(this.color, {super.key, this.size = 16});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.black.withValues(alpha: 0.15)),
    ),
  );
}

/// Çerçeveli beyaz alan.
class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = LuviaTheme.surface,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
      border: color == LuviaTheme.surface
          ? Border.all(color: LuviaTheme.line)
          : null,
    ),
    child: child,
  );
}

/// Boş ve hata durumları.
class StateMessage extends StatelessWidget {
  final String? title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final Key? actionKey;
  final VoidCallback? onAction;

  const StateMessage({
    super.key,
    this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.actionKey,
    this.onAction,
  });

  /// Yüklenemeyen veri için: açıklama ve tekrar dene.
  factory StateMessage.error(BuildContext context, VoidCallback onRetry) {
    final t = AppLocalizations.of(context)!;
    return StateMessage(
      message: t.errGeneric,
      actionLabel: t.tryAgain,
      onAction: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Text(
                title!,
                textAlign: TextAlign.center,
                style: LuviaTheme.section.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: LuviaTheme.secondary.copyWith(fontSize: 15),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 20),
              if (title != null)
                FilledButton.icon(
                  key: actionKey,
                  onPressed: onAction,
                  icon: actionIcon == null ? null : Icon(actionIcon, size: 22),
                  label: Text(actionLabel!),
                )
              else
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// İşlem sürerken içinde yükleniyor göstergesi olan ana buton.
class BusyButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  const BusyButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        disabledBackgroundColor: busy ? LuviaTheme.primary : null,
      ),
      child: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
    );
  }
}
