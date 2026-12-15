import 'package:flutter/material.dart';

/// Faixas de Jiu-Jitsu (sistema IBJJF): infantis (4 a 15 anos) e adultas.
///
/// `corBase` é a cor principal da faixa e `corListra`, quando houver,
/// a listra central (ex.: cinza e branca).
enum Faixa {
  branca('branca', 'Branca', Color(0xFFF5F5F5), null, infantil: false),
  // Infantis
  cinzaBranca('cinza_branca', 'Cinza e Branca', Color(0xFF9E9E9E), Color(0xFFFFFFFF)),
  cinza('cinza', 'Cinza', Color(0xFF9E9E9E), null),
  cinzaPreta('cinza_preta', 'Cinza e Preta', Color(0xFF9E9E9E), Color(0xFF111111)),
  amarelaBranca('amarela_branca', 'Amarela e Branca', Color(0xFFF2C200), Color(0xFFFFFFFF)),
  amarela('amarela', 'Amarela', Color(0xFFF2C200), null),
  amarelaPreta('amarela_preta', 'Amarela e Preta', Color(0xFFF2C200), Color(0xFF111111)),
  laranjaBranca('laranja_branca', 'Laranja e Branca', Color(0xFFEF6C00), Color(0xFFFFFFFF)),
  laranja('laranja', 'Laranja', Color(0xFFEF6C00), null),
  laranjaPreta('laranja_preta', 'Laranja e Preta', Color(0xFFEF6C00), Color(0xFF111111)),
  verdeBranca('verde_branca', 'Verde e Branca', Color(0xFF2E7D32), Color(0xFFFFFFFF)),
  verde('verde', 'Verde', Color(0xFF2E7D32), null),
  verdePreta('verde_preta', 'Verde e Preta', Color(0xFF2E7D32), Color(0xFF111111)),
  // Adultas
  azul('azul', 'Azul', Color(0xFF1565C0), null, infantil: false),
  roxa('roxa', 'Roxa', Color(0xFF6A1B9A), null, infantil: false),
  marrom('marrom', 'Marrom', Color(0xFF5D4037), null, infantil: false),
  preta('preta', 'Preta', Color(0xFF111111), null, infantil: false);

  const Faixa(
    this.codigo,
    this.label,
    this.corBase,
    this.corListra, {
    this.infantil = true,
  });

  final String codigo;
  final String label;
  final Color corBase;
  final Color? corListra;
  final bool infantil;

  /// Número máximo de graus (listras na ponteira) por faixa.
  static const int maxGraus = 4;

  static Faixa fromCodigo(String? value) {
    return Faixa.values.firstWhere(
      (f) => f.codigo == value,
      orElse: () => Faixa.branca,
    );
  }

  /// Faixas que fazem sentido para a idade do aluno.
  static List<Faixa> paraIdade(int idade) {
    if (idade < 16) {
      return Faixa.values.where((f) => f.infantil || f == Faixa.branca).toList();
    }
    return Faixa.values.where((f) => !f.infantil).toList();
  }

  /// Próxima faixa na sequência. A branca leva à cinza e branca (criança)
  /// ou à azul (adulto); a verde e preta leva à azul; a preta não avança.
  Faixa proxima({required bool crianca}) {
    if (this == Faixa.branca) {
      return crianca ? Faixa.cinzaBranca : Faixa.azul;
    }
    if (this == Faixa.verdePreta) return Faixa.azul;
    if (this == Faixa.preta) return Faixa.preta;
    return Faixa.values[index + 1];
  }

  /// Texto curto para exibição: "Azul · 2 graus".
  static String descrever(Faixa faixa, int graus) {
    if (graus <= 0) return faixa.label;
    return '${faixa.label} · $graus ${graus == 1 ? 'grau' : 'graus'}';
  }
}
