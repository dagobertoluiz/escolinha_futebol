class CronogramaMes {
  final int mes; // 1 a 12
  final String nomeMes;
  final String temaGerador;
  final String focoEducativo;
  final String dinamicaTitulo;
  final String dinamicaDescricao;
  final bool concluido;
  final String anotacoesMonitor;

  const CronogramaMes({
    required this.mes,
    required this.nomeMes,
    required this.temaGerador,
    required this.focoEducativo,
    required this.dinamicaTitulo,
    required this.dinamicaDescricao,
    this.concluido = false,
    this.anotacoesMonitor = '',
  });

  CronogramaMes copyWith({
    int? mes,
    String? nomeMes,
    String? temaGerador,
    String? focoEducativo,
    String? dinamicaTitulo,
    String? dinamicaDescricao,
    bool? concluido,
    String? anotacoesMonitor,
  }) {
    return CronogramaMes(
      mes: mes ?? this.mes,
      nomeMes: nomeMes ?? this.nomeMes,
      temaGerador: temaGerador ?? this.temaGerador,
      focoEducativo: focoEducativo ?? this.focoEducativo,
      dinamicaTitulo: dinamicaTitulo ?? this.dinamicaTitulo,
      dinamicaDescricao: dinamicaDescricao ?? this.dinamicaDescricao,
      concluido: concluido ?? this.concluido,
      anotacoesMonitor: anotacoesMonitor ?? this.anotacoesMonitor,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'mes': mes,
      'nome_mes': nomeMes,
      'tema_gerador': temaGerador,
      'foco_educativo': focoEducativo,
      'dinamica_titulo': dinamicaTitulo,
      'dinamica_descricao': dinamicaDescricao,
      'concluido': concluido ? 1 : 0,
      'anotacoes_monitor': anotacoesMonitor,
    };
  }

  factory CronogramaMes.fromMap(Map<String, dynamic> map) {
    final concluidoRaw = map['concluido'];
    final concluido = concluidoRaw is bool
        ? concluidoRaw
        : (concluidoRaw is int ? concluidoRaw == 1 : false);

    return CronogramaMes(
      mes: (map['mes'] as int?) ?? 1,
      nomeMes: (map['nome_mes'] as String?) ?? '',
      temaGerador: (map['tema_gerador'] as String?) ?? '',
      focoEducativo: (map['foco_educativo'] as String?) ?? '',
      dinamicaTitulo: (map['dinamica_titulo'] as String?) ?? '',
      dinamicaDescricao: (map['dinamica_descricao'] as String?) ?? '',
      concluido: concluido,
      anotacoesMonitor: (map['anotacoes_monitor'] as String?) ?? '',
    );
  }
}
