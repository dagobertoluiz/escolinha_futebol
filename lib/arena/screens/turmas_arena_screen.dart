import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/modalidade.dart';
import '../models/turma_arena.dart';

class TurmasArenaScreen extends StatelessWidget {
  const TurmasArenaScreen({super.key});

  /// Grade inicial sugerida (o professor ajusta horários depois).
  static List<TurmaArena> gradeSugerida() => [
        TurmaArena(
          id: ArenaProvider.novoId('turma'),
          nome: 'Jiu-Jitsu Kids',
          modalidade: Modalidade.jiuJitsu,
          diasSemana: const [2, 4],
          horaInicio: '18:00',
          horaFim: '19:00',
          publico: 'Crianças de 5 a 12 anos',
        ),
        TurmaArena(
          id: ArenaProvider.novoId('turma'),
          nome: 'Jiu-Jitsu Adulto',
          modalidade: Modalidade.jiuJitsu,
          diasSemana: const [2, 4],
          horaInicio: '19:00',
          horaFim: '20:30',
          publico: 'A partir de 13 anos',
        ),
        TurmaArena(
          id: ArenaProvider.novoId('turma'),
          nome: 'Funcional Manhã',
          modalidade: Modalidade.funcional,
          diasSemana: const [1, 3, 5],
          horaInicio: '06:30',
          horaFim: '07:30',
          publico: 'Adultos',
        ),
        TurmaArena(
          id: ArenaProvider.novoId('turma'),
          nome: 'Funcional Noite',
          modalidade: Modalidade.funcional,
          diasSemana: const [1, 3, 5],
          horaInicio: '19:00',
          horaFim: '20:00',
          publico: 'Adultos',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => editarTurma(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova turma'),
      ),
      body: p.turmas.isEmpty
          ? EstadoVazio(
              icone: Icons.calendar_month_outlined,
              mensagem:
                  'Nenhuma turma na grade.\nCrie uma a uma ou comece com a grade sugerida '
                  '(Kids, Adulto e Funcional) e ajuste os horários.',
              acao: FilledButton.icon(
                onPressed: () async {
                  for (final t in gradeSugerida()) {
                    await p.salvarTurma(t);
                  }
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Usar grade sugerida'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                LarguraMax(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final m in Modalidade.values) ...[
                        SecaoTitulo(m.label),
                        ...p.turmas.where((t) => t.modalidade == m).map(
                              (t) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Card(
                                  child: ListTile(
                                    onTap: () => editarTurma(context, turma: t),
                                    leading: CircleAvatar(
                                      backgroundColor: m.cor.withValues(alpha: 0.12),
                                      child: Icon(m.icone, color: m.cor),
                                    ),
                                    title: Text(
                                      t.nome,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        decoration: t.ativa
                                            ? null
                                            : TextDecoration.lineThrough,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${t.diasTexto} · ${t.horarioTexto}\n'
                                      '${t.publico.isEmpty ? '' : '${t.publico} · '}'
                                      '${p.alunosDaTurma(t).length}/${t.vagas} alunos',
                                    ),
                                    isThreeLine: true,
                                    trailing: const Icon(Icons.edit_outlined),
                                  ),
                                ),
                              ),
                            ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  static Future<void> editarTurma(BuildContext context, {TurmaArena? turma}) async {
    final p = context.read<ArenaProvider>();
    final nome = TextEditingController(text: turma?.nome ?? '');
    final publico = TextEditingController(text: turma?.publico ?? '');
    final vagas = TextEditingController(text: '${turma?.vagas ?? 20}');
    final local = TextEditingController(text: turma?.local ?? 'Arena coberta');
    var modalidade = turma?.modalidade ?? Modalidade.jiuJitsu;
    final dias = {...?turma?.diasSemana};
    var inicio = _parse(turma?.horaInicio ?? '19:00');
    var fim = _parse(turma?.horaFim ?? '20:00');
    var ativa = turma?.ativa ?? true;

    final acao = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          Future<void> hora(bool ehInicio) async {
            final t = await showTimePicker(
              context: ctx,
              initialTime: ehInicio ? inicio : fim,
            );
            if (t != null) setD(() => ehInicio ? inicio = t : fim = t);
          }

          return AlertDialog(
            title: Text(turma == null ? 'Nova turma' : 'Editar turma'),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<Modalidade>(
                      segments: [
                        for (final m in Modalidade.values)
                          ButtonSegment(
                            value: m,
                            icon: Icon(m.icone),
                            label: Text(m.label),
                          ),
                      ],
                      selected: {modalidade},
                      onSelectionChanged: (s) => setD(() => modalidade = s.first),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nome,
                      decoration: const InputDecoration(
                        labelText: 'Nome da turma',
                        hintText: 'Ex.: Jiu-Jitsu Kids',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Dias da semana'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (var d = 1; d <= 7; d++)
                          FilterChip(
                            label: Text(TurmaArena.nomesDias[d - 1]),
                            selected: dias.contains(d),
                            onSelected: (v) =>
                                setD(() => v ? dias.add(d) : dias.remove(d)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => hora(true),
                            child: Text('Início ${_fmt(inicio)}'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => hora(false),
                            child: Text('Fim ${_fmt(fim)}'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: publico,
                      decoration: const InputDecoration(
                        labelText: 'Público',
                        hintText: 'Ex.: Crianças de 5 a 12 anos',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: vagas,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Vagas'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: local,
                            decoration: const InputDecoration(labelText: 'Local'),
                          ),
                        ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Turma ativa'),
                      value: ativa,
                      onChanged: (v) => setD(() => ativa = v),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              if (turma != null)
                TextButton(
                  onPressed: () => Navigator.pop(ctx, 'excluir'),
                  style: TextButton.styleFrom(foregroundColor: ArenaTheme.vermelho),
                  child: const Text('Excluir'),
                ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  if (nome.text.trim().isEmpty || dias.isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text('Informe o nome e ao menos um dia da semana.'),
                      ),
                    );
                    return;
                  }
                  Navigator.pop(ctx, 'salvar');
                },
                child: const Text('Salvar'),
              ),
            ],
          );
        },
      ),
    );

    if (acao == 'salvar') {
      await p.salvarTurma(
        TurmaArena(
          id: turma?.id ?? ArenaProvider.novoId('turma'),
          nome: nome.text.trim(),
          modalidade: modalidade,
          diasSemana: dias.toList()..sort(),
          horaInicio: _fmt(inicio),
          horaFim: _fmt(fim),
          publico: publico.text.trim(),
          vagas: int.tryParse(vagas.text.trim()) ?? 20,
          local: local.text.trim(),
          ativa: ativa,
        ),
      );
    } else if (acao == 'excluir' && turma != null) {
      await p.excluirTurma(turma.id);
    }
    for (final c in [nome, publico, vagas, local]) {
      c.dispose();
    }
  }

  static TimeOfDay _parse(String s) {
    final partes = s.split(':');
    return TimeOfDay(
      hour: int.tryParse(partes.first) ?? 19,
      minute: partes.length > 1 ? int.tryParse(partes[1]) ?? 0 : 0,
    );
  }

  static String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
