import 'package:flutter/material.dart';
import 'turma.dart';

enum StatusPresenca {
  presente('P', 'Presente', Color(0xFF1B873F)),
  falta('F', 'Falta', Color(0xFFC62828)),
  justificada('J', 'Justificada', Color(0xFFE65100));

  const StatusPresenca(this.sigla, this.label, this.cor);

  final String sigla;
  final String label;
  final Color cor;

  static StatusPresenca fromSigla(String? sigla) {
    return StatusPresenca.values.firstWhere(
      (s) => s.sigla == sigla,
      orElse: () => StatusPresenca.presente,
    );
  }
}

class Encontro {
  final String id;
  final DateTime data;
  final Turma turma;
  final String monitores;
  final String temaPedagogico;
  final String observacoesGerais;

  const Encontro({
    required this.id,
    required this.data,
    required this.turma,
    this.monitores = '',
    this.temaPedagogico = '',
    this.observacoesGerais = '',
  });

  Encontro copyWith({
    String? id,
    DateTime? data,
    Turma? turma,
    String? monitores,
    String? temaPedagogico,
    String? observacoesGerais,
  }) {
    return Encontro(
      id: id ?? this.id,
      data: data ?? this.data,
      turma: turma ?? this.turma,
      monitores: monitores ?? this.monitores,
      temaPedagogico: temaPedagogico ?? this.temaPedagogico,
      observacoesGerais: observacoesGerais ?? this.observacoesGerais,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'data': data.toIso8601String(),
      'turma': turma.codigo,
      'monitores': monitores,
      'tema_pedagogico': temaPedagogico,
      'observacoes_gerais': observacoesGerais,
    };
  }

  factory Encontro.fromMap(Map<String, dynamic> map) {
    return Encontro(
      id: map['id'] as String,
      data: DateTime.tryParse(map['data'] as String? ?? '') ?? DateTime.now(),
      turma: Turma.fromCodigo(map['turma'] as String?),
      monitores: (map['monitores'] as String?) ?? '',
      temaPedagogico: (map['tema_pedagogico'] as String?) ?? '',
      observacoesGerais: (map['observacoes_gerais'] as String?) ?? '',
    );
  }
}

class RegistroFrequencia {
  final String id; // '$encontroId::$alunoId'
  final String encontroId;
  final String alunoId;
  final StatusPresenca status;
  final int cartoesVerdes;
  final String observacao;
  final String? horaEntrada; // ISO-8601
  final String? horaSaida; // ISO-8601

  const RegistroFrequencia({
    required this.id,
    required this.encontroId,
    required this.alunoId,
    this.status = StatusPresenca.presente,
    this.cartoesVerdes = 0,
    this.observacao = '',
    this.horaEntrada,
    this.horaSaida,
  });

  static String? formatarHora(String? iso) {
    if (iso == null || iso.trim().isEmpty) return null;
    final dt = DateTime.tryParse(iso);
    if (dt == null) return null;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String? get horaEntradaFormatada => formatarHora(horaEntrada);
  String? get horaSaidaFormatada => formatarHora(horaSaida);

  RegistroFrequencia copyWith({
    String? id,
    String? encontroId,
    String? alunoId,
    StatusPresenca? status,
    int? cartoesVerdes,
    String? observacao,
    String? horaEntrada,
    bool limparHoraEntrada = false,
    String? horaSaida,
    bool limparHoraSaida = false,
  }) {
    return RegistroFrequencia(
      id: id ?? this.id,
      encontroId: encontroId ?? this.encontroId,
      alunoId: alunoId ?? this.alunoId,
      status: status ?? this.status,
      cartoesVerdes: cartoesVerdes ?? this.cartoesVerdes,
      observacao: observacao ?? this.observacao,
      horaEntrada:
          limparHoraEntrada ? null : (horaEntrada ?? this.horaEntrada),
      horaSaida: limparHoraSaida ? null : (horaSaida ?? this.horaSaida),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'encontro_id': encontroId,
      'aluno_id': alunoId,
      'status': status.sigla,
      'cartoes_verdes': cartoesVerdes,
      'observacao': observacao,
      'hora_entrada': horaEntrada,
      'hora_saida': horaSaida,
    };
  }

  factory RegistroFrequencia.fromMap(Map<String, dynamic> map) {
    return RegistroFrequencia(
      id: map['id'] as String,
      encontroId: map['encontro_id'] as String,
      alunoId: map['aluno_id'] as String,
      status: StatusPresenca.fromSigla(map['status'] as String?),
      cartoesVerdes: (map['cartoes_verdes'] as int?) ?? 0,
      observacao: (map['observacao'] as String?) ?? '',
      horaEntrada: map['hora_entrada'] as String?,
      horaSaida: map['hora_saida'] as String?,
    );
  }
}
