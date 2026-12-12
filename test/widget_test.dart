import 'dart:async';

import 'package:escolinha_futebol/models/aluno.dart';
import 'package:escolinha_futebol/models/encontro.dart';
import 'package:escolinha_futebol/models/estilo_foto.dart';
import 'package:escolinha_futebol/models/material_item.dart';
import 'package:escolinha_futebol/models/papel_usuario.dart';
import 'package:escolinha_futebol/models/proximo_treino.dart';
import 'package:escolinha_futebol/models/turma.dart';
import 'package:escolinha_futebol/models/visitante_treino.dart';
import 'package:escolinha_futebol/providers/escolinha_provider.dart';
import 'package:escolinha_futebol/services/cloud_sync_service.dart';
import 'package:escolinha_futebol/services/qr_presenca_service.dart';
import 'package:escolinha_futebol/services/whatsapp_service.dart';
import 'package:escolinha_futebol/widgets/field_background.dart';
import 'package:escolinha_futebol/widgets/landing/landing_conteudo.dart';
import 'package:escolinha_futebol/widgets/landing/landing_tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('Sugere turma correta pela faixa etária', () {
    expect(Turma.sugerirPorIdade(6), Turma.sub7);
    expect(Turma.sugerirPorIdade(7), Turma.sub7);
    expect(Turma.sugerirPorIdade(10), Turma.sub11);
    expect(Turma.sugerirPorIdade(11), Turma.sub11);
    expect(Turma.sugerirPorIdade(13), Turma.sub14);
  });

  test('Resolve estilos animados de foto corretamente', () {
    expect(EstiloFoto.fromCodigo('free_fire'), EstiloFoto.freeFire);
    expect(EstiloFoto.fromCodigo('gta_6'), EstiloFoto.gta6);
    expect(EstiloFoto.fromCodigo('estrela_pop'), EstiloFoto.estrelaPop);
    expect(EstiloFoto.fromCodigo('desconhecido'), EstiloFoto.normal);
  });

  test('Gera e extrai payload de QR Code de presença', () {
    final aluno = Aluno(
      id: 'aluno_123',
      nomeCompleto: 'Lucas Teste',
      dataNascimento: DateTime(2018, 5, 10),
      turma: Turma.sub7,
      criadoEm: DateTime(2026, 1, 1),
    );
    final payload = QrPresencaService.gerarPayload(aluno);
    expect(payload, 'FLOR_ANANIN_ATLETA:aluno_123');
    expect(QrPresencaService.extrairAlunoId(payload), 'aluno_123');
    expect(QrPresencaService.extrairAlunoId('aluno_123'), 'aluno_123');
    expect(QrPresencaService.extrairAlunoId('   '), isNull);
  });

  test('Formata horários de entrada e saída corretamente', () {
    expect(
      RegistroFrequencia.formatarHora('2026-12-04T16:05:00.000'),
      '16:05',
    );
    expect(RegistroFrequencia.formatarHora(null), isNull);
  });

  test('Calcula quantidade disponível de material corretamente', () {
    final coletes = MaterialItem(
      id: 'mat_1',
      nome: 'Coletes Verdes',
      categoria: CategoriaMaterial.coletes,
      quantidadeTotal: 12,
      quantidadeEmUso: 5,
      atualizadoEm: DateTime(2026, 12, 4),
    );
    expect(coletes.quantidadeDisponivel, 7);
    expect(coletes.copyWith(quantidadeEmUso: 20).quantidadeEmUso, 12);
  });

  test('Serializa e formata Próximo Treino com data, início e fim', () {
    final treino = ProximoTreino(
      data: DateTime(2026, 12, 5), // Sábado
      horaInicio: '15:30',
      horaFim: '17:00',
      turmas: 'Sub-7 / Sub-11',
      local: 'Quadra Flor do Ananin',
      observacao: 'Trazer garrafinha',
    );
    expect(treino.dataFormatada, 'Sábado, 05/12/2026');
    expect(treino.horarioFormatado, '15:30 – 17:00');

    final restaurado = ProximoTreino.fromJson(treino.toJson());
    expect(restaurado.dataFormatada, 'Sábado, 05/12/2026');
    expect(restaurado.horaInicio, '15:30');
    expect(restaurado.horaFim, '17:00');
    expect(restaurado.turmas, 'Sub-7 / Sub-11');
    expect(restaurado.observacao, 'Trazer garrafinha');

    final msg = WhatsAppService.montarMensagemProximoTreino(restaurado);
    expect(msg, contains('15:30 às 17:00'));
    expect(msg, contains('Sábado, 05/12/2026'));
  });

  test('Limpa espaços e aspas acidentais de segredos do Supabase', () {
    expect(
      CloudSyncService.limparSegredo('  "sb_publishable_abc123" \n'),
      'sb_publishable_abc123',
    );
    expect(
      CloudSyncService.limparSegredo("'https://exemplo.supabase.co'"),
      'https://exemplo.supabase.co',
    );
  });

  test('Traduz erros reais de login do Supabase com clareza', () {
    expect(
      CloudSyncService.descreverErroAutenticacao(
        const AuthException('Invalid API key', statusCode: '401'),
      ),
      contains('SUPABASE_ANON_KEY'),
    );
    expect(
      CloudSyncService.descreverErroAutenticacao(
        const AuthException('Invalid login credentials', statusCode: '400'),
      ),
      contains('E-mail ou senha incorretos'),
    );
    expect(
      CloudSyncService.descreverErroAutenticacao(
        const AuthException('Email not confirmed', statusCode: '400'),
      ),
      contains('Auto Confirm User'),
    );
    expect(
      CloudSyncService.descreverErroAutenticacao(
        TimeoutException('Tempo esgotado'),
      ),
      contains('Tempo limite excedido'),
    );
    expect(
      CloudSyncService.descreverErroAutenticacao(
        Exception('ClientException: Failed to fetch'),
      ),
      contains('Sem conexão com a internet'),
    );
    expect(
      CloudSyncService.descreverErroAutenticacao(
        const AuthException('User already registered', statusCode: '422'),
      ),
      contains('já possui conta'),
    );
  });

  test('Resolve papéis de acesso e serializa vínculo do responsável no Aluno', () {
    expect(PapelUsuario.fromCodigo('monitor'), PapelUsuario.monitor);
    expect(PapelUsuario.fromCodigo('admin'), PapelUsuario.monitor);
    expect(PapelUsuario.fromCodigo('responsavel'), PapelUsuario.responsavel);
    expect(PapelUsuario.fromCodigo(null), PapelUsuario.responsavel);

    final aluno = Aluno(
      id: 'aluno_pai_1',
      nomeCompleto: 'Pedro Silva',
      dataNascimento: DateTime(2017, 3, 15),
      turma: Turma.sub11,
      criadoEm: DateTime(2026, 12, 5),
      responsavelUserId: 'uuid-pai-123',
      autorizacaoAssinadaEm: '2026-12-05T06:00:00.000',
    );
    final cloud = aluno.toCloudMap();
    expect(cloud['responsavel_user_id'], 'uuid-pai-123');
    expect(cloud['autorizacao_assinada_em'], '2026-12-05T06:00:00.000');

    final restaurado = Aluno.fromMap(cloud);
    expect(restaurado.responsavelUserId, 'uuid-pai-123');
    expect(restaurado.autorizacaoAssinadaEm, '2026-12-05T06:00:00.000');
  });

  test('Calcula cronômetro regressivo e mensagens de início e fim do treino', () {
    expect(ProximoTreino.calcularDuracaoMinutos('17:00', '19:00'), 120);
    expect(ProximoTreino.formatarContagem(const Duration(hours: 1, minutes: 5, seconds: 9)), '01:05:09');

    final inicio = DateTime(2026, 12, 6, 17, 0, 0);
    final treino = ProximoTreino(
      data: DateTime(2026, 12, 6),
      horaInicio: '17:00',
      horaFim: '19:00',
      turmas: 'Sub-7 / Sub-11 / Sub-14',
      local: 'Quadra Flor do Ananin',
      status: StatusTreino.emAndamento,
      iniciadoEm: inicio,
      duracaoMinutos: 120,
    );

    final meio = inicio.add(const Duration(minutes: 30));
    expect(treino.tempoRestante(meio), const Duration(minutes: 90));
    expect(treino.tempoEsgotado(meio), isFalse);
    expect(treino.progresso(meio), closeTo(0.25, 0.001));

    final fim = inicio.add(const Duration(minutes: 120));
    expect(treino.tempoRestante(fim), Duration.zero);
    expect(treino.tempoEsgotado(fim), isTrue);

    final restaurado = ProximoTreino.fromJson(treino.toJson());
    expect(restaurado.status, StatusTreino.emAndamento);
    expect(restaurado.duracaoEfetivaMinutos, 120);

    final msgInicio = WhatsAppService.montarMensagemInicioTreino(restaurado);
    expect(msgInicio, contains('TREINO INICIADO AGORA'));
    expect(msgInicio, contains('2h'));

    final encerrado = restaurado.copyWith(
      status: StatusTreino.encerrado,
      encerradoEm: fim,
    );
    final msgFim = WhatsAppService.montarMensagemFimTreino(encerrado);
    expect(msgFim, contains('TREINO ENCERRADO (19:00)'));
    expect(msgFim, contains('buscar a criançada'));
  });

  test('Resolve estilos de fundo animado e estático corretamente', () {
    expect(FieldStyle.fromCodigo(null), FieldStyle.jogoSuave);
    expect(FieldStyle.fromCodigo('jogo_suave').animar, isTrue);
    expect(FieldStyle.fromCodigo('jogo_gramado').escuro, isTrue);
    expect(FieldStyle.fromCodigo('suave').animar, isFalse);
    expect(FieldStyle.fromCodigo('nenhum').animar, isFalse);
  });

  test('Valida configuração do slideshow do Hero da página inicial', () {
    expect(LandingHeroConfig.backgroundImages.length, 4);
    expect(LandingHeroConfig.slideDuration, const Duration(seconds: 6));
    expect(LandingHeroConfig.totalDuration, const Duration(seconds: 24));
  });

  test('Serializa visitante do treino e monta avisos WhatsApp de entrada', () {
    final v = VisitanteTreino(
      id: 'vis_1',
      nome: 'João Miguel',
      turma: Turma.sub7,
      responsavelNome: 'Maria',
      whatsapp: '91999990000',
      dataDia: VisitanteTreino.chaveDia(DateTime(2026, 12, 6)),
      horaEntrada: '17:05',
    );
    expect(v.dataDia, '2026-12-06');

    final lista = VisitanteTreino.decodeLista(VisitanteTreino.encodeLista([v]));
    expect(lista.length, 1);
    expect(lista.first.nome, 'João Miguel');
    expect(lista.first.turma, Turma.sub7);

    final msgGrupo = WhatsAppService.montarMensagemEntradaGrupo(
      nomeCrianca: v.nome,
      turmaLabel: v.turma.label,
      horaEntrada: v.horaEntrada,
      ehVisitante: true,
    );
    expect(msgGrupo, contains('João Miguel'));
    expect(msgGrupo, contains('17:05'));
    expect(msgGrupo, contains('Visitante'));

    final msgPais = WhatsAppService.montarMensagemEntradaResponsavelLivre(
      nomeCrianca: v.nome,
      turmaLabel: v.turma.label,
      horaEntrada: v.horaEntrada,
      responsavelNome: v.responsavelNome,
    );
    expect(msgPais, contains('Maria'));
    expect(msgPais, contains('ENTRADA'));
  });

  test('Valida constantes econômicas de sincronização e inatividade', () {
    expect(EscolinhaProvider.intervaloBackupSync, const Duration(minutes: 10));
    expect(EscolinhaProvider.tempoMaximoInatividade, const Duration(hours: 2));
  });

  test('Calcula contagem regressiva até o início agendado do próximo treino', () {
    final treino = ProximoTreino(
      data: DateTime(2026, 12, 6),
      horaInicio: '17:00',
      horaFim: '19:00',
      turmas: 'Sub-7 / Sub-11 / Sub-14',
      local: 'Quadra Flor do Ananin',
    );
    expect(treino.inicio, DateTime(2026, 12, 6, 17, 0));

    final antes = DateTime(2026, 12, 6, 13, 42, 11);
    final falta = treino.tempoAteInicio(antes);
    expect(falta, const Duration(hours: 3, minutes: 17, seconds: 49));
    expect(ProximoTreino.formatarContagem(falta), '03:17:49');

    expect(treino.tempoAteInicio(DateTime(2026, 12, 6, 17, 0)), Duration.zero);
    expect(treino.tempoAteInicio(DateTime(2026, 12, 6, 17, 5)), Duration.zero);
  });

  test('Página pública esconde informações ainda não preenchidas', () {
    expect(LandingConteudo.temTexto(null), isFalse);
    expect(LandingConteudo.temTexto('   '), isFalse);
    expect(LandingConteudo.temTexto('Sábados'), isTrue);

    for (final p in LandingConteudo.perguntasVisiveis) {
      expect(LandingConteudo.temTexto(p.resposta), isTrue);
    }
    for (final h in LandingConteudo.horariosPreenchidos) {
      expect(LandingConteudo.temTexto(h.horario), isTrue);
    }
    expect(
      LandingConteudo.perguntasVisiveis.map((p) => p.pergunta),
      contains('Precisa pagar mensalidade?'),
    );
  });

  test('Evento em destaque some no dia seguinte', () {
    final evento = EventoDestaque(
      titulo: 'Festa',
      data: DateTime(2026, 12, 20),
      dataTexto: 'Domingo, 20 de dezembro',
      local: 'Quadra',
      descricao: 'Lanche coletivo',
    );
    expect(evento.visivelEm(DateTime(2026, 12, 12, 9)), isTrue);
    expect(evento.visivelEm(DateTime(2026, 12, 20, 23, 59)), isTrue);
    expect(evento.visivelEm(DateTime(2026, 12, 21)), isFalse);
  });
}
