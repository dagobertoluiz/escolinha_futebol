import 'dart:convert';

import '../marca.dart';

enum StatusTreino {
  agendado('agendado', 'Agendado'),
  emAndamento('em_andamento', 'Em andamento'),
  encerrado('encerrado', 'Encerrado');

  final String codigo;
  final String label;

  const StatusTreino(this.codigo, this.label);

  static StatusTreino fromCodigo(String? codigo) {
    final limpo = (codigo ?? '').trim().toLowerCase();
    for (final s in values) {
      if (s.codigo == limpo) return s;
    }
    return StatusTreino.agendado;
  }
}

class ProximoTreino {
  final DateTime data;
  final String horaInicio; // HH:mm
  final String horaFim; // HH:mm
  final String turmas; // Ex.: 'Sub-7 / Sub-11 / Sub-14'
  final String local; // Ex.: 'Quadra Flor do Ananin'
  final String observacao;
  final StatusTreino status;
  final DateTime? iniciadoEm;
  final DateTime? encerradoEm;
  final int duracaoMinutos;

  const ProximoTreino({
    required this.data,
    required this.horaInicio,
    required this.horaFim,
    required this.turmas,
    required this.local,
    this.observacao = '',
    this.status = StatusTreino.agendado,
    this.iniciadoEm,
    this.encerradoEm,
    this.duracaoMinutos = 90,
  });

  static int calcularDuracaoMinutos(String inicio, String fim) {
    int? paraMinutos(String raw) {
      final partes = raw.trim().split(':');
      if (partes.length != 2) return null;
      final h = int.tryParse(partes[0]);
      final m = int.tryParse(partes[1]);
      if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
        return null;
      }
      return h * 60 + m;
    }

    final ini = paraMinutos(inicio);
    final fn = paraMinutos(fim);
    if (ini == null || fn == null || fn <= ini) return 90;
    return fn - ini;
  }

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
      local: Marca.quadra,
      duracaoMinutos: 90,
    );
  }

  bool get estaAgendado => status == StatusTreino.agendado;
  bool get estaEmAndamento => status == StatusTreino.emAndamento;
  bool get estaEncerrado => status == StatusTreino.encerrado;

  int get duracaoEfetivaMinutos =>
      duracaoMinutos > 0 ? duracaoMinutos : calcularDuracaoMinutos(horaInicio, horaFim);

  DateTime? get previsaoTermino =>
      iniciadoEm?.add(Duration(minutes: duracaoEfetivaMinutos));

  /// Data e horário agendado de início combinando `data` + `horaInicio` (`HH:mm`).
  DateTime get inicio {
    final partes = horaInicio.trim().split(':');
    final h = partes.length == 2 ? (int.tryParse(partes[0]) ?? 16) : 16;
    final m = partes.length == 2 ? (int.tryParse(partes[1]) ?? 0) : 0;
    return DateTime(
      data.year,
      data.month,
      data.day,
      h.clamp(0, 23),
      m.clamp(0, 59),
    );
  }

  /// Tempo restante até o início agendado do treino (`Duration.zero` quando já chegou a hora).
  Duration tempoAteInicio([DateTime? referencia]) {
    final agora = referencia ?? DateTime.now();
    final diff = inicio.difference(agora);
    return diff.isNegative ? Duration.zero : diff;
  }

  Duration tempoRestante([DateTime? referencia]) {
    final agora = referencia ?? DateTime.now();
    if (estaEncerrado) return Duration.zero;
    if (estaEmAndamento && previsaoTermino != null) {
      final diff = previsaoTermino!.difference(agora);
      return diff.isNegative ? Duration.zero : diff;
    }
    return Duration(minutes: duracaoEfetivaMinutos);
  }

  bool tempoEsgotado([DateTime? referencia]) {
    if (!estaEmAndamento || previsaoTermino == null) return false;
    final agora = referencia ?? DateTime.now();
    return !previsaoTermino!.isAfter(agora);
  }

  double progresso([DateTime? referencia]) {
    if (estaAgendado) return 0;
    if (estaEncerrado) return 1;
    final totalSeg = duracaoEfetivaMinutos * 60;
    if (totalSeg <= 0) return 0;
    final restSeg = tempoRestante(referencia).inSeconds;
    return ((totalSeg - restSeg) / totalSeg).clamp(0.0, 1.0);
  }

  static String formatarContagem(Duration d) {
    final totalSeg = d.inSeconds < 0 ? 0 : d.inSeconds;
    final h = (totalSeg ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSeg % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeg % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String get duracaoFormatada {
    final min = duracaoEfetivaMinutos;
    final h = min ~/ 60;
    final m = min % 60;
    if (h > 0 && m > 0) return '${h}h${m.toString().padLeft(2, '0')}';
    if (h > 0) return '${h}h';
    return '$m min';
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

  String? get horaEncerramentoFormatada {
    final dt = encerradoEm;
    if (dt == null) return null;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  ProximoTreino copyWith({
    DateTime? data,
    String? horaInicio,
    String? horaFim,
    String? turmas,
    String? local,
    String? observacao,
    StatusTreino? status,
    DateTime? iniciadoEm,
    bool limparIniciadoEm = false,
    DateTime? encerradoEm,
    bool limparEncerradoEm = false,
    int? duracaoMinutos,
  }) {
    final novoIni = horaInicio ?? this.horaInicio;
    final novoFim = horaFim ?? this.horaFim;
    return ProximoTreino(
      data: data ?? this.data,
      horaInicio: novoIni,
      horaFim: novoFim,
      turmas: turmas ?? this.turmas,
      local: local ?? this.local,
      observacao: observacao ?? this.observacao,
      status: status ?? this.status,
      iniciadoEm: limparIniciadoEm ? null : (iniciadoEm ?? this.iniciadoEm),
      encerradoEm: limparEncerradoEm ? null : (encerradoEm ?? this.encerradoEm),
      duracaoMinutos:
          duracaoMinutos ?? calcularDuracaoMinutos(novoIni, novoFim),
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
      'status': status.codigo,
      'iniciado_em': iniciadoEm?.toIso8601String(),
      'encerrado_em': encerradoEm?.toIso8601String(),
      'duracao_minutos': duracaoEfetivaMinutos,
    };
  }

  String toJson() => jsonEncode(toMap());

  factory ProximoTreino.fromMap(Map<String, dynamic> map) {
    final inicio = (map['hora_inicio'] as String?) ?? '16:00';
    final fim = (map['hora_fim'] as String?) ?? '17:30';
    final duracaoSalva = map['duracao_minutos'] is int
        ? map['duracao_minutos'] as int
        : int.tryParse('${map['duracao_minutos'] ?? ''}');
    return ProximoTreino(
      data: DateTime.tryParse(map['data'] as String? ?? '') ?? DateTime.now(),
      horaInicio: inicio,
      horaFim: fim,
      turmas: (map['turmas'] as String?) ?? 'Sub-7 / Sub-11 / Sub-14',
      local: (map['local'] as String?) ?? Marca.quadra,
      observacao: (map['observacao'] as String?) ?? '',
      status: StatusTreino.fromCodigo(map['status'] as String?),
      iniciadoEm: map['iniciado_em'] is String
          ? DateTime.tryParse(map['iniciado_em'] as String)
          : null,
      encerradoEm: map['encerrado_em'] is String
          ? DateTime.tryParse(map['encerrado_em'] as String)
          : null,
      duracaoMinutos: (duracaoSalva != null && duracaoSalva > 0)
          ? duracaoSalva
          : calcularDuracaoMinutos(inicio, fim),
    );
  }

  factory ProximoTreino.fromJson(String raw) {
    return ProximoTreino.fromMap(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }
}
