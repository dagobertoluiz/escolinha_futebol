import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/aluno_arena.dart';
import '../models/faixa.dart';
import '../models/turma_arena.dart';
import '../services/arena_regras.dart';

/// Chamada da aula: escolhe turma + dia e marca quem veio.
/// Analogia: é a lista de presença em papel, só que já soma as aulas
/// de cada aluno para a próxima graduação.
class ChamadaScreen extends StatefulWidget {
  const ChamadaScreen({
    super.key,
    this.turmaInicial,
    this.diaInicial,
    this.comAppBar = false,
  });

  final TurmaArena? turmaInicial;
  final DateTime? diaInicial;
  final bool comAppBar;

  @override
  State<ChamadaScreen> createState() => _ChamadaScreenState();
}

class _ChamadaScreenState extends State<ChamadaScreen> {
  TurmaArena? _turma;
  late DateTime _dia;
  Set<String> _presentes = {};
  bool _mostrarTodosDaModalidade = false;
  bool _alterado = false;

  @override
  void initState() {
    super.initState();
    _dia = widget.diaInicial ?? DateTime.now();
    final p = context.read<ArenaProvider>();
    _turma = widget.turmaInicial ??
        (p.turmasDoDia(_dia).isNotEmpty
            ? p.turmasDoDia(_dia).first
            : (p.turmas.isNotEmpty ? p.turmas.first : null));
    _carregar();
  }

  void _carregar() {
    final t = _turma;
    if (t == null) return;
    final aula = context.read<ArenaProvider>().aulaDe(t.id, _dia);
    _presentes = {...?aula?.presentes};
    _alterado = false;
  }

  Future<void> _salvar() async {
    final t = _turma;
    if (t == null) return;
    await context.read<ArenaProvider>().salvarChamada(
          turma: t,
          dia: _dia,
          presentes: _presentes,
        );
    if (!mounted) return;
    setState(() => _alterado = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Chamada salva: ${_presentes.length} presente(s). ✅'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final t = _turma;

    Widget corpo;
    if (p.turmas.isEmpty) {
      corpo = const EstadoVazio(
        icone: Icons.calendar_month_outlined,
        mensagem: 'Cadastre as turmas primeiro (aba Turmas).',
      );
    } else {
      final List<AlunoArena> lista;
      if (t == null) {
        lista = const [];
      } else if (_mostrarTodosDaModalidade) {
        lista = p.alunos
            .where((a) => a.ativo && a.modalidades.contains(t.modalidade))
            .toList();
      } else {
        final ids = p.alunosDaTurma(t).map((a) => a.id).toSet();
        // Também mostra quem já foi marcado presente mesmo sem ser da turma.
        lista = p.alunos
            .where((a) => ids.contains(a.id) || _presentes.contains(a.id))
            .toList();
      }

      corpo = Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 320,
                  child: DropdownButtonFormField<String>(
                    initialValue: t?.id,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Turma'),
                    items: [
                      for (final x in p.turmas)
                        DropdownMenuItem(
                          value: x.id,
                          child: Text(
                            '${x.nome} · ${x.diasTexto} ${x.horaInicio}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (id) => setState(() {
                      _turma = p.turmasPorId[id];
                      _carregar();
                    }),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _dia,
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) {
                      setState(() {
                        _dia = d;
                        _carregar();
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(ArenaRegras.formatarData(_dia)),
                ),
                FilterChip(
                  label: const Text('Mostrar todos da modalidade'),
                  selected: _mostrarTodosDaModalidade,
                  onSelected: (v) => setState(() => _mostrarTodosDaModalidade = v),
                ),
              ],
            ),
          ),
          if (t != null && !t.aconteceNo(_dia))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                'Atenção: pela grade, esta turma não tem aula neste dia (${t.diasTexto}).',
                style: const TextStyle(color: ArenaTheme.dourado),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Text(
                  '${_presentes.length} de ${lista.length} presentes',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() {
                    _presentes = lista.map((a) => a.id).toSet();
                    _alterado = true;
                  }),
                  child: const Text('Marcar todos'),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _presentes.clear();
                    _alterado = true;
                  }),
                  child: const Text('Limpar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: lista.isEmpty
                ? const EstadoVazio(
                    icone: Icons.group_off,
                    mensagem:
                        'Nenhum aluno vinculado a esta turma.\nVincule no cadastro do aluno '
                        'ou ative "Mostrar todos da modalidade".',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: lista.length,
                    itemBuilder: (context, i) {
                      final a = lista[i];
                      final presente = _presentes.contains(a.id);
                      return Card(
                        color: presente ? ArenaTheme.verdeClaro : null,
                        margin: const EdgeInsets.only(bottom: 6),
                        child: CheckboxListTile(
                          value: presente,
                          onChanged: (v) => setState(() {
                            v == true
                                ? _presentes.add(a.id)
                                : _presentes.remove(a.id);
                            _alterado = true;
                          }),
                          title: Text(a.nome),
                          subtitle: a.treinaJiuJitsu &&
                                  t?.modalidade.codigo == 'jiu_jitsu'
                              ? Text(
                                  '${Faixa.descrever(a.faixa, a.graus)} · '
                                  '${p.aulasDesdeGraduacao(a)} aulas desde a graduação',
                                )
                              : (a.temRestricaoSaude
                                  ? Text(
                                      '⚠️ ${a.restricaoSaude}',
                                      style: const TextStyle(color: ArenaTheme.vermelho),
                                    )
                                  : null),
                          secondary: a.treinaJiuJitsu &&
                                  t?.modalidade.codigo == 'jiu_jitsu'
                              ? FaixaVisual(
                                  faixa: a.faixa,
                                  graus: a.graus,
                                  largura: 48,
                                  altura: 12,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: widget.comAppBar ? null : Colors.transparent,
      appBar: widget.comAppBar ? AppBar(title: const Text('Chamada')) : null,
      floatingActionButton: t == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: _alterado ? ArenaTheme.dourado : null,
              onPressed: _salvar,
              icon: const Icon(Icons.save),
              label: Text(_alterado ? 'Salvar chamada' : 'Salvo'),
            ),
      body: LarguraMax(max: 820, child: corpo),
    );
  }
}
