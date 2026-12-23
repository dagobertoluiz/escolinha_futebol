import 'package:escolinha_futebol/data/demo_wr.dart';
import 'package:escolinha_futebol/marca.dart';
import 'package:escolinha_futebol/models/proximo_treino.dart';
import 'package:escolinha_futebol/models/turma.dart';
import 'package:escolinha_futebol/services/qr_presenca_service.dart';
import 'package:escolinha_futebol/services/whatsapp_service.dart';
import 'package:escolinha_futebol/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Roda duas vezes no CI: sem chave (site oficial) e com MARCA=wr (demo).
void main() {
  test('Sem a chave MARCA o site oficial continua igual', () {
    final treino = ProximoTreino.padrao();
    final msg = WhatsAppService.montarMensagemProximoTreino(treino);
    expect(treino.local, 'Quadra Flor do Ananin');
    expect(msg, startsWith('⚽ *FUTEBOL DA CRIANÇADA — FLOR DO ANANIN* ⚽'));
    expect(msg, endsWith('💚💛'));
    expect(QrPresencaService.prefixo, 'FLOR_ANANIN_ATLETA:');
    expect(AppTheme.verdeEscuro, const Color(0xFF27500A));
  }, skip: Marca.wr);

  test('Com MARCA=wr nada cita a marca original', () {
    final treino = ProximoTreino.padrao();
    final msgs = [
      WhatsAppService.montarMensagemProximoTreino(treino),
      WhatsAppService.montarMensagemInicioTreino(treino),
      WhatsAppService.montarMensagemFimTreino(treino),
    ].join().toUpperCase();
    expect(msgs, contains('WR ESCOLA DE FUTEBOL'));
    expect(msgs, isNot(contains('ANANIN')));
    expect(QrPresencaService.prefixo, 'WR_ATLETA:');
    expect(AppTheme.verdeEscuro, const Color(0xFF052F7A));
  }, skip: !Marca.wr);

  test('Dados fictícios da WR são coerentes', () {
    final agora = DateTime(2026, 12, 23);
    final atletas = DemoWr.alunos(agora);
    final (encontros, registros) = DemoWr.chamadas(agora);
    expect(atletas.map((a) => a.id).toSet().length, atletas.length);
    for (final a in atletas) {
      expect(Turma.sugerirPorIdade(a.idade), a.turma);
    }
    expect(
      atletas.where((a) => a.responsavelUserId == DemoWr.responsavelId).length,
      1,
    );
    expect(encontros, isNotEmpty);
    final ids = encontros.map((e) => e.id).toSet();
    expect(registros.every((r) => ids.contains(r.encontroId)), isTrue);
  });
}
