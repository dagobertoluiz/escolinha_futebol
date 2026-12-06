import 'turma.dart';

class Aluno {
  final String id;

  // 1. Dados da Criança
  final String nomeCompleto;
  final DateTime dataNascimento;
  final Turma turma;
  final String blocoApto;
  final String escola;
  final String serieTurno;
  final String tamanhoCamisa; // PP, P, M, G, GG
  final bool jogouOutraEscolinha;
  final String ondeJogou;
  final String? fotoBase64;
  final String estiloFoto;

  // 2. Dados do Responsável
  final String responsavelNome;
  final String responsavelParentesco; // Mãe, Pai, Avó/Avô, Outro
  final String responsavelParentescoOutro;
  final String whatsapp;
  final String outroTelefone;
  final String endereco;
  final String bairro;

  // 3. Saúde
  final bool temDoenca;
  final String qualDoenca;
  final bool temAlergia;
  final String qualAlergia;
  final bool tomaRemedio;
  final String qualRemedio;
  final bool temAsmaCoracaoConvulsao;
  final String qualAsmaCoracaoConvulsao;
  final bool autistaTdahDeficiencia;
  final String qualAutistaTdahDeficiencia;
  final String cuidadoEspecial;
  final String tipoSanguineo;

  // 4. Quem pode acompanhar/retirar a criança
  final String acompanhanteNome;
  final String acompanhanteParentesco;

  // Autorizações
  final bool autorizaTreinosJogos;
  final bool autorizaFotosVideos;

  // Emergência
  final String emergenciaNome;
  final String emergenciaTelefone;

  // Controle interno e vínculo com Área dos Responsáveis
  final int estrelasCarteirinhaManual; // Se >= 0 substitui cálculo automático; -1 usa automático
  final bool ativo;
  final DateTime criadoEm;
  final String? responsavelUserId;
  final String autorizacaoAssinadaEm;

  const Aluno({
    required this.id,
    required this.nomeCompleto,
    required this.dataNascimento,
    required this.turma,
    this.blocoApto = '',
    this.escola = '',
    this.serieTurno = '',
    this.tamanhoCamisa = 'M',
    this.jogouOutraEscolinha = false,
    this.ondeJogou = '',
    this.fotoBase64,
    this.estiloFoto = 'normal',
    this.responsavelNome = '',
    this.responsavelParentesco = 'Mãe',
    this.responsavelParentescoOutro = '',
    this.whatsapp = '',
    this.outroTelefone = '',
    this.endereco = '',
    this.bairro = '',
    this.temDoenca = false,
    this.qualDoenca = '',
    this.temAlergia = false,
    this.qualAlergia = '',
    this.tomaRemedio = false,
    this.qualRemedio = '',
    this.temAsmaCoracaoConvulsao = false,
    this.qualAsmaCoracaoConvulsao = '',
    this.autistaTdahDeficiencia = false,
    this.qualAutistaTdahDeficiencia = '',
    this.cuidadoEspecial = '',
    this.tipoSanguineo = '',
    this.acompanhanteNome = '',
    this.acompanhanteParentesco = '',
    this.autorizaTreinosJogos = true,
    this.autorizaFotosVideos = true,
    this.emergenciaNome = '',
    this.emergenciaTelefone = '',
    this.estrelasCarteirinhaManual = -1,
    this.ativo = true,
    required this.criadoEm,
    this.responsavelUserId,
    this.autorizacaoAssinadaEm = '',
  });

  int get idade {
    final hoje = DateTime.now();
    int anos = hoje.year - dataNascimento.year;
    if (hoje.month < dataNascimento.month ||
        (hoje.month == dataNascimento.month && hoje.day < dataNascimento.day)) {
      anos--;
    }
    return anos < 0 ? 0 : anos;
  }

  String get parentescoExibicao {
    if (responsavelParentesco == 'Outro' &&
        responsavelParentescoOutro.trim().isNotEmpty) {
      return responsavelParentescoOutro.trim();
    }
    return responsavelParentesco;
  }

  bool get possuiAlertaSaude =>
      temDoenca ||
      temAlergia ||
      tomaRemedio ||
      temAsmaCoracaoConvulsao ||
      autistaTdahDeficiencia ||
      cuidadoEspecial.trim().isNotEmpty;

  List<String> get resumoAlertasSaude {
    final alertas = <String>[];
    if (temAlergia) {
      alertas.add(
        qualAlergia.trim().isNotEmpty ? 'Alergia: $qualAlergia' : 'Possui alergia',
      );
    }
    if (temAsmaCoracaoConvulsao) {
      alertas.add(
        qualAsmaCoracaoConvulsao.trim().isNotEmpty
            ? 'Asma/Coração/Convulsão: $qualAsmaCoracaoConvulsao'
            : 'Asma/Coração/Convulsão',
      );
    }
    if (temDoenca) {
      alertas.add(
        qualDoenca.trim().isNotEmpty ? 'Doença: $qualDoenca' : 'Possui doença',
      );
    }
    if (tomaRemedio) {
      alertas.add(
        qualRemedio.trim().isNotEmpty ? 'Remédio: $qualRemedio' : 'Toma remédio',
      );
    }
    if (autistaTdahDeficiencia) {
      alertas.add(
        qualAutistaTdahDeficiencia.trim().isNotEmpty
            ? 'Atenção: $qualAutistaTdahDeficiencia'
            : 'Autismo/TDAH/Deficiência',
      );
    }
    if (cuidadoEspecial.trim().isNotEmpty) {
      alertas.add('Cuidado: $cuidadoEspecial');
    }
    return alertas;
  }

  String get resumoObservacaoChamada {
    final partes = <String>[];
    if (temAlergia) {
      partes.add(
        qualAlergia.trim().isNotEmpty ? 'Alergia: $qualAlergia' : 'Alergia',
      );
    }
    if (temAsmaCoracaoConvulsao) {
      partes.add(
        qualAsmaCoracaoConvulsao.trim().isNotEmpty
            ? qualAsmaCoracaoConvulsao
            : 'Asma/Coração',
      );
    }
    if (cuidadoEspecial.trim().isNotEmpty) {
      partes.add(cuidadoEspecial.trim());
    }
    if (!autorizaFotosVideos) {
      partes.add('SEM FOTO');
    }
    if (acompanhanteNome.trim().isNotEmpty) {
      partes.add('Saída: ${acompanhanteNome.trim()}');
    }
    return partes.join(' | ');
  }

  Aluno copyWith({
    String? id,
    String? nomeCompleto,
    DateTime? dataNascimento,
    Turma? turma,
    String? blocoApto,
    String? escola,
    String? serieTurno,
    String? tamanhoCamisa,
    bool? jogouOutraEscolinha,
    String? ondeJogou,
    String? fotoBase64,
    bool removerFoto = false,
    String? estiloFoto,
    String? responsavelNome,
    String? responsavelParentesco,
    String? responsavelParentescoOutro,
    String? whatsapp,
    String? outroTelefone,
    String? endereco,
    String? bairro,
    bool? temDoenca,
    String? qualDoenca,
    bool? temAlergia,
    String? qualAlergia,
    bool? tomaRemedio,
    String? qualRemedio,
    bool? temAsmaCoracaoConvulsao,
    String? qualAsmaCoracaoConvulsao,
    bool? autistaTdahDeficiencia,
    String? qualAutistaTdahDeficiencia,
    String? cuidadoEspecial,
    String? tipoSanguineo,
    String? acompanhanteNome,
    String? acompanhanteParentesco,
    bool? autorizaTreinosJogos,
    bool? autorizaFotosVideos,
    String? emergenciaNome,
    String? emergenciaTelefone,
    int? estrelasCarteirinhaManual,
    bool? ativo,
    DateTime? criadoEm,
    String? responsavelUserId,
    String? autorizacaoAssinadaEm,
  }) {
    return Aluno(
      id: id ?? this.id,
      nomeCompleto: nomeCompleto ?? this.nomeCompleto,
      dataNascimento: dataNascimento ?? this.dataNascimento,
      turma: turma ?? this.turma,
      blocoApto: blocoApto ?? this.blocoApto,
      escola: escola ?? this.escola,
      serieTurno: serieTurno ?? this.serieTurno,
      tamanhoCamisa: tamanhoCamisa ?? this.tamanhoCamisa,
      jogouOutraEscolinha: jogouOutraEscolinha ?? this.jogouOutraEscolinha,
      ondeJogou: ondeJogou ?? this.ondeJogou,
      fotoBase64: removerFoto ? null : (fotoBase64 ?? this.fotoBase64),
      estiloFoto: estiloFoto ?? this.estiloFoto,
      responsavelNome: responsavelNome ?? this.responsavelNome,
      responsavelParentesco:
          responsavelParentesco ?? this.responsavelParentesco,
      responsavelParentescoOutro:
          responsavelParentescoOutro ?? this.responsavelParentescoOutro,
      whatsapp: whatsapp ?? this.whatsapp,
      outroTelefone: outroTelefone ?? this.outroTelefone,
      endereco: endereco ?? this.endereco,
      bairro: bairro ?? this.bairro,
      temDoenca: temDoenca ?? this.temDoenca,
      qualDoenca: qualDoenca ?? this.qualDoenca,
      temAlergia: temAlergia ?? this.temAlergia,
      qualAlergia: qualAlergia ?? this.qualAlergia,
      tomaRemedio: tomaRemedio ?? this.tomaRemedio,
      qualRemedio: qualRemedio ?? this.qualRemedio,
      temAsmaCoracaoConvulsao:
          temAsmaCoracaoConvulsao ?? this.temAsmaCoracaoConvulsao,
      qualAsmaCoracaoConvulsao:
          qualAsmaCoracaoConvulsao ?? this.qualAsmaCoracaoConvulsao,
      autistaTdahDeficiencia:
          autistaTdahDeficiencia ?? this.autistaTdahDeficiencia,
      qualAutistaTdahDeficiencia:
          qualAutistaTdahDeficiencia ?? this.qualAutistaTdahDeficiencia,
      cuidadoEspecial: cuidadoEspecial ?? this.cuidadoEspecial,
      tipoSanguineo: tipoSanguineo ?? this.tipoSanguineo,
      acompanhanteNome: acompanhanteNome ?? this.acompanhanteNome,
      acompanhanteParentesco:
          acompanhanteParentesco ?? this.acompanhanteParentesco,
      autorizaTreinosJogos: autorizaTreinosJogos ?? this.autorizaTreinosJogos,
      autorizaFotosVideos: autorizaFotosVideos ?? this.autorizaFotosVideos,
      emergenciaNome: emergenciaNome ?? this.emergenciaNome,
      emergenciaTelefone: emergenciaTelefone ?? this.emergenciaTelefone,
      estrelasCarteirinhaManual:
          estrelasCarteirinhaManual ?? this.estrelasCarteirinhaManual,
      ativo: ativo ?? this.ativo,
      criadoEm: criadoEm ?? this.criadoEm,
      responsavelUserId: responsavelUserId ?? this.responsavelUserId,
      autorizacaoAssinadaEm:
          autorizacaoAssinadaEm ?? this.autorizacaoAssinadaEm,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome_completo': nomeCompleto,
      'data_nascimento': dataNascimento.toIso8601String(),
      'turma': turma.codigo,
      'bloco_apto': blocoApto,
      'escola': escola,
      'serie_turno': serieTurno,
      'tamanho_camisa': tamanhoCamisa,
      'jogou_outra_escolinha': jogouOutraEscolinha ? 1 : 0,
      'onde_jogou': ondeJogou,
      'foto_base64': fotoBase64,
      'estilo_foto': estiloFoto,
      'responsavel_nome': responsavelNome,
      'responsavel_parentesco': responsavelParentesco,
      'responsavel_parentesco_outro': responsavelParentescoOutro,
      'whatsapp': whatsapp,
      'outro_telefone': outroTelefone,
      'endereco': endereco,
      'bairro': bairro,
      'tem_doenca': temDoenca ? 1 : 0,
      'qual_doenca': qualDoenca,
      'tem_alergia': temAlergia ? 1 : 0,
      'qual_alergia': qualAlergia,
      'toma_remedio': tomaRemedio ? 1 : 0,
      'qual_remedio': qualRemedio,
      'tem_asma_coracao_convulsao': temAsmaCoracaoConvulsao ? 1 : 0,
      'qual_asma_coracao_convulsao': qualAsmaCoracaoConvulsao,
      'autista_tdah_deficiencia': autistaTdahDeficiencia ? 1 : 0,
      'qual_autista_tdah_deficiencia': qualAutistaTdahDeficiencia,
      'cuidado_especial': cuidadoEspecial,
      'tipo_sanguineo': tipoSanguineo,
      'acompanhante_nome': acompanhanteNome,
      'acompanhante_parentesco': acompanhanteParentesco,
      'autoriza_treinos_jogos': autorizaTreinosJogos ? 1 : 0,
      'autoriza_fotos_videos': autorizaFotosVideos ? 1 : 0,
      'emergencia_nome': emergenciaNome,
      'emergencia_telefone': emergenciaTelefone,
      'estrelas_carteirinha_manual': estrelasCarteirinhaManual,
      'ativo': ativo ? 1 : 0,
      'criado_em': criadoEm.toIso8601String(),
      'responsavel_user_id': responsavelUserId,
      'autorizacao_assinada_em': autorizacaoAssinadaEm,
    };
  }

  /// Mapa pronto para o Supabase (omite colunas opcionais nulas para compatibilidade).
  Map<String, dynamic> toCloudMap() {
    final map = toMap();
    if (responsavelUserId == null || responsavelUserId!.isEmpty) {
      map.remove('responsavel_user_id');
    }
    if (autorizacaoAssinadaEm.isEmpty) {
      map.remove('autorizacao_assinada_em');
    }
    return map;
  }

  factory Aluno.fromMap(Map<String, dynamic> map) {
    bool parseBool(dynamic v, {bool fallback = false}) {
      if (v is bool) return v;
      if (v is int) return v == 1;
      return fallback;
    }

    return Aluno(
      id: map['id'] as String,
      nomeCompleto: (map['nome_completo'] as String?) ?? '',
      dataNascimento: DateTime.tryParse(map['data_nascimento'] as String? ?? '') ??
          DateTime(2017, 1, 1),
      turma: Turma.fromCodigo(map['turma'] as String?),
      blocoApto: (map['bloco_apto'] as String?) ?? '',
      escola: (map['escola'] as String?) ?? '',
      serieTurno: (map['serie_turno'] as String?) ?? '',
      tamanhoCamisa: (map['tamanho_camisa'] as String?) ?? 'M',
      jogouOutraEscolinha: parseBool(map['jogou_outra_escolinha']),
      ondeJogou: (map['onde_jogou'] as String?) ?? '',
      fotoBase64: map['foto_base64'] as String?,
      estiloFoto: (map['estilo_foto'] as String?) ?? 'normal',
      responsavelNome: (map['responsavel_nome'] as String?) ?? '',
      responsavelParentesco: (map['responsavel_parentesco'] as String?) ?? 'Mãe',
      responsavelParentescoOutro:
          (map['responsavel_parentesco_outro'] as String?) ?? '',
      whatsapp: (map['whatsapp'] as String?) ?? '',
      outroTelefone: (map['outro_telefone'] as String?) ?? '',
      endereco: (map['endereco'] as String?) ?? '',
      bairro: (map['bairro'] as String?) ?? '',
      temDoenca: parseBool(map['tem_doenca']),
      qualDoenca: (map['qual_doenca'] as String?) ?? '',
      temAlergia: parseBool(map['tem_alergia']),
      qualAlergia: (map['qual_alergia'] as String?) ?? '',
      tomaRemedio: parseBool(map['toma_remedio']),
      qualRemedio: (map['qual_remedio'] as String?) ?? '',
      temAsmaCoracaoConvulsao: parseBool(map['tem_asma_coracao_convulsao']),
      qualAsmaCoracaoConvulsao:
          (map['qual_asma_coracao_convulsao'] as String?) ?? '',
      autistaTdahDeficiencia: parseBool(map['autista_tdah_deficiencia']),
      qualAutistaTdahDeficiencia:
          (map['qual_autista_tdah_deficiencia'] as String?) ?? '',
      cuidadoEspecial: (map['cuidado_especial'] as String?) ?? '',
      tipoSanguineo: (map['tipo_sanguineo'] as String?) ?? '',
      acompanhanteNome: (map['acompanhante_nome'] as String?) ?? '',
      acompanhanteParentesco: (map['acompanhante_parentesco'] as String?) ?? '',
      autorizaTreinosJogos: parseBool(map['autoriza_treinos_jogos'], fallback: true),
      autorizaFotosVideos: parseBool(map['autoriza_fotos_videos'], fallback: true),
      emergenciaNome: (map['emergencia_nome'] as String?) ?? '',
      emergenciaTelefone: (map['emergencia_telefone'] as String?) ?? '',
      estrelasCarteirinhaManual:
          (map['estrelas_carteirinha_manual'] as int?) ?? -1,
      ativo: parseBool(map['ativo'], fallback: true),
      criadoEm: DateTime.tryParse(map['criado_em'] as String? ?? '') ??
          DateTime.now(),
      responsavelUserId: map['responsavel_user_id'] as String?,
      autorizacaoAssinadaEm: (map['autorizacao_assinada_em'] as String?) ?? '',
    );
  }
}
