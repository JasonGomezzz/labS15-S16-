import 'package:flutter/material.dart';

/// Sistema de diseño de la app: una identidad propia de "cuaderno de
/// publicaciones" (papel neutro, tinta oscura, un solo verde como acento),
/// en vez de los valores por defecto de Material 3 (`ColorScheme.fromSeed`
/// con morado/índigo, tarjetas redondeadas con sombra y un solo radio para
/// todo). Todas las pantallas usan estos tokens en lugar de colores o
/// tamaños sueltos.
class AppColors {
  AppColors._();

  /// Fondo general: papel neutro, ni blanco puro ni crema cálido.
  static const Color paper = Color(0xFFF3F3EF);

  /// Superficies elevadas (tarjetas, hojas, diálogos).
  static const Color surface = Color(0xFFFFFFFF);

  /// Líneas finas entre elementos, en vez de sombras.
  static const Color hairline = Color(0xFFE2E0D9);

  /// Texto principal: tinta casi negra, no negro puro.
  static const Color ink = Color(0xFF221F1A);

  /// Texto secundario / metadatos.
  static const Color inkMuted = Color(0xFF6B6459);

  /// Texto terciario / placeholders.
  static const Color inkFaint = Color(0xFF9B948A);

  /// Acento único: verde pino. Se usa con moderación (FAB, enlaces,
  /// estados activos), nunca como color de fondo general.
  static const Color accent = Color(0xFF2F6D52);
  static const Color accentSoft = Color(0xFFE2EDE7);

  /// Acción destructiva: rojo ladrillo apagado, no un rojo saturado.
  static const Color danger = Color(0xFF9B3A32);
  static const Color dangerSoft = Color(0xFFF3E4E2);

  /// Paleta rotativa para el monograma de autor (10 usuarios de prueba de
  /// la API): cada usuario se distingue por color, no solo por número.
  static const List<Color> autores = [
    Color(0xFF2F6D52), // pino
    Color(0xFF4A5D8C), // pizarra azul
    Color(0xFF8C5A3B), // tierra
    Color(0xFF6E5490), // ciruela
    Color(0xFF8A7230), // ocre
    Color(0xFF39748C), // teal
  ];

  static Color autor(int usuarioId) =>
      autores[(usuarioId - 1).abs() % autores.length];
}

class AppText {
  AppText._();

  static const String _font = '.SF Pro Text'; // cae al tipo del sistema

  static const TextStyle display = TextStyle(
    fontFamily: _font,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    height: 1.1,
    color: AppColors.ink,
  );

  static const TextStyle sectionLabel = TextStyle(
    fontFamily: _font,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.inkMuted,
  );

  static const TextStyle itemTitle = TextStyle(
    fontFamily: _font,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: _font,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.inkMuted,
  );

  static const TextStyle meta = TextStyle(
    fontFamily: _font,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.inkMuted,
  );

  static const TextStyle button = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
  );
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: '.SF Pro Text',
    scaffoldBackgroundColor: AppColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.light,
      primary: AppColors.accent,
      surface: AppColors.surface,
      error: AppColors.danger,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.accent,
      selectionHandleColor: AppColors.accent,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.hairline,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      isDense: true,
      contentPadding: EdgeInsets.zero,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      hintStyle: const TextStyle(color: AppColors.inkFaint, fontSize: 16),
      errorStyle: const TextStyle(
        color: AppColors.danger,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.ink,
        textStyle: AppText.button,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.4),
        textStyle: AppText.button,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      extendedTextStyle: TextStyle(
        fontFamily: '.SF Pro Text',
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titleTextStyle: AppText.itemTitle,
      contentTextStyle: AppText.body,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: const TextStyle(
        fontFamily: '.SF Pro Text',
        color: Colors.white,
        fontSize: 14,
      ),
      actionTextColor: const Color(0xFF8FD6B4),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
