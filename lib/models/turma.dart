import 'package:flutter/material.dart';

enum Turma {
  sub7('sub7', 'Sub-7', 'Até 7 anos', Color(0xFF2E7D32)),
  sub11('sub11', 'Sub-11', '8 a 11 anos', Color(0xFF0F4C75)),
  sub14('sub14', 'Sub-14', '12 a 14 anos', Color(0xFFD97706));

  const Turma(this.codigo, this.label, this.faixaEtaria, this.cor);

  final String codigo;
  final String label;
  final String faixaEtaria;
  final Color cor;

  static Turma fromCodigo(String? value) {
    return Turma.values.firstWhere(
      (t) => t.codigo == value,
      orElse: () => Turma.sub7,
    );
  }

  static Turma sugerirPorIdade(int idade) {
    if (idade <= 7) return Turma.sub7;
    if (idade <= 11) return Turma.sub11;
    return Turma.sub14;
  }
}
