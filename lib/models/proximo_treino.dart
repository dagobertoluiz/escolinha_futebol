import 'dart:convert';

class ProximoTreino {
  final DateTime data;
  final String horaInicio; // HH:mm
  final String horaFim; // HH:mm
  final String turmas; // Ex.: 'Sub-7 / Sub-11 / Sub-14'
  final String local; // Ex.: 'Quadra Flor do Ananin'
  final String observacao;

  const ProximoTreino({
    required this.data,
    required this.horaInicio,
    required this.horaFim,
    required this.turmas,
    required this.local,
    this.observacao = '',
  });

  factory ProximoTreino.padrao() {
    final hoje = DateTime.now();
    // Sugere o próximo sábado (ou hoje se já for sábado)
    final diasAteSabado = (DateTime.saturday - hoje.weekday + 7) % 7;
    final dataPadrao = DateTime(hoje.year, hoje.month, hoje.day)
        .add(Duration(days: diasAteSabado));
    return ProximoTreino(
      data: dataPadrao,
      horaInicio: '16:00',
      horaFim: '17:30',
      turmas: 'Sub-7 / Sub-11 / Sub-14',
      local: 'Quadra Flor do Ananin',
    );
  }

  String get dataFormatada {
    const dias = [
      'Segunda',
      'Terça',
      'Quarta',
      'Quinta',
      'Sexta',
      'Sábado',
      'Domingo',
    ];
    final diaSemana = dias[data.weekday - 1];
    final dd = data.day.toString().padLeft(2, '0');
    final mm = data.month.toString().padLeft(2, '0');
    return '$diaSemana, $dd/$mm/${data.year}';
  }

  String get horarioFormatado => '$horaInicio – $horaFim';

  ProximoTreino copyWith({
    DateTime? data,
    String? horaInicio,
    String? horaFim,
    String? turmas,
    String? local,
    String? observacao,
  }) {
    return ProximoTreino(
      data: data ?? this.data,
      horaInicio: horaInicio ?? this.horaInicio,
      horaFim: horaFim ?? this.horaFim,
      turmas: turmas ?? this.turmas,
      local: local ?? this.local,
      observacao: observacao ?? this.observacao,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'data': data.toIso8601String(),
      'hora_inicio': horaInicio,
      'hora_fim': horaFim,
      'turmas': turmas,
      'local': local,
      'observacao': observacao,
    };
  }

  String toJson() => jsonEncode(toMap());

  factory ProximoTreino.fromMap(Map<String, dynamic> map) {
    return ProximoTreino(
      data: DateTime.tryParse(map['data'] as String? ?? '') ?? DateTime.now(),
      horaInicio: (map['hora_inicio'] as String?) ?? '16:00',
      horaFim: (map['hora_fim'] as String?) ?? '17:30',
      turmas: (map['turmas'] as String?) ?? 'Sub-7 / Sub-11 / Sub-14',
      local: (map['local'] as String?) ?? 'Quadra Flor do Ananin',
      observacao: (map['observacao'] as String?) ?? '',
    );
  }

  factory ProximoTreino.fromJson(String raw) {
    return ProximoTreino.fromMap(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }
}
