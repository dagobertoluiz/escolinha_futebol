import 'faixa.dart';
import 'modalidade.dart';

String _dataSoDia(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Uma aula dada (chamada): turma + dia + quem estava presente.
class AulaRegistro {
  static const tipo = 'aula';

  final String id;
  final String turmaId;
  final DateTime data;
  final List<String> presentes; // ids de alunos
  final String observacao;

  const AulaRegistro({
    required this.id,
    required this.turmaId,
    required this.data,
    this.presentes = const [],
    this.observacao = '',
  });

  /// Id determinístico: uma chamada por turma por dia.
  static String idPara(String turmaId, DateTime dia) =>
      'aula_${turmaId}_${_dataSoDia(dia)}';

  Map<String, dynamic> toMap() => {
        'id': id,
        'turma_id': turmaId,
        'data': _dataSoDia(data),
        'presentes': presentes,
        'observacao': observacao,
      };

  factory AulaRegistro.fromMap(Map<String, dynamic> m) => AulaRegistro(
        id: m['id'] as String,
        turmaId: (m['turma_id'] as String?) ?? '',
        data: DateTime.tryParse((m['data'] as String?) ?? '') ?? DateTime.now(),
        presentes: ((m['presentes'] as List?) ?? const []).cast<String>(),
        observacao: (m['observacao'] as String?) ?? '',
      );
}

/// Histórico de graduação (troca de faixa ou de grau) no Jiu-Jitsu.
class Graduacao {
  static const tipo = 'graduacao';

  final String id;
  final String alunoId;
  final DateTime data;
  final Faixa faixaAnterior;
  final int grausAnterior;
  final Faixa faixaNova;
  final int grausNovo;
  final String observacao;

  const Graduacao({
    required this.id,
    required this.alunoId,
    required this.data,
    required this.faixaAnterior,
    required this.grausAnterior,
    required this.faixaNova,
    required this.grausNovo,
    this.observacao = '',
  });

  bool get trocouFaixa => faixaAnterior != faixaNova;

  Map<String, dynamic> toMap() => {
        'id': id,
        'aluno_id': alunoId,
        'data': data.toIso8601String(),
        'faixa_anterior': faixaAnterior.codigo,
        'graus_anterior': grausAnterior,
        'faixa_nova': faixaNova.codigo,
        'graus_novo': grausNovo,
        'observacao': observacao,
      };

  factory Graduacao.fromMap(Map<String, dynamic> m) => Graduacao(
        id: m['id'] as String,
        alunoId: (m['aluno_id'] as String?) ?? '',
        data: DateTime.tryParse((m['data'] as String?) ?? '') ?? DateTime.now(),
        faixaAnterior: Faixa.fromCodigo(m['faixa_anterior'] as String?),
        grausAnterior: (m['graus_anterior'] as num?)?.toInt() ?? 0,
        faixaNova: Faixa.fromCodigo(m['faixa_nova'] as String?),
        grausNovo: (m['graus_novo'] as num?)?.toInt() ?? 0,
        observacao: (m['observacao'] as String?) ?? '',
      );
}

enum StatusMensalidade { paga, emAberto, atrasada }

/// Mensalidade de um aluno em uma competência (mês/ano).
class Mensalidade {
  static const tipo = 'mensalidade';

  final String id;
  final String alunoId;
  final String competencia; // "2026-12"
  final double valor;
  final DateTime vencimento;
  final DateTime? pagoEm;
  final String formaPagamento; // Pix, Dinheiro, Cartão
  final String observacao;

  const Mensalidade({
    required this.id,
    required this.alunoId,
    required this.competencia,
    required this.valor,
    required this.vencimento,
    this.pagoEm,
    this.formaPagamento = '',
    this.observacao = '',
  });

  static String competenciaDe(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';

  /// Id determinístico: uma mensalidade por aluno por mês.
  static String idPara(String alunoId, String competencia) =>
      'mens_${alunoId}_$competencia';

  bool get paga => pagoEm != null;

  StatusMensalidade statusEm(DateTime hoje) {
    if (paga) return StatusMensalidade.paga;
    final fimDoVencimento =
        DateTime(vencimento.year, vencimento.month, vencimento.day, 23, 59, 59);
    return hoje.isAfter(fimDoVencimento)
        ? StatusMensalidade.atrasada
        : StatusMensalidade.emAberto;
  }

  Mensalidade marcarPaga(DateTime quando, String forma) => Mensalidade(
        id: id,
        alunoId: alunoId,
        competencia: competencia,
        valor: valor,
        vencimento: vencimento,
        pagoEm: quando,
        formaPagamento: forma,
        observacao: observacao,
      );

  Mensalidade desfazerPagamento() => Mensalidade(
        id: id,
        alunoId: alunoId,
        competencia: competencia,
        valor: valor,
        vencimento: vencimento,
        observacao: observacao,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'aluno_id': alunoId,
        'competencia': competencia,
        'valor': valor,
        'vencimento': vencimento.toIso8601String(),
        'pago_em': pagoEm?.toIso8601String(),
        'forma_pagamento': formaPagamento,
        'observacao': observacao,
      };

  factory Mensalidade.fromMap(Map<String, dynamic> m) => Mensalidade(
        id: m['id'] as String,
        alunoId: (m['aluno_id'] as String?) ?? '',
        competencia: (m['competencia'] as String?) ?? '',
        valor: (m['valor'] as num?)?.toDouble() ?? 0,
        vencimento: DateTime.tryParse((m['vencimento'] as String?) ?? '') ??
            DateTime.now(),
        pagoEm: DateTime.tryParse((m['pago_em'] as String?) ?? ''),
        formaPagamento: (m['forma_pagamento'] as String?) ?? '',
        observacao: (m['observacao'] as String?) ?? '',
      );
}

enum StatusInteressado {
  novo('novo', 'Novo'),
  contatado('contatado', 'Contatado'),
  agendado('agendado', 'Aula experimental agendada'),
  matriculado('matriculado', 'Matriculado'),
  descartado('descartado', 'Não seguiu');

  const StatusInteressado(this.codigo, this.label);
  final String codigo;
  final String label;

  static StatusInteressado fromCodigo(String? v) => StatusInteressado.values
      .firstWhere((s) => s.codigo == v, orElse: () => StatusInteressado.novo);
}

/// Pessoa que pediu aula experimental pela página pública.
class Interessado {
  static const tipo = 'lead';

  final String id;
  final String nome;
  final String whatsapp;
  final Modalidade modalidade;
  final String idadeOuObs;
  final DateTime criadoEm;
  final StatusInteressado status;

  const Interessado({
    required this.id,
    required this.nome,
    required this.whatsapp,
    required this.modalidade,
    this.idadeOuObs = '',
    required this.criadoEm,
    this.status = StatusInteressado.novo,
  });

  Interessado comStatus(StatusInteressado novo) => Interessado(
        id: id,
        nome: nome,
        whatsapp: whatsapp,
        modalidade: modalidade,
        idadeOuObs: idadeOuObs,
        criadoEm: criadoEm,
        status: novo,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'whatsapp': whatsapp,
        'modalidade': modalidade.codigo,
        'idade_ou_obs': idadeOuObs,
        'criado_em': criadoEm.toIso8601String(),
        'status': status.codigo,
      };

  factory Interessado.fromMap(Map<String, dynamic> m) => Interessado(
        id: m['id'] as String,
        nome: (m['nome'] as String?) ?? '',
        whatsapp: (m['whatsapp'] as String?) ?? '',
        modalidade: Modalidade.fromCodigo(m['modalidade'] as String?),
        idadeOuObs: (m['idade_ou_obs'] as String?) ?? '',
        criadoEm: DateTime.tryParse((m['criado_em'] as String?) ?? '') ??
            DateTime.now(),
        status: StatusInteressado.fromCodigo(m['status'] as String?),
      );
}

/// Depoimento de aluno ou responsável, cadastrado pelo professor.
/// Só aparece no site quando `publicado` é verdadeiro (e com autorização
/// de quem falou).
class Depoimento {
  static const tipo = 'depoimento';

  final String id;
  final String nome; // "Carla A."
  final String descricao; // "Mãe do Lucas, 8 anos · Jiu-Jitsu Kids"
  final String texto;
  final Modalidade? modalidade; // null = aparece nas duas páginas
  final bool publicado;
  final DateTime criadoEm;

  const Depoimento({
    required this.id,
    required this.nome,
    this.descricao = '',
    required this.texto,
    this.modalidade,
    this.publicado = false,
    required this.criadoEm,
  });

  bool valePara(Modalidade? m) =>
      m == null || modalidade == null || modalidade == m;

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'descricao': descricao,
        'texto': texto,
        'modalidade': modalidade?.codigo,
        'publicado': publicado,
        'criado_em': criadoEm.toIso8601String(),
      };

  factory Depoimento.fromMap(Map<String, dynamic> m) => Depoimento(
        id: m['id'] as String,
        nome: (m['nome'] as String?) ?? '',
        descricao: (m['descricao'] as String?) ?? '',
        texto: (m['texto'] as String?) ?? '',
        modalidade: m['modalidade'] == null
            ? null
            : Modalidade.fromCodigo(m['modalidade'] as String?),
        publicado: (m['publicado'] as bool?) ?? false,
        criadoEm: DateTime.tryParse((m['criado_em'] as String?) ?? '') ??
            DateTime.now(),
      );
}

/// Configurações do negócio (aparecem na página pública e no financeiro).
class ArenaConfig {
  static const tipo = 'config';
  static const idUnico = 'config_arena';

  final String nomeProfessor;
  final String whatsappProfessor;
  final String instagram;
  final String facebook;
  final String youtube;
  final String local;
  final String sobre;
  final String bioProfessor;
  final double precoJiuJitsu;
  final double precoFuncional;
  final double precoCombo;
  final int diaVencimentoPadrao;
  final String chavePix;
  final int aulasParaGrau;

  const ArenaConfig({
    this.nomeProfessor = 'Prof. Fábio Peixoto',
    this.whatsappProfessor = '',
    this.instagram = '',
    this.facebook = '',
    this.youtube = '',
    this.local = 'Arena coberta — Condomínio Flor do Ananin, Ananindeua/PA',
    this.sobre =
        'Aulas de Jiu-Jitsu e Treinamento Funcional dentro do condomínio, '
            'para crianças e adultos, com acompanhamento de perto do professor.',
    this.bioProfessor = bioPadrao,
    this.precoJiuJitsu = 0,
    this.precoFuncional = 0,
    this.precoCombo = 0,
    this.diaVencimentoPadrao = 10,
    this.chavePix = '',
    this.aulasParaGrau = 30,
  });

  /// [local] sempre com a cidade, mesmo se a configuração salva for antiga.
  String get localCompleto =>
      local.contains('Ananindeua') ? local : '${local.trim()}, Ananindeua/PA';

  static const bioPadrao =
      'Professor de Jiu-Jitsu e de treinamento funcional, dá aulas na arena '
      'coberta do condomínio para crianças e adultos. Cada aluno é acompanhado '
      'de perto: presença, evolução e graduação ficam registradas.';

  double precoDo(PlanoArena plano) {
    switch (plano) {
      case PlanoArena.jiuJitsu:
        return precoJiuJitsu;
      case PlanoArena.funcional:
        return precoFuncional;
      case PlanoArena.combo:
        return precoCombo;
      case PlanoArena.isento:
        return 0;
    }
  }

  Map<String, dynamic> toMap() => {
        'id': idUnico,
        'nome_professor': nomeProfessor,
        'whatsapp_professor': whatsappProfessor,
        'instagram': instagram,
        'facebook': facebook,
        'youtube': youtube,
        'local': local,
        'sobre': sobre,
        'bio_professor': bioProfessor,
        'preco_jiu_jitsu': precoJiuJitsu,
        'preco_funcional': precoFuncional,
        'preco_combo': precoCombo,
        'dia_vencimento_padrao': diaVencimentoPadrao,
        'chave_pix': chavePix,
        'aulas_para_grau': aulasParaGrau,
      };

  factory ArenaConfig.fromMap(Map<String, dynamic> m) {
    const p = ArenaConfig();
    return ArenaConfig(
      nomeProfessor: (m['nome_professor'] as String?) ?? p.nomeProfessor,
      whatsappProfessor: (m['whatsapp_professor'] as String?) ?? '',
      instagram: (m['instagram'] as String?) ?? '',
      facebook: (m['facebook'] as String?) ?? '',
      youtube: (m['youtube'] as String?) ?? '',
      local: (m['local'] as String?) ?? p.local,
      sobre: (m['sobre'] as String?) ?? p.sobre,
      bioProfessor: (m['bio_professor'] as String?) ?? bioPadrao,
      precoJiuJitsu: (m['preco_jiu_jitsu'] as num?)?.toDouble() ?? 0,
      precoFuncional: (m['preco_funcional'] as num?)?.toDouble() ?? 0,
      precoCombo: (m['preco_combo'] as num?)?.toDouble() ?? 0,
      diaVencimentoPadrao: (m['dia_vencimento_padrao'] as num?)?.toInt() ?? 10,
      chavePix: (m['chave_pix'] as String?) ?? '',
      aulasParaGrau: (m['aulas_para_grau'] as num?)?.toInt() ?? 30,
    );
  }
}
