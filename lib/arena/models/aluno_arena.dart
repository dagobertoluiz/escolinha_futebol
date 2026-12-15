import 'faixa.dart';
import 'modalidade.dart';

class AlunoArena {
  static const tipo = 'aluno';

  final String id;
  final String nome;
  final DateTime? dataNascimento;
  final String whatsapp;
  final String email;
  final String blocoApto;
  final String responsavelNome; // obrigatório para menores

  final Set<Modalidade> modalidades;
  final List<String> turmaIds;
  final PlanoArena plano;
  final int diaVencimento; // 1..28

  // Jiu-Jitsu
  final Faixa faixa;
  final int graus;

  // Funcional
  final String objetivo; // emagrecimento, condicionamento, força...

  // Saúde (PAR-Q simplificado)
  final bool temRestricaoSaude;
  final String restricaoSaude;
  final String contatoEmergenciaNome;
  final String contatoEmergenciaTelefone;

  final String observacoes;
  final bool ativo;
  final DateTime dataInicio;

  const AlunoArena({
    required this.id,
    required this.nome,
    this.dataNascimento,
    this.whatsapp = '',
    this.email = '',
    this.blocoApto = '',
    this.responsavelNome = '',
    this.modalidades = const {Modalidade.jiuJitsu},
    this.turmaIds = const [],
    this.plano = PlanoArena.jiuJitsu,
    this.diaVencimento = 10,
    this.faixa = Faixa.branca,
    this.graus = 0,
    this.objetivo = '',
    this.temRestricaoSaude = false,
    this.restricaoSaude = '',
    this.contatoEmergenciaNome = '',
    this.contatoEmergenciaTelefone = '',
    this.observacoes = '',
    this.ativo = true,
    required this.dataInicio,
  });

  int? get idade {
    final nasc = dataNascimento;
    if (nasc == null) return null;
    final hoje = DateTime.now();
    var anos = hoje.year - nasc.year;
    if (hoje.month < nasc.month ||
        (hoje.month == nasc.month && hoje.day < nasc.day)) {
      anos--;
    }
    return anos < 0 ? 0 : anos;
  }

  bool get menorDeIdade => (idade ?? 18) < 18;

  bool get treinaJiuJitsu => modalidades.contains(Modalidade.jiuJitsu);
  bool get treinaFuncional => modalidades.contains(Modalidade.funcional);

  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;

  AlunoArena copyWith({
    String? nome,
    DateTime? dataNascimento,
    String? whatsapp,
    String? email,
    String? blocoApto,
    String? responsavelNome,
    Set<Modalidade>? modalidades,
    List<String>? turmaIds,
    PlanoArena? plano,
    int? diaVencimento,
    Faixa? faixa,
    int? graus,
    String? objetivo,
    bool? temRestricaoSaude,
    String? restricaoSaude,
    String? contatoEmergenciaNome,
    String? contatoEmergenciaTelefone,
    String? observacoes,
    bool? ativo,
    DateTime? dataInicio,
  }) {
    return AlunoArena(
      id: id,
      nome: nome ?? this.nome,
      dataNascimento: dataNascimento ?? this.dataNascimento,
      whatsapp: whatsapp ?? this.whatsapp,
      email: email ?? this.email,
      blocoApto: blocoApto ?? this.blocoApto,
      responsavelNome: responsavelNome ?? this.responsavelNome,
      modalidades: modalidades ?? this.modalidades,
      turmaIds: turmaIds ?? this.turmaIds,
      plano: plano ?? this.plano,
      diaVencimento: diaVencimento ?? this.diaVencimento,
      faixa: faixa ?? this.faixa,
      graus: graus ?? this.graus,
      objetivo: objetivo ?? this.objetivo,
      temRestricaoSaude: temRestricaoSaude ?? this.temRestricaoSaude,
      restricaoSaude: restricaoSaude ?? this.restricaoSaude,
      contatoEmergenciaNome: contatoEmergenciaNome ?? this.contatoEmergenciaNome,
      contatoEmergenciaTelefone:
          contatoEmergenciaTelefone ?? this.contatoEmergenciaTelefone,
      observacoes: observacoes ?? this.observacoes,
      ativo: ativo ?? this.ativo,
      dataInicio: dataInicio ?? this.dataInicio,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'data_nascimento': dataNascimento?.toIso8601String(),
        'whatsapp': whatsapp,
        'email': email,
        'bloco_apto': blocoApto,
        'responsavel_nome': responsavelNome,
        'modalidades': modalidades.map((m) => m.codigo).toList(),
        'turma_ids': turmaIds,
        'plano': plano.codigo,
        'dia_vencimento': diaVencimento,
        'faixa': faixa.codigo,
        'graus': graus,
        'objetivo': objetivo,
        'tem_restricao_saude': temRestricaoSaude,
        'restricao_saude': restricaoSaude,
        'contato_emergencia_nome': contatoEmergenciaNome,
        'contato_emergencia_telefone': contatoEmergenciaTelefone,
        'observacoes': observacoes,
        'ativo': ativo,
        'data_inicio': dataInicio.toIso8601String(),
      };

  factory AlunoArena.fromMap(Map<String, dynamic> m) {
    final mods = ((m['modalidades'] as List?) ?? const [])
        .map((e) => Modalidade.fromCodigo(e as String?))
        .toSet();
    return AlunoArena(
      id: m['id'] as String,
      nome: (m['nome'] as String?) ?? '',
      dataNascimento: DateTime.tryParse((m['data_nascimento'] as String?) ?? ''),
      whatsapp: (m['whatsapp'] as String?) ?? '',
      email: (m['email'] as String?) ?? '',
      blocoApto: (m['bloco_apto'] as String?) ?? '',
      responsavelNome: (m['responsavel_nome'] as String?) ?? '',
      modalidades: mods.isEmpty ? {Modalidade.jiuJitsu} : mods,
      turmaIds: ((m['turma_ids'] as List?) ?? const []).cast<String>(),
      plano: PlanoArena.fromCodigo(m['plano'] as String?),
      diaVencimento: (m['dia_vencimento'] as num?)?.toInt() ?? 10,
      faixa: Faixa.fromCodigo(m['faixa'] as String?),
      graus: (m['graus'] as num?)?.toInt() ?? 0,
      objetivo: (m['objetivo'] as String?) ?? '',
      temRestricaoSaude: (m['tem_restricao_saude'] as bool?) ?? false,
      restricaoSaude: (m['restricao_saude'] as String?) ?? '',
      contatoEmergenciaNome: (m['contato_emergencia_nome'] as String?) ?? '',
      contatoEmergenciaTelefone:
          (m['contato_emergencia_telefone'] as String?) ?? '',
      observacoes: (m['observacoes'] as String?) ?? '',
      ativo: (m['ativo'] as bool?) ?? true,
      dataInicio: DateTime.tryParse((m['data_inicio'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
