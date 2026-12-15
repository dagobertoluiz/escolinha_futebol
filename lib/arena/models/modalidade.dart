import 'package:flutter/material.dart';

/// As duas modalidades do Prof. Fábio Peixoto.
enum Modalidade {
  jiuJitsu('jiu_jitsu', 'Jiu-Jitsu', Icons.sports_martial_arts, Color(0xFF14294A)),
  funcional('funcional', 'Funcional', Icons.fitness_center, Color(0xFF1F6B33));

  const Modalidade(this.codigo, this.label, this.icone, this.cor);

  final String codigo;
  final String label;
  final IconData icone;
  final Color cor;

  static Modalidade fromCodigo(String? value) {
    return Modalidade.values.firstWhere(
      (m) => m.codigo == value,
      orElse: () => Modalidade.jiuJitsu,
    );
  }
}

/// Plano de pagamento do aluno.
enum PlanoArena {
  jiuJitsu('jiu_jitsu', 'Jiu-Jitsu'),
  funcional('funcional', 'Funcional'),
  combo('combo', 'Combo (Jiu-Jitsu + Funcional)'),
  isento('isento', 'Isento / Bolsista');

  const PlanoArena(this.codigo, this.label);

  final String codigo;
  final String label;

  static PlanoArena fromCodigo(String? value) {
    return PlanoArena.values.firstWhere(
      (p) => p.codigo == value,
      orElse: () => PlanoArena.jiuJitsu,
    );
  }

  /// Sugere o plano a partir das modalidades marcadas no cadastro.
  static PlanoArena sugerir(Set<Modalidade> modalidades) {
    if (modalidades.length >= 2) return PlanoArena.combo;
    if (modalidades.contains(Modalidade.funcional)) return PlanoArena.funcional;
    return PlanoArena.jiuJitsu;
  }
}
