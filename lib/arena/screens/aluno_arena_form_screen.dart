import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/aluno_arena.dart';
import '../models/faixa.dart';
import '../models/modalidade.dart';
import '../models/registros.dart';
import '../services/arena_regras.dart';

class AlunoArenaFormScreen extends StatefulWidget {
  const AlunoArenaFormScreen({super.key, this.aluno, this.deInteressado});

  final AlunoArena? aluno;

  /// Quando vem de um pedido de aula experimental, já preenche os dados.
  final Interessado? deInteressado;

  @override
  State<AlunoArenaFormScreen> createState() => _AlunoArenaFormScreenState();
}

class _AlunoArenaFormScreenState extends State<AlunoArenaFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _whats;
  late final TextEditingController _email;
  late final TextEditingController _bloco;
  late final TextEditingController _responsavel;
  late final TextEditingController _objetivo;
  late final TextEditingController _restricao;
  late final TextEditingController _emergNome;
  late final TextEditingController _emergTel;
  late final TextEditingController _obs;

  DateTime? _nascimento;
  late DateTime _inicio;
  late Set<Modalidade> _modalidades;
  late Set<String> _turmas;
  late PlanoArena _plano;
  late int _diaVenc;
  late Faixa _faixa;
  late int _graus;
  late bool _restricaoSaude;
  late bool _ativo;
  bool _planoEditadoManual = false;

  bool get _editando => widget.aluno != null;

  @override
  void initState() {
    super.initState();
    final a = widget.aluno;
    final lead = widget.deInteressado;
    final cfg = context.read<ArenaProvider>().config;
    _nome = TextEditingController(text: a?.nome ?? lead?.nome ?? '');
    _whats = TextEditingController(text: a?.whatsapp ?? lead?.whatsapp ?? '');
    _email = TextEditingController(text: a?.email ?? '');
    _bloco = TextEditingController(text: a?.blocoApto ?? '');
    _responsavel = TextEditingController(text: a?.responsavelNome ?? '');
    _objetivo = TextEditingController(text: a?.objetivo ?? '');
    _restricao = TextEditingController(text: a?.restricaoSaude ?? '');
    _emergNome = TextEditingController(text: a?.contatoEmergenciaNome ?? '');
    _emergTel = TextEditingController(text: a?.contatoEmergenciaTelefone ?? '');
    _obs = TextEditingController(text: a?.observacoes ?? lead?.idadeOuObs ?? '');
    _nascimento = a?.dataNascimento;
    _inicio = a?.dataInicio ?? DateTime.now();
    _modalidades = {...?a?.modalidades};
    if (_modalidades.isEmpty) {
      _modalidades = {lead?.modalidade ?? Modalidade.jiuJitsu};
    }
    _turmas = {...?a?.turmaIds};
    _plano = a?.plano ?? PlanoArena.sugerir(_modalidades);
    _planoEditadoManual = a != null;
    _diaVenc = a?.diaVencimento ?? cfg.diaVencimentoPadrao;
    _faixa = a?.faixa ?? Faixa.branca;
    _graus = a?.graus ?? 0;
    _restricaoSaude = a?.temRestricaoSaude ?? false;
    _ativo = a?.ativo ?? true;
  }

  @override
  void dispose() {
    for (final c in [
      _nome, _whats, _email, _bloco, _responsavel, _objetivo, _restricao,
      _emergNome, _emergTel, _obs,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _idade {
    final n = _nascimento;
    if (n == null) return null;
    final h = DateTime.now();
    var anos = h.year - n.year;
    if (h.month < n.month || (h.month == n.month && h.day < n.day)) anos--;
    return anos;
  }

  Future<void> _escolherData({required bool nascimento}) async {
    final inicial = nascimento
        ? (_nascimento ?? DateTime(DateTime.now().year - 10))
        : _inicio;
    final d = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(1940),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d == null) return;
    setState(() => nascimento ? _nascimento = d : _inicio = d);
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    if (_modalidades.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marque pelo menos uma modalidade.')),
      );
      return;
    }
    final p = context.read<ArenaProvider>();
    final turmasValidas = _turmas
        .where((id) => _modalidades.contains(p.turmasPorId[id]?.modalidade))
        .toList();
    final aluno = AlunoArena(
      id: widget.aluno?.id ?? ArenaProvider.novoId('aluno'),
      nome: _nome.text.trim(),
      dataNascimento: _nascimento,
      whatsapp: _whats.text.trim(),
      email: _email.text.trim(),
      blocoApto: _bloco.text.trim(),
      responsavelNome: _responsavel.text.trim(),
      modalidades: _modalidades,
      turmaIds: turmasValidas,
      plano: _plano,
      diaVencimento: _diaVenc,
      faixa: _faixa,
      graus: _graus,
      objetivo: _objetivo.text.trim(),
      temRestricaoSaude: _restricaoSaude,
      restricaoSaude: _restricao.text.trim(),
      contatoEmergenciaNome: _emergNome.text.trim(),
      contatoEmergenciaTelefone: _emergTel.text.trim(),
      observacoes: _obs.text.trim(),
      ativo: _ativo,
      dataInicio: _inicio,
    );
    await p.salvarAluno(aluno);
    final lead = widget.deInteressado;
    if (lead != null) {
      await p.atualizarInteressado(lead.comStatus(StatusInteressado.matriculado));
    }
    if (!mounted) return;
    Navigator.of(context).pop(aluno);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final idade = _idade;
    final menor = idade != null && idade < 18;
    final faixasPossiveis = Faixa.paraIdade(idade ?? 18);
    if (!faixasPossiveis.contains(_faixa)) faixasPossiveis.insert(0, _faixa);
    final turmasDisponiveis =
        p.turmas.where((t) => t.ativa && _modalidades.contains(t.modalidade));

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar aluno' : 'Novo aluno'),
        actions: [
          TextButton(
            onPressed: _salvar,
            child: const Text('Salvar', style: TextStyle(color: ArenaTheme.dourado)),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            LarguraMax(
              max: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _secao('1. Dados pessoais', [
                    TextFormField(
                      controller: _nome,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Nome completo *'),
                      validator: (v) =>
                          (v ?? '').trim().length < 3 ? 'Informe o nome' : null,
                    ),
                    _linhaData(
                      'Data de nascimento',
                      _nascimento,
                      () => _escolherData(nascimento: true),
                      extra: idade == null ? null : '$idade anos',
                    ),
                    TextFormField(
                      controller: _whats,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'WhatsApp',
                        hintText: '(91) 9 0000-0000',
                      ),
                    ),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'E-mail'),
                    ),
                    TextFormField(
                      controller: _bloco,
                      decoration: const InputDecoration(
                        labelText: 'Bloco / Apto (ou "visitante")',
                      ),
                    ),
                    if (menor)
                      TextFormField(
                        controller: _responsavel,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nome do responsável *',
                        ),
                        validator: (v) => menor && (v ?? '').trim().isEmpty
                            ? 'Obrigatório para menores de idade'
                            : null,
                      ),
                  ]),
                  _secao('2. Modalidades e turmas', [
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final m in Modalidade.values)
                          FilterChip(
                            avatar: Icon(m.icone, size: 18),
                            label: Text(m.label),
                            selected: _modalidades.contains(m),
                            onSelected: (v) => setState(() {
                              v ? _modalidades.add(m) : _modalidades.remove(m);
                              if (!_planoEditadoManual && _modalidades.isNotEmpty) {
                                _plano = PlanoArena.sugerir(_modalidades);
                              }
                            }),
                          ),
                      ],
                    ),
                    if (turmasDisponiveis.isEmpty)
                      const Text(
                        'Cadastre as turmas na aba "Turmas" para vincular o aluno.',
                        style: TextStyle(color: ArenaTheme.textoSec),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final t in turmasDisponiveis)
                            FilterChip(
                              label: Text('${t.nome} · ${t.diasTexto} ${t.horaInicio}'),
                              selected: _turmas.contains(t.id),
                              onSelected: (v) => setState(
                                () => v ? _turmas.add(t.id) : _turmas.remove(t.id),
                              ),
                            ),
                        ],
                      ),
                    _linhaData(
                      'Início na Arena',
                      _inicio,
                      () => _escolherData(nascimento: false),
                    ),
                  ]),
                  if (_modalidades.contains(Modalidade.jiuJitsu))
                    _secao('3. Jiu-Jitsu — faixa atual', [
                      DropdownButtonFormField<Faixa>(
                        initialValue: _faixa,
                        decoration: const InputDecoration(labelText: 'Faixa'),
                        items: [
                          for (final f in faixasPossiveis)
                            DropdownMenuItem(
                              value: f,
                              child: Row(
                                children: [
                                  FaixaVisual(faixa: f, graus: 0, largura: 40, altura: 10),
                                  const SizedBox(width: 10),
                                  Text(f.label),
                                ],
                              ),
                            ),
                        ],
                        onChanged: (f) => setState(() => _faixa = f ?? _faixa),
                      ),
                      Row(
                        children: [
                          const Text('Graus:'),
                          const SizedBox(width: 12),
                          SegmentedButton<int>(
                            segments: [
                              for (var g = 0; g <= Faixa.maxGraus; g++)
                                ButtonSegment(value: g, label: Text('$g')),
                            ],
                            selected: {_graus},
                            onSelectionChanged: (s) => setState(() => _graus = s.first),
                          ),
                        ],
                      ),
                      if (_editando)
                        const Text(
                          'Dica: para registrar uma promoção com data e histórico, '
                          'use o botão "Graduar" na ficha do aluno.',
                          style: TextStyle(fontSize: 12, color: ArenaTheme.textoSec),
                        ),
                    ]),
                  if (_modalidades.contains(Modalidade.funcional))
                    _secao('${_modalidades.contains(Modalidade.jiuJitsu) ? 4 : 3}. Funcional', [
                      TextFormField(
                        controller: _objetivo,
                        decoration: const InputDecoration(
                          labelText: 'Objetivo',
                          hintText: 'Ex.: condicionamento, emagrecimento, força',
                        ),
                      ),
                    ]),
                  _secao('Saúde e emergência', [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Possui restrição de saúde / lesão?'),
                      subtitle: const Text(
                        'Problema cardíaco, pressão, asma, lesões, cirurgias, '
                        'uso de medicamento...',
                      ),
                      value: _restricaoSaude,
                      onChanged: (v) => setState(() => _restricaoSaude = v),
                    ),
                    if (_restricaoSaude)
                      TextFormField(
                        controller: _restricao,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Qual?'),
                      ),
                    TextFormField(
                      controller: _emergNome,
                      decoration: const InputDecoration(
                        labelText: 'Contato de emergência (nome)',
                      ),
                    ),
                    TextFormField(
                      controller: _emergTel,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Contato de emergência (telefone)',
                      ),
                    ),
                  ]),
                  _secao('Plano e pagamento', [
                    DropdownButtonFormField<PlanoArena>(
                      initialValue: _plano,
                      decoration: const InputDecoration(labelText: 'Plano'),
                      items: [
                        for (final pl in PlanoArena.values)
                          DropdownMenuItem(
                            value: pl,
                            child: Text(
                              p.config.precoDo(pl) > 0
                                  ? '${pl.label} — ${ArenaRegras.formatarMoeda(p.config.precoDo(pl))}'
                                  : pl.label,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() {
                        _plano = v ?? _plano;
                        _planoEditadoManual = true;
                      }),
                    ),
                    DropdownButtonFormField<int>(
                      initialValue: _diaVenc,
                      decoration: const InputDecoration(labelText: 'Dia do vencimento'),
                      items: [
                        for (var d = 1; d <= 28; d++)
                          DropdownMenuItem(value: d, child: Text('Todo dia $d')),
                      ],
                      onChanged: (v) => setState(() => _diaVenc = v ?? _diaVenc),
                    ),
                  ]),
                  _secao('Outros', [
                    TextFormField(
                      controller: _obs,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Observações'),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Aluno ativo'),
                      subtitle: const Text(
                        'Inativos não entram na chamada nem nas mensalidades.',
                      ),
                      value: _ativo,
                      onChanged: (v) => setState(() => _ativo = v),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _salvar,
                    icon: const Icon(Icons.check),
                    label: Text(_editando ? 'Salvar alterações' : 'Cadastrar aluno'),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _secao(String titulo, List<Widget> filhos) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(titulo, style: ArenaTheme.titulo(16, color: ArenaTheme.verde)),
              const SizedBox(height: 12),
              for (final f in filhos) ...[f, const SizedBox(height: 12)],
            ],
          ),
        ),
      ),
    );
  }

  Widget _linhaData(String rotulo, DateTime? valor, VoidCallback onTap,
      {String? extra}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: rotulo,
          suffixIcon: const Icon(Icons.calendar_today, size: 18),
        ),
        child: Text(
          valor == null
              ? 'Toque para escolher'
              : '${ArenaRegras.formatarData(valor)}${extra != null ? '  ($extra)' : ''}',
        ),
      ),
    );
  }
}
