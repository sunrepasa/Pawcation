import 'package:flutter/material.dart';

import 'neumorphic.dart';

/// Tema Pawcation bergaya neumorphism dengan warna dominan coklat.
ThemeData buildPawcationTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? NeuPalette.dark : NeuPalette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: brightness,
  ).copyWith(
    primary: p.accent,
    onPrimary: p.onAccent,
    secondary: p.info,
    surface: p.base,
    onSurface: p.text,
    onSurfaceVariant: p.textMuted,
    error: p.danger,
    outline: p.textMuted,
  );

  final base = ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    useMaterial3: true,
  );

  final inputRadius = 16.0;
  return base.copyWith(
    extensions: [p],
    scaffoldBackgroundColor: p.base,
    canvasColor: p.base,
    textTheme: base.textTheme.apply(bodyColor: p.text, displayColor: p.text),
    iconTheme: IconThemeData(color: p.accent),
    appBarTheme: AppBarTheme(
      backgroundColor: p.base,
      foregroundColor: p.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        color: p.text,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      labelStyle: TextStyle(color: p.textMuted),
      floatingLabelStyle: TextStyle(color: p.accent),
      hintStyle: TextStyle(color: p.textMuted.withValues(alpha: 0.7)),
      helperStyle: TextStyle(color: p.textMuted),
      errorStyle: TextStyle(color: p.danger),
      border: NeuInputBorder(palette: p, radius: inputRadius),
      enabledBorder: NeuInputBorder(palette: p, radius: inputRadius),
      disabledBorder: NeuInputBorder(palette: p, radius: inputRadius),
      focusedBorder:
          NeuInputBorder(palette: p, radius: inputRadius, outline: p.accent),
      errorBorder:
          NeuInputBorder(palette: p, radius: inputRadius, outline: p.danger),
      focusedErrorBorder:
          NeuInputBorder(palette: p, radius: inputRadius, outline: p.danger),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.base,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        color: p.text,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: base.textTheme.bodyMedium?.copyWith(
        color: p.text,
        fontSize: 15,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.text,
      contentTextStyle: TextStyle(color: p.base),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.onAccent : p.textMuted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.accent : p.insetFill,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: p.accent),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: p.base,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: p.accent,
      headerForegroundColor: p.onAccent,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: p.base,
    ),
    popupMenuTheme: PopupMenuThemeData(color: p.base),
    dividerTheme: DividerThemeData(color: p.shade.withValues(alpha: 0.6)),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    listTileTheme: ListTileThemeData(
      textColor: p.text,
      iconColor: p.accent,
    ),
  );
}

/// Logo lengkap Pawcation (latar transparan).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 160});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

/// Lambang Pawcation tanpa tulisan, di dalam lingkaran timbul.
class BrandEmblem extends StatelessWidget {
  const BrandEmblem({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: neuRaised(context.neu, circle: true, depth: 3),
      child: Image.asset('assets/images/logo_emblem.png', fit: BoxFit.contain),
    );
  }
}
