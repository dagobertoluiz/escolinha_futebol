import 'package:flutter/material.dart';

class AppTheme {
  // Nova paleta refinada — Escolinha Futebol Educativo (Flor do Ananin)
  static const Color verdeSidebar = Color(0xFF173404);
  static const Color verdeEscuro = Color(0xFF27500A);
  static const Color verdePrincipal = Color(0xFF3B6D11);
  static const Color verdeBarra = Color(0xFF97C459);
  static const Color verdeClaro = Color(0xFFEAF3DE);
  static const Color amarelo = Color(0xFFFAC775);
  static const Color amareloTexto = Color(0xFF412402);
  static const Color amareloClaro = Color(0xFFFFF8E6);
  static const Color azulMarinho = Color(0xFF185FA5);
  static const Color azulClaro = Color(0xFFE3F2FD);
  static const Color dourado = Color(0xFFBA7517);
  static const Color vermelhoAlerta = Color(0xFFC62828);
  static const Color laranjaAlerta = Color(0xFFE65100);
  static const Color fundo = Color(0xFFF5F6F3);
  static const Color borda = Color(0x14000000);
  static const Color textoSec = Color(0xFF6B6B66);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: verdeEscuro,
      primary: verdePrincipal,
      secondary: azulMarinho,
      tertiary: amarelo,
      surface: Colors.white,
      error: vermelhoAlerta,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: fundo,
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.dragged) ||
                  states.contains(WidgetState.hovered)
              ? const Color(0xFF6E6E6E)
              : const Color(0xFF9E9E9E),
        ),
        trackColor: WidgetStateProperty.all(const Color(0xFFF1F1F1)),
        trackBorderColor: WidgetStateProperty.all(const Color(0xFFE0E0E0)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: verdeEscuro,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borda),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: verdePrincipal,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: verdePrincipal, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: verdePrincipal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: verdePrincipal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
