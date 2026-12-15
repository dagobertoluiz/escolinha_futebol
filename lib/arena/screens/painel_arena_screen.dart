import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/modalidade.dart';
import '../models/registros.dart';
import '../services/arena_regras.dart';
import 'aluno_arena_detail_screen.dart';
import 'chamada_screen.dart';
import 'interessados_screen.dart';

class PainelArenaScreen extends StatelessWidget {
  const PainelArenaScreen({super.key, required this.irPara});
  final ValueChanged<int> irPara;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final hoje = DateTime.now();
    final ativos = p.alunos.where((a) => a.ativo).toList();
    final jiu = ativos.where((a) => a.treinaJiuJitsu).length;
    final func = ativos.where((a) => a.treinaFuncional).length;
    final doMes = p.mensalidadesDoMes(hoje);
    final recebido =
        doMes.where((m) => m.paga).fold<double>(0, (s, m) => s + m.valor);
    final previsto = doMes.fold<double>(0, (s, m) => s + m.valor);
    final aulasMes = p.aulas
        .where((a) => a.data.year == hoje.year && a.data.month == hoje.month)
        .length;
    final turmasHoje = p.turmasDoDia(hoje);
    final prontos = p.prontosParaGraduar;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LarguraMax(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Olá, ${p.config.nomeProfessor.replaceFirst('Prof. ', '')}! 👊',
                style: ArenaTheme.titulo(24),
              ),
              const SizedBox(height: 4),
              Text(
                '${ArenaRegras.formatarData(hoje)} · ${p.config.local}',
                style: const TextStyle(color: ArenaTheme.textoSec),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, c) {
                  final colunas = c.maxWidth >= 800 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: colunas,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: colunas == 4 ? 1.5 : 1.25,
                    children: [
                      IndicadorCard(
                        titulo: 'Alunos ativos',
                        valor: '${ativos.length}',
                        icone: Icons.people,
                        detalhe: 'Jiu-Jitsu $jiu · Funcional $func',
                        onTap: () => irPara(1),
                      ),
                      IndicadorCard(
                        titulo: 'Aulas no mês',
                        valor: '$aulasMes',
                        icone: Icons.fact_check,
                        cor: ArenaTheme.marinho,
                        detalhe: 'chamadas registradas',
                        onTap: () => irPara(3),
                      ),
                      IndicadorCard(
                        titulo: 'Recebido no mês',
                        valor: ArenaRegras.formatarMoeda(recebido),
                        icone: Icons.payments,
                        cor: const Color(0xFF2E7D32),
                        detalhe:
                            'de ${ArenaRegras.formatarMoeda(previsto)} previstos',
                        onTap: () => irPara(4),
                      ),
                      IndicadorCard(
                        titulo: 'Em atraso',
                        valor: '${p.emAtraso.length}',
                        icone: Icons.warning_amber_rounded,
                        cor: p.emAtraso.isEmpty
                            ? ArenaTheme.textoSec
                            : ArenaTheme.vermelho,
                        detalhe: 'mensalidades vencidas',
                        onTap: () => irPara(4),
                      ),
                    ],
                  );
                },
              ),
              SecaoTitulo('Aulas de hoje'),
              if (turmasHoje.isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.event_busy),
                    title: const Text('Nenhuma turma na grade de hoje.'),
                    trailing: TextButton(
                      onPressed: () => irPara(2),
                      child: const Text('Ver grade'),
                    ),
                  ),
                )
              else
                ...turmasHoje.map((t) {
                  final feita = p.aulaDe(t.id, hoje);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: t.modalidade.cor.withValues(alpha: 0.12),
                          child: Icon(t.modalidade.icone, color: t.modalidade.cor),
                        ),
                        title: Text(t.nome),
                        subtitle: Text(
                          '${t.horarioTexto} · ${p.alunosDaTurma(t).length} aluno(s)'
                          '${feita != null ? ' · ${feita.presentes.length} presentes' : ''}',
                        ),
                        trailing: FilledButton.tonal(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChamadaScreen(
                                turmaInicial: t,
                                diaInicial: hoje,
                                comAppBar: true,
                              ),
                            ),
                          ),
                          child: Text(feita == null ? 'Fazer chamada' : 'Editar'),
                        ),
                      ),
                    ),
                  );
                }),
              if (p.interessadosNovos > 0) ...[
                SecaoTitulo('Novos interessados'),
                Card(
                  color: ArenaTheme.douradoClaro,
                  child: ListTile(
                    leading: const Icon(Icons.person_add_alt_1),
                    title: Text(
                      '${p.interessadosNovos} pedido(s) de aula experimental',
                    ),
                    subtitle: const Text('Responda pelo WhatsApp em 1 toque.'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const InteressadosScreen()),
                    ),
                  ),
                ),
              ],
              SecaoTitulo('Prontos para graduar (Jiu-Jitsu)'),
              if (prontos.isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.military_tech_outlined),
                    title: Text(
                      'Ninguém atingiu ${p.config.aulasParaGrau} aulas desde a última graduação.',
                    ),
                    subtitle: const Text('A meta pode ser ajustada em Configurações.'),
                  ),
                )
              else
                ...prontos.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: FaixaVisual(
                          faixa: a.faixa,
                          graus: a.graus,
                          largura: 64,
                          altura: 14,
                        ),
                        title: Text(a.nome),
                        subtitle: Text(
                          '${p.aulasDesdeGraduacao(a)} aulas desde a última graduação',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AlunoArenaDetailScreen(alunoId: a.id),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              SecaoTitulo('Resumo por modalidade'),
              Row(
                children: [
                  for (final m in Modalidade.values)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: m == Modalidade.jiuJitsu ? 6 : 0,
                          left: m == Modalidade.funcional ? 6 : 0,
                        ),
                        child: _ResumoModalidade(modalidade: m),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResumoModalidade extends StatelessWidget {
  const _ResumoModalidade({required this.modalidade});
  final Modalidade modalidade;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final turmas = p.turmas.where((t) => t.modalidade == modalidade).toList();
    final ids = turmas.map((t) => t.id).toSet();
    final hoje = DateTime.now();
    final aulasMes = p.aulas.where((a) =>
        ids.contains(a.turmaId) &&
        a.data.year == hoje.year &&
        a.data.month == hoje.month);
    final presencas =
        aulasMes.fold<int>(0, (s, a) => s + a.presentes.length);
    final media = aulasMes.isEmpty ? 0 : (presencas / aulasMes.length).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModalidadeChip(modalidade),
            const SizedBox(height: 10),
            Text('${turmas.length} turma(s) na grade'),
            Text('${aulasMes.length} aula(s) no mês'),
            Text('Média de $media aluno(s) por aula'),
          ],
        ),
      ),
    );
  }
}

/// Usado por outras telas para mostrar status da mensalidade.
Color corStatus(StatusMensalidade s) {
  switch (s) {
    case StatusMensalidade.paga:
      return const Color(0xFF2E7D32);
    case StatusMensalidade.emAberto:
      return ArenaTheme.dourado;
    case StatusMensalidade.atrasada:
      return ArenaTheme.vermelho;
  }
}

String textoStatus(StatusMensalidade s) {
  switch (s) {
    case StatusMensalidade.paga:
      return 'Paga';
    case StatusMensalidade.emAberto:
      return 'Em aberto';
    case StatusMensalidade.atrasada:
      return 'Atrasada';
  }
}
