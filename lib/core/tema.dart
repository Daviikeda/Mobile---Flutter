import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta do Zorba's: tons de brasa, mostarda e creme.
class Cores {
  static const fundo = Color(0xFFFFF8F0); // creme
  static const superficie = Colors.white;
  static const brasa = Color(0xFFB23A1E); // cor principal
  static const brasaEscura = Color(0xFF7A2412);
  static const mostarda = Color(0xFFF2A93B); // destaque / estrelas
  static const carvao = Color(0xFF2A1A12); // textos
  static const textoSuave = Color(0xFF7A6A60);
  static const borda = Color(0xFFEADFD3);
  static const suave = Color(0xFFF6E9DC); // fundos de ícones e chips
  static const coracao = Color(0xFFD7263D);
}

class TemaZorbas {
  static ThemeData get claro {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Cores.brasa,
        primary: Cores.brasa,
        secondary: Cores.mostarda,
        surface: Cores.fundo,
        error: const Color(0xFFC62828),
      ),
      scaffoldBackgroundColor: Cores.fundo,
    );

    final texto = GoogleFonts.poppinsTextTheme(base.textTheme).apply(
      bodyColor: Cores.carvao,
      displayColor: Cores.carvao,
    );

    final bordaCampo = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Cores.borda),
    );

    return base.copyWith(
      textTheme: texto,
      appBarTheme: AppBarTheme(
        backgroundColor: Cores.fundo,
        foregroundColor: Cores.carvao,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: texto.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Cores.superficie,
        hintStyle: const TextStyle(color: Cores.textoSuave),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: bordaCampo,
        enabledBorder: bordaCampo,
        focusedBorder: bordaCampo.copyWith(
          borderSide: const BorderSide(color: Cores.brasa, width: 1.6),
        ),
        errorBorder: bordaCampo.copyWith(
          borderSide: BorderSide(color: base.colorScheme.error),
        ),
        focusedErrorBorder: bordaCampo.copyWith(
          borderSide: BorderSide(color: base.colorScheme.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Cores.brasa,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: texto.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Cores.brasa,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: Cores.brasa),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: texto.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Cores.brasa,
          textStyle: texto.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: Cores.superficie,
        selectedColor: Cores.brasa,
        side: const BorderSide(color: Cores.borda),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        labelStyle: texto.labelLarge,
        secondaryLabelStyle: texto.labelLarge?.copyWith(color: Colors.white),
        checkmarkColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Cores.superficie,
        indicatorColor: Cores.suave,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => texto.labelMedium?.copyWith(
            fontWeight: estados.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Cores.carvao,
      ),
    );
  }
}
