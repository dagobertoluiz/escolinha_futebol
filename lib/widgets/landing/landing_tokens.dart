import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Ajustes rápidos do cabeçalho (equivalente às variáveis `:root` do CSS).
class LandingHeroConfig {
  /// Tempo de exibição de cada foto de fundo (`--slide-dur`).
  static const Duration slideDuration = Duration(seconds: 6);

  /// Desfoque das fotos de fundo (`--blur`).
  /// Use `8.0` para proteger rostos ao usar fotos reais (LGPD, art. 14).
  static const double blurSigma = 0.0;

  /// Força do filtro verde sobre as fotos (`--overlay`, de 0.2 a 0.9).
  static const double greenOverlayOpacity = 0.28;

  /// Fotos de fundo do cabeçalho (`.p1` a `.p4`).
  /// Aceita `.svg`, `.jpg`, `.jpeg`, `.png` ou `.webp` dentro de `assets/images/hero/`.
  static const List<String> backgroundImages = [
    'assets/images/hero/treino-cones.svg',
    'assets/images/hero/treino-chute.svg',
    'assets/images/hero/time-reunido.svg',
    'assets/images/hero/passes-dupla.svg',
  ];

  static Duration get totalDuration =>
      Duration(milliseconds: slideDuration.inMilliseconds * backgroundImages.length);
}

/// Paleta e tipografia (Space Grotesk + Inter) da página inicial.
class LandingTokens {
  static const Color verdeEscuroHero = Color(0xFF0F2E1A);
  static const Color textoClaro = Color(0xFFF3F8EC);
  static const Color textoSuaveHero = Color(0xFFCFE0C4);
  static const Color textoPilulaHero = Color(0xFFE4EEDB);
  static const Color textoEscuro = Color(0xFF10261A);
  static const Color verdeLimao = Color(0xFFC6F36B);
  static const Color amareloBotao = Color(0xFFFFC95C);
  static const Color amareloEyebrow = Color(0xFF5A3D00);
  static const Color amareloTexto = Color(0xFF3B2A05);
  static const Color eyebrowVerde = Color(0xFF3F6B4A);
  static const Color numeroRateio = Color(0xFF3F8A2E);
  static const Color tracoHorario = Color(0xFF6F8F78);
  static const Color textoCardSec = Color(0xFF3F5A47);
  static const Color textoRodape = Color(0xFF2F4A37);

  static TextStyle display({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}
