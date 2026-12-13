import 'package:flutter/material.dart';

/// Luvia'nın renkleri, ölçüleri ve bileşen stilleri.
/// Zemin nötr kalır: ekrandaki asıl renk kıyafet fotoğraflarından gelir.
class LuviaTheme {
  // Metin
  static const Color ink = Color(0xFF231D2B);
  static const Color inkSoft = Color(0xFF6A6273);

  // Logodaki lilanın okunabilir koyu tonu; sadece ana eylemlerde kullanılır
  static const Color primary = Color(0xFF66489A);
  static const Color primarySoft = Color(0xFFE9E2F4);
  static const Color danger = Color(0xFFB0344A);

  // Yüzeyler
  static const Color canvas = Color(0xFFF7F6F9);
  static const Color surface = Colors.white;
  static const Color tile = Color(0xFFECE9F0); // fotoğrafların arkası
  static const Color line = Color(0xFFE3DFE8);
  static const Color rose = Color(0xFFFBE6ED); // logodaki pembenin açığı

  static const double gutter = 20;
  static const double radius = 14;

  static const TextStyle title = TextStyle(
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: ink,
  );
  static const TextStyle section = TextStyle(
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: ink,
  );
  static const TextStyle body = TextStyle(
    fontSize: 15,
    height: 1.45,
    color: ink,
  );
  static const TextStyle secondary = TextStyle(
    fontSize: 14,
    height: 1.4,
    color: inkSoft,
  );
  static const TextStyle label = TextStyle(
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: ink,
  );

  static ThemeData get theme {
    final scheme = ColorScheme.fromSeed(seedColor: primary, surface: surface)
        .copyWith(
          primary: primary,
          onPrimary: Colors.white,
          onSurface: ink,
          onSurfaceVariant: inkSoft,
          outline: line,
          outlineVariant: line,
          error: danger,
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
      fontFamily: 'Figtree',
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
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
          foregroundColor: ink,
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: const BorderSide(color: line),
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
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 3,
        highlightElevation: 1,
        shape: shape,
        extendedTextStyle: buttonText,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: _inputBorder(line),
        enabledBorder: _inputBorder(line),
        focusedBorder: _inputBorder(primary, 1.5),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: line,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: section.copyWith(fontFamily: 'Figtree', fontSize: 19),
        contentTextStyle: secondary.copyWith(
          fontFamily: 'Figtree',
          fontSize: 15,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: const TextStyle(
          fontFamily: 'Figtree',
          fontSize: 14,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 64,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 26,
            color: s.contains(WidgetState.selected) ? primary : inkSoft,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((s) {
          final selected = s.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Figtree',
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? primary : inkSoft,
          );
        }),
      ),
      listTileTheme: const ListTileThemeData(horizontalTitleGap: 12),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? primary
              : const Color(0xFFCBC5D3),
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
