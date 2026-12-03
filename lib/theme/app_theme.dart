import 'package:flutter/material.dart';

class AppTheme {
  // Paleta oficial inspirada nos documentos do Projeto Futebol Educativo - Flor do Ananin
  static const Color verdeEscuro = Color(0xFF146C2E);
  static const Color verdePrincipal = Color(0xFF1B873F);
  static const Color verdeClaro = Color(0xFFE8F5E9);
  static const Color amarelo = Color(0xFFF6C90E);
  static const Color amareloClaro = Color(0xFFFFF8DC);
  static const Color azulMarinho = Color(0xFF0F4C75);
  static const Color azulClaro = Color(0xFFE3F2FD);
  static const Color vermelhoAlerta = Color(0xFFC62828);
  static const Color laranjaAlerta = Color(0xFFE65100);
  static const Color fundo = Color(0xFFF5F8F6);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: verdePrincipal,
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
      appBarTheme: const AppBarTheme(
        backgroundColor: verdeEscuro,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1.5,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade200),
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
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
