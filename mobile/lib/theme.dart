import 'package:flutter/material.dart';

/// Açık ve koyu temanın renkleri ile metin stilleri. Kullanımı: `context.lv.ink`.
/// Zemin nötr kalır: ekrandaki asıl renk kıyafet fotoğraflarından gelir.
@immutable
class LuviaPalette extends ThemeExtension<LuviaPalette> {
  /// Ana metin ve seçili hap.
  final Color ink;

  /// ink dolgunun üstündeki metin.
  final Color onInk;

  /// İkincil metin.
  final Color inkSoft;

  /// Logodaki lila; sadece ana eylemlerde.
  final Color primary;
  final Color onPrimary;

  /// Yumuşak lila dolgu.
  final Color primarySoft;
  final Color danger;

  /// Ekran zemini.
  final Color canvas;

  /// Kart, panel ve menü.
  final Color surface;

  /// Geniş ekranda uygulamanın iki yanı.
  final Color backdrop;

  /// Fotoğrafların arkası. Koyu temada da açık kalır, siyah kıyafet kaybolmasın.
  final Color tile;

  /// tile üstündeki metin ve ikon.
  final Color onTile;

  /// Çizgi ve çerçeve.
  final Color line;

  /// Logodaki pembenin zemini.
  final Color rose;
  final Color switchOff;

  const LuviaPalette({
    required this.ink,
    required this.onInk,
    required this.inkSoft,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.danger,
    required this.canvas,
    required this.surface,
    required this.backdrop,
    required this.tile,
    required this.onTile,
    required this.line,
    required this.rose,
    required this.switchOff,
  });

  static const light = LuviaPalette(
    ink: Color(0xFF231D2B),
    onInk: Color(0xFFFFFFFF),
    inkSoft: Color(0xFF6A6273),
    primary: Color(0xFF66489A),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFE9E2F4),
    danger: Color(0xFFB0344A),
    canvas: Color(0xFFF7F6F9),
    surface: Color(0xFFFFFFFF),
    backdrop: Color(0xFFECE9F0),
    tile: Color(0xFFECE9F0),
    onTile: Color(0xFF6A6273),
    line: Color(0xFFE3DFE8),
    rose: Color(0xFFFBE6ED),
    switchOff: Color(0xFFCBC5D3),
  );

  static const dark = LuviaPalette(
    ink: Color(0xFFF1EDF5),
    onInk: Color(0xFF1B1721),
    inkSoft: Color(0xFFABA3B7),
    primary: Color(0xFFBCA1EA),
    onPrimary: Color(0xFF24173D),
    primarySoft: Color(0xFF372B4F),
    danger: Color(0xFFF2909F),
    canvas: Color(0xFF15121A),
    surface: Color(0xFF201C27),
    backdrop: Color(0xFF0D0B11),
    tile: Color(0xFFB9B0C4),
    onTile: Color(0xFF433B4E),
    line: Color(0xFF37313F),
    rose: Color(0xFF3D2833),
    switchOff: Color(0xFF4A4354),
  );

  TextStyle get title => TextStyle(
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: ink,
  );
  TextStyle get section => TextStyle(
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: ink,
  );
  TextStyle get body => TextStyle(fontSize: 15, height: 1.45, color: ink);
  TextStyle get secondary =>
      TextStyle(fontSize: 14, height: 1.4, color: inkSoft);
  TextStyle get label => TextStyle(
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: ink,
  );

  // Renkler sadece light ve dark'ta tanımlanır
  @override
  LuviaPalette copyWith() => this;

  @override
  LuviaPalette lerp(LuviaPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return LuviaPalette(
      ink: mix(ink, other.ink),
      onInk: mix(onInk, other.onInk),
      inkSoft: mix(inkSoft, other.inkSoft),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primarySoft: mix(primarySoft, other.primarySoft),
      danger: mix(danger, other.danger),
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      backdrop: mix(backdrop, other.backdrop),
      tile: mix(tile, other.tile),
      onTile: mix(onTile, other.onTile),
      line: mix(line, other.line),
      rose: mix(rose, other.rose),
      switchOff: mix(switchOff, other.switchOff),
    );
  }
}

extension LuviaPaletteContext on BuildContext {
  LuviaPalette get lv => Theme.of(this).extension<LuviaPalette>()!;
}

/// Ölçüler ve bileşen stilleri.
class LuviaTheme {
  static const double gutter = 20;
  static const double radius = 14;

  static final ThemeData light = _build(LuviaPalette.light, Brightness.light);
  static final ThemeData dark = _build(LuviaPalette.dark, Brightness.dark);

  static ThemeData _build(LuviaPalette c, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: LuviaPalette.light.primary,
          brightness: brightness,
        ).copyWith(
          surface: c.surface,
          primary: c.primary,
          onPrimary: c.onPrimary,
          onSurface: c.ink,
          onSurfaceVariant: c.inkSoft,
          outline: c.line,
          outlineVariant: c.line,
          error: c.danger,
        );
    // Butonlar da seçenek hapları gibi tam yuvarlak
    const shape = StadiumBorder();
    const buttonText = TextStyle(
      fontFamily: 'Figtree',
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      extensions: [c],
      fontFamily: 'Figtree',
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: BorderSide(color: c.line),
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: buttonText,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        elevation: 3,
        highlightElevation: 1,
        shape: shape,
        extendedTextStyle: buttonText,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: _inputBorder(c.line),
        enabledBorder: _inputBorder(c.line),
        focusedBorder: _inputBorder(c.primary, 1.5),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.line,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: c.section.copyWith(fontFamily: 'Figtree', fontSize: 19),
        contentTextStyle: c.secondary.copyWith(
          fontFamily: 'Figtree',
          fontSize: 15,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.ink,
        contentTextStyle: TextStyle(
          fontFamily: 'Figtree',
          fontSize: 14,
          color: c.onInk,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 64,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 26,
            color: s.contains(WidgetState.selected) ? c.primary : c.inkSoft,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((s) {
          final selected = s.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Figtree',
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? c.primary : c.inkSoft,
          );
        }),
      ),
      listTileTheme: const ListTileThemeData(horizontalTitleGap: 12),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onPrimary : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.switchOff,
        ),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: color, width: width),
      );
}
