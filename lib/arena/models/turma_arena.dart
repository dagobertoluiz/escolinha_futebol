import 'modalidade.dart';

/// Uma turma fixa da grade semanal (ex.: "Jiu-Jitsu Kids — Ter/Qui 18h").
class TurmaArena {
  static const tipo = 'turma';

  static const nomesDias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  final String id;
  final String nome;
  final Modalidade modalidade;
  final List<int> diasSemana; // 1 = segunda ... 7 = domingo (DateTime.weekday)
  final String horaInicio; // "18:00"
  final String horaFim; // "19:00"
  final String publico; // "Kids 6 a 12 anos", "Adulto"
  final int vagas;
  final String local;
  final bool ativa;

  const TurmaArena({
    required this.id,
    required this.nome,
    required this.modalidade,
    this.diasSemana = const [],
    this.horaInicio = '19:00',
    this.horaFim = '20:00',
    this.publico = '',
    this.vagas = 20,
    this.local = 'Arena coberta',
    this.ativa = true,
  });

  bool aconteceNo(DateTime dia) => ativa && diasSemana.contains(dia.weekday);

  String get diasTexto {
    final ordenados = [...diasSemana]..sort();
    return ordenados.map((d) => nomesDias[d - 1]).join(' · ');
  }

  String get horarioTexto => '$horaInicio às $horaFim';

  /// Duração em minutos, calculada de [horaInicio] e [horaFim]; null se inválida.
  int? get duracaoMin {
    int? m(String h) {
      final p = h.split(':');
      if (p.length != 2) return null;
      final hh = int.tryParse(p[0]), mm = int.tryParse(p[1]);
      return hh == null || mm == null ? null : hh * 60 + mm;
    }

    final a = m(horaInicio), b = m(horaFim);
    if (a == null || b == null || b <= a) return null;
    return b - a;
  }

  /// true para turmas Kids (pelo nome ou pelo público cadastrado).
  bool get ehKids =>
      nome.toLowerCase().contains('kids') ||
      publico.toLowerCase().contains('kids');

  TurmaArena copyWith({
    String? nome,
    Modalidade? modalidade,
    List<int>? diasSemana,
    String? horaInicio,
    String? horaFim,
    String? publico,
    int? vagas,
    String? local,
    bool? ativa,
  }) {
    return TurmaArena(
      id: id,
      nome: nome ?? this.nome,
      modalidade: modalidade ?? this.modalidade,
      diasSemana: diasSemana ?? this.diasSemana,
      horaInicio: horaInicio ?? this.horaInicio,
      horaFim: horaFim ?? this.horaFim,
      publico: publico ?? this.publico,
      vagas: vagas ?? this.vagas,
      local: local ?? this.local,
      ativa: ativa ?? this.ativa,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'modalidade': modalidade.codigo,
        'dias_semana': diasSemana,
        'hora_inicio': horaInicio,
        'hora_fim': horaFim,
        'publico': publico,
        'vagas': vagas,
        'local': local,
        'ativa': ativa,
      };

  factory TurmaArena.fromMap(Map<String, dynamic> m) => TurmaArena(
        id: m['id'] as String,
        nome: (m['nome'] as String?) ?? '',
        modalidade: Modalidade.fromCodigo(m['modalidade'] as String?),
        diasSemana: ((m['dias_semana'] as List?) ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        horaInicio: (m['hora_inicio'] as String?) ?? '19:00',
        horaFim: (m['hora_fim'] as String?) ?? '20:00',
        publico: (m['publico'] as String?) ?? '',
        vagas: (m['vagas'] as num?)?.toInt() ?? 20,
        local: (m['local'] as String?) ?? 'Arena coberta',
        ativa: (m['ativa'] as bool?) ?? true,
      );
}
