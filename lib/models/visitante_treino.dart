import 'dart:convert';

import 'turma.dart';

/// Registro leve de criança que ainda não está cadastrada no sistema,
/// mas está participando do treino do dia.
class VisitanteTreino {
  final String id;
  final String nome;
  final Turma turma;
  final String responsavelNome;
  final String whatsapp;
  final String dataDia; // YYYY-MM-DD
  final String horaEntrada; // HH:mm
  final String? horaSaida; // HH:mm

  const VisitanteTreino({
    required this.id,
    required this.nome,
    required this.turma,
    this.responsavelNome = '',
    this.whatsapp = '',
    required this.dataDia,
    required this.horaEntrada,
    this.horaSaida,
  });

  static String chaveDia(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dia = d.day.toString().padLeft(2, '0');
    return '$y-$m-$dia';
  }

  VisitanteTreino copyWith({
    String? nome,
    Turma? turma,
    String? responsavelNome,
    String? whatsapp,
    String? horaEntrada,
    String? horaSaida,
    bool limparHoraSaida = false,
  }) {
    return VisitanteTreino(
      id: id,
      nome: nome ?? this.nome,
      turma: turma ?? this.turma,
      responsavelNome: responsavelNome ?? this.responsavelNome,
      whatsapp: whatsapp ?? this.whatsapp,
      dataDia: dataDia,
      horaEntrada: horaEntrada ?? this.horaEntrada,
      horaSaida: limparHoraSaida ? null : (horaSaida ?? this.horaSaida),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'turma': turma.codigo,
      'responsavel_nome': responsavelNome,
      'whatsapp': whatsapp,
      'data_dia': dataDia,
      'hora_entrada': horaEntrada,
      'hora_saida': horaSaida,
    };
  }

  factory VisitanteTreino.fromMap(Map<String, dynamic> map) {
    return VisitanteTreino(
      id: (map['id'] as String?) ??
          'vis_${DateTime.now().microsecondsSinceEpoch}',
      nome: (map['nome'] as String?) ?? '',
      turma: Turma.fromCodigo(map['turma'] as String?),
      responsavelNome: (map['responsavel_nome'] as String?) ?? '',
      whatsapp: (map['whatsapp'] as String?) ?? '',
      dataDia: (map['data_dia'] as String?) ?? chaveDia(DateTime.now()),
      horaEntrada: (map['hora_entrada'] as String?) ?? '',
      horaSaida: map['hora_saida'] as String?,
    );
  }

  static String encodeLista(List<VisitanteTreino> lista) {
    return jsonEncode(lista.map((e) => e.toMap()).toList());
  }

  static List<VisitanteTreino> decodeLista(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => VisitanteTreino.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
