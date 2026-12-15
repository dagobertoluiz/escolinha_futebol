import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/whatsapp_service.dart';
import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/aluno_arena.dart';
import '../models/faixa.dart';
import '../models/registros.dart';
import '../models/turma_arena.dart';
import '../services/arena_regras.dart';
import 'aluno_arena_form_screen.dart';
import 'painel_arena_screen.dart' show corStatus, textoStatus;

class AlunoArenaDetailScreen extends StatelessWidget {
  const AlunoArenaDetailScreen({super.key, required this.alunoId});
  final String alunoId;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final a = p.alunosPorId[alunoId];
    if (a == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EstadoVazio(
          icone: Icons.person_off,
          mensagem: 'Aluno não encontrado (pode ter sido excluído).',
        ),
      );
    }
    final hoje = DateTime.now();
    final grads = p.graduacoesDe(a.id);
    final mens = p.mensalidadesDe(a.id);
    final presencasMes = ArenaRegras.presencasNoMes(a.id, p.aulas, hoje);
    final totalPresencas =
        p.aulas.where((x) => x.presentes.contains(a.id)).length;
    final turmas = a.turmaIds
        .map((id) => p.turmasPorId[id])
        .whereType<TurmaArena>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(a.primeiroNome),
        actions: [
          IconButton(
            tooltip: 'Editar cadastro',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AlunoArenaFormScreen(aluno: a)),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'excluir') {
                final ok = await _confirmar(
                  context,
                  'Excluir ${a.nome}?',
                  'O cadastro some da lista. Prefira "inativar" se o aluno '
                      'apenas parou de treinar — assim o histórico fica guardado.',
                );
                if (ok && context.mounted) {
                  await p.excluirAluno(a.id);
                  if (context.mounted) Navigator.of(context).pop();
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'excluir', child: Text('Excluir aluno')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LarguraMax(
            max: 820,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.nome, style: ArenaTheme.titulo(22)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final m in a.modalidades) ModalidadeChip(m),
                            if (a.idade != null) Chip(label: Text('${a.idade} anos')),
                            if (a.blocoApto.isNotEmpty)
                              Chip(label: Text(a.blocoApto)),
                            if (!a.ativo)
                              const Chip(label: Text('INATIVO')),
                          ],
                        ),
                        if (a.treinaJiuJitsu) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              FaixaVisual(faixa: a.faixa, graus: a.graus, largura: 150, altura: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  Faixa.descrever(a.faixa, a.graus),
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (a.temRestricaoSaude) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: ArenaTheme.vermelho.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '⚠️ Saúde: ${a.restricaoSaude.isEmpty ? 'possui restrição' : a.restricaoSaude}',
                              style: const TextStyle(color: ArenaTheme.vermelho),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (a.whatsapp.isNotEmpty)
                              FilledButton.icon(
                                onPressed: () => WhatsAppService.abrirConversa(
                                  telefone: a.whatsapp,
                                  mensagem: 'Olá, ${a.menorDeIdade && a.responsavelNome.isNotEmpty ? a.responsavelNome.split(' ').first : a.primeiroNome}! ',
                                ),
                                icon: const Icon(Icons.chat),
                                label: const Text('WhatsApp'),
                              ),
                            if (a.treinaJiuJitsu)
                              FilledButton.tonalIcon(
                                onPressed: () => _graduar(context, a),
                                icon: const Icon(Icons.military_tech),
                                label: const Text('Graduar'),
                              ),
                            if (a.contatoEmergenciaTelefone.isNotEmpty)
                              OutlinedButton.icon(
                                onPressed: () => WhatsAppService.ligarTelefone(
                                  a.contatoEmergenciaTelefone,
                                ),
                                icon: const Icon(Icons.emergency),
                                label: Text(
                                  'Emergência: ${a.contatoEmergenciaNome.isEmpty ? a.contatoEmergenciaTelefone : a.contatoEmergenciaNome}',
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: IndicadorCard(
                        titulo: 'Aulas no mês',
                        valor: '$presencasMes',
                        icone: Icons.event_available,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: IndicadorCard(
                        titulo: a.treinaJiuJitsu ? 'Desde a graduação' : 'Total de aulas',
                        valor: a.treinaJiuJitsu
                            ? '${p.aulasDesdeGraduacao(a)}/${p.config.aulasParaGrau}'
                            : '$totalPresencas',
                        icone: a.treinaJiuJitsu ? Icons.military_tech : Icons.timeline,
                        cor: ArenaTheme.marinho,
                      ),
                    ),
                  ],
                ),
                SecaoTitulo('Cadastro'),
                Card(
                  child: Column(
                    children: [
                      _info('WhatsApp', a.whatsapp),
                      _info('E-mail', a.email),
                      if (a.menorDeIdade) _info('Responsável', a.responsavelNome),
                      _info(
                        'Nascimento',
                        a.dataNascimento == null
                            ? ''
                            : ArenaRegras.formatarData(a.dataNascimento!),
                      ),
                      _info('Início', ArenaRegras.formatarData(a.dataInicio)),
                      _info(
                        'Turmas',
                        turmas.isEmpty
                            ? 'Nenhuma turma vinculada'
                            : turmas
                                .map((t) => '${t.nome} (${t.diasTexto} ${t.horaInicio})')
                                .join('\n'),
                      ),
                      _info('Plano', '${a.plano.label} · vence dia ${a.diaVencimento}'),
                      if (a.treinaFuncional) _info('Objetivo', a.objetivo),
                      _info('Observações', a.observacoes),
                    ],
                  ),
                ),
                if (a.treinaJiuJitsu) ...[
                  SecaoTitulo('Histórico de graduações'),
                  if (grads.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.history),
                        title: Text('Nenhuma graduação registrada ainda.'),
                      ),
                    )
                  else
                    Card(
                      child: Column(
                        children: [
                          for (final g in grads)
                            ListTile(
                              leading: FaixaVisual(
                                faixa: g.faixaNova,
                                graus: g.grausNovo,
                                largura: 56,
                                altura: 12,
                              ),
                              title: Text(
                                g.trocouFaixa
                                    ? 'Faixa ${g.faixaNova.label}'
                                    : '${g.grausNovo}º grau na ${g.faixaNova.label}',
                              ),
                              subtitle: Text(
                                '${ArenaRegras.formatarData(g.data)}'
                                '${g.observacao.isEmpty ? '' : ' · ${g.observacao}'}',
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
                SecaoTitulo('Mensalidades'),
                if (mens.isEmpty)
                  const Card(
                    child: ListTile(
                      leading: Icon(Icons.receipt_long),
                      title: Text('Nenhuma mensalidade gerada.'),
                      subtitle: Text('Gere as do mês na aba Financeiro.'),
                    ),
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (final m in mens) _linhaMensalidade(context, p, a, m),
                      ],
                    ),
                  ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(String rotulo, String valor) {
    if (valor.trim().isEmpty) return const SizedBox.shrink();
    return ListTile(
      dense: true,
      title: Text(rotulo, style: const TextStyle(color: ArenaTheme.textoSec)),
      subtitle: Text(valor, style: const TextStyle(fontSize: 15, color: ArenaTheme.texto)),
    );
  }

  Widget _linhaMensalidade(
    BuildContext context,
    ArenaProvider p,
    AlunoArena a,
    Mensalidade m,
  ) {
    final st = m.statusEm(DateTime.now());
    final partes = m.competencia.split('-');
    final mesNome = partes.length == 2
        ? '${ArenaRegras.nomesMeses[int.parse(partes[1]) - 1]}/${partes[0]}'
        : m.competencia;
    return ListTile(
      title: Text(mesNome),
      subtitle: Text(
        '${ArenaRegras.formatarMoeda(m.valor)} · vence ${ArenaRegras.formatarData(m.vencimento)}'
        '${m.paga ? ' · pago em ${ArenaRegras.formatarData(m.pagoEm!)} (${m.formaPagamento})' : ''}',
      ),
      trailing: Text(
        textoStatus(st),
        style: TextStyle(color: corStatus(st), fontWeight: FontWeight.w700),
      ),
    );
  }

  Future<void> _graduar(BuildContext context, AlunoArena a) async {
    final p = context.read<ArenaProvider>();
    var faixa = a.faixa;
    var graus = a.graus;
    // Sugestão automática: mais um grau; com 4 graus, próxima faixa.
    if (graus < Faixa.maxGraus) {
      graus++;
    } else {
      faixa = a.faixa.proxima(crianca: (a.idade ?? 18) < 16);
      graus = 0;
    }
    var data = DateTime.now();
    final obs = TextEditingController();
    final faixas = Faixa.paraIdade(a.idade ?? 18);
    if (!faixas.contains(faixa)) faixas.add(faixa);

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text('Graduar ${a.primeiroNome}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Atual: ${Faixa.descrever(a.faixa, a.graus)}'),
                const SizedBox(height: 16),
                DropdownButtonFormField<Faixa>(
                  initialValue: faixa,
                  decoration: const InputDecoration(labelText: 'Nova faixa'),
                  items: [
                    for (final f in faixas)
                      DropdownMenuItem(value: f, child: Text(f.label)),
                  ],
                  onChanged: (f) => setD(() => faixa = f ?? faixa),
                ),
                const SizedBox(height: 12),
                const Text('Graus'),
                Slider(
                  value: graus.toDouble(),
                  min: 0,
                  max: Faixa.maxGraus.toDouble(),
                  divisions: Faixa.maxGraus,
                  label: '$graus',
                  onChanged: (v) => setD(() => graus = v.round()),
                ),
                Center(child: FaixaVisual(faixa: faixa, graus: graus, largura: 160, altura: 22)),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: data,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setD(() => data = d);
                  },
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text('Data: ${ArenaRegras.formatarData(data)}'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: obs,
                  decoration: const InputDecoration(
                    labelText: 'Observação (opcional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Registrar graduação'),
            ),
          ],
        ),
      ),
    );
    if (confirmado == true) {
      await p.graduar(
        a,
        novaFaixa: faixa,
        novosGraus: graus,
        data: data,
        observacao: obs.text.trim(),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Parabéns, ${a.primeiroNome}! 🥋 ${Faixa.descrever(faixa, graus)}')),
        );
      }
    }
    obs.dispose();
  }
}

Future<bool> _confirmar(BuildContext context, String titulo, String texto) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Text(texto),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: ArenaTheme.vermelho),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  return r ?? false;
}
