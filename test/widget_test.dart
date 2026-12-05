import 'dart:async';

import 'package:escolinha_futebol/models/aluno.dart';
import 'package:escolinha_futebol/models/encontro.dart';
import 'package:escolinha_futebol/models/estilo_foto.dart';
import 'package:escolinha_futebol/models/material_item.dart';
import 'package:escolinha_futebol/models/papel_usuario.dart';
import 'package:escolinha_futebol/models/proximo_treino.dart';
import 'package:escolinha_futebol/models/turma.dart';
import 'package:escolinha_futebol/services/cloud_sync_service.dart';
import 'package:escolinha_futebol/services/qr_presenca_service.dart';
import 'package:escolinha_futebol/services/whatsapp_service.dart';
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
}
