import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../marca.dart';
import '../models/plano_dinamicas.dart';
import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';

String _fmtData(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Aba "Dinâmicas de Treino": fichas com o resumo do treino, como avaliar o
/// aprendizado, as dinâmicas dos próximos treinos, a pauta e as regras de ouro.
class DinamicasTreinoScreen extends StatelessWidget {
  const DinamicasTreinoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final planos = provider.planosDinamicas;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Dinâmicas de Treino')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirEditorPlano(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova ficha'),
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.sincronizarComNuvem(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
              children: [
                const _Explicacao(),
                const SizedBox(height: 14),
                if (planos.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          Icon(
                            Icons.sports_soccer_outlined,
                            size: 56,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Nenhuma ficha de dinâmicas ainda.\n'
                            'Crie a primeira ou carregue o modelo da escolinha.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => provider.salvarPlanoDinamicas(
                              PlanoDinamicas.exemplo(),
                            ),
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text('Carregar modelo'),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (final plano in planos)
                  _CardPlano(
                    plano: plano,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PlanoDinamicasDetalheScreen(planoId: plano.id),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Explicacao extends StatelessWidget {
  const _Explicacao();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.verdeClaro,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.lightbulb_outline, color: AppTheme.verdePrincipal),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Registre o que foi feito no treino, como saber se as crianças '
              'aprenderam e planeje as dinâmicas e a pauta do próximo. '
              'Use "Duplicar" para partir de uma ficha anterior.',
              style: TextStyle(fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardPlano extends StatelessWidget {
  const _CardPlano({required this.plano, required this.onTap});

  final PlanoDinamicas plano;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final minutos = plano.minutosPauta;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.verdeClaro,
                child: Icon(
                  Icons.sports_soccer,
                  color: AppTheme.verdePrincipal,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plano.titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                      ),
                    ),
                    if (plano.publicoFoco.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        plano.publicoFoco,
                        style: const TextStyle(
                          color: AppTheme.textoSec,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (plano.dataTreino != null)
                          _Etiqueta(
                            icone: Icons.event,
                            texto: _fmtData(plano.dataTreino!),
                          ),
                        _Etiqueta(
                          icone: Icons.sports,
                          texto: '${plano.dinamicas.length} dinâmicas',
                        ),
                        if (minutos > 0)
                          _Etiqueta(
                            icone: Icons.timer_outlined,
                            texto: 'Pauta: $minutos min',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.textoSec),
            ],
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.fundo,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borda),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 14, color: AppTheme.verdePrincipal),
          const SizedBox(width: 4),
          Text(texto, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Detalhe (ficha visual)
// ---------------------------------------------------------------------------

class PlanoDinamicasDetalheScreen extends StatelessWidget {
  const PlanoDinamicasDetalheScreen({super.key, required this.planoId});

  final String planoId;

  Future<void> _excluir(BuildContext context, PlanoDinamicas plano) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir ficha?'),
        content: Text(
          '"${plano.titulo}" será apagada para todos os monitores.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.vermelhoAlerta,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.of(context).pop();
      await context.read<EscolinhaProvider>().excluirPlanoDinamicas(plano.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final planos = context.watch<EscolinhaProvider>().planosDinamicas;
    final idx = planos.indexWhere((p) => p.id == planoId);
    if (idx < 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dinâmicas de Treino')),
        body: const Center(child: Text('Ficha não encontrada.')),
      );
    }
    final plano = planos[idx];

    return Scaffold(
      backgroundColor: AppTheme.fundo,
      appBar: AppBar(
        title: const Text('Ficha de Dinâmicas'),
        actions: [
          IconButton(
            tooltip: 'Copiar texto (WhatsApp)',
            icon: const Icon(Icons.copy_all_outlined),
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: plano.paraTextoCompartilhar()),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Texto copiado! É só colar no grupo do WhatsApp.',
                    ),
                  ),
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Duplicar para o próximo treino',
            icon: const Icon(Icons.control_point_duplicate),
            onPressed: () => abrirEditorPlano(
              context,
              base: plano.copyWith(
                id: 'din_${DateTime.now().microsecondsSinceEpoch}',
                titulo: '${plano.titulo} (cópia)',
                resumoFeito: const [],
                limparData: true,
              ),
              ehNovo: true,
            ),
          ),
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => abrirEditorPlano(context, base: plano),
          ),
          IconButton(
            tooltip: 'Excluir',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _excluir(context, plano),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            children: [
              _Cabecalho(plano: plano),
              if (plano.resumoFeito.isNotEmpty)
                _Secao(
                  icone: Icons.history_edu,
                  titulo: 'O que foi feito hoje (resumo do treino)',
                  child: Column(
                    children: [
                      for (var i = 0; i < plano.resumoFeito.length; i++)
                        _LinhaNumerada(
                          numero: i + 1,
                          texto: plano.resumoFeito[i],
                        ),
                    ],
                  ),
                ),
              if (plano.avaliacaoIntro.isNotEmpty ||
                  plano.sinaisAprendizado.isNotEmpty)
                _Secao(
                  icone: Icons.visibility_outlined,
                  titulo: 'Como saber se eles aprenderam',
                  cor: AppTheme.amareloClaro,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (plano.avaliacaoIntro.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            plano.avaliacaoIntro,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      for (final s in plano.sinaisAprendizado)
                        _LinhaIcone(
                          icone: Icons.check_circle,
                          cor: AppTheme.verdePrincipal,
                          texto: s,
                        ),
                      if (plano.avaliacaoConclusao.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.emoji_events_outlined,
                                color: AppTheme.dourado,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(plano.avaliacaoConclusao)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              if (plano.dinamicas.isNotEmpty) ...[
                const _TituloSecao(
                  icone: Icons.sports,
                  titulo: 'Dinâmicas para os próximos treinos',
                ),
                for (var i = 0; i < plano.dinamicas.length; i++)
                  _CardDinamica(numero: i + 1, dinamica: plano.dinamicas[i]),
              ],
              if (plano.pauta.isNotEmpty)
                _Secao(
                  icone: Icons.schedule,
                  titulo: plano.pautaTitulo.isEmpty
                      ? 'Pauta do próximo treino'
                      : plano.pautaTitulo,
                  child: _TabelaPauta(plano: plano),
                ),
              if (plano.regrasOuro.isNotEmpty)
                _Secao(
                  icone: Icons.star_rounded,
                  titulo: 'Regras de ouro',
                  cor: const Color(0xFFFFF3D6),
                  child: Column(
                    children: [
                      for (final r in plano.regrasOuro)
                        _LinhaIcone(
                          icone: Icons.star_rounded,
                          cor: AppTheme.dourado,
                          texto: r,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho({required this.plano});

  final PlanoDinamicas plano;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.verdeEscuro, AppTheme.verdePrincipal],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plano.titulo,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (plano.publicoFoco.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              plano.publicoFoco,
              style: const TextStyle(color: AppTheme.amarelo, fontSize: 14),
            ),
          ],
          if (plano.dataTreino != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.event, color: Colors.white70, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Treino de ${_fmtData(plano.dataTreino!)}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TituloSecao extends StatelessWidget {
  const _TituloSecao({required this.icone, required this.titulo});

  final IconData icone;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Icon(icone, color: AppTheme.verdePrincipal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.verdeEscuro,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  const _Secao({
    required this.icone,
    required this.titulo,
    required this.child,
    this.cor = Colors.white,
  });

  final IconData icone;
  final String titulo;
  final Widget child;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TituloSecao(icone: icone, titulo: titulo),
          child,
        ],
      ),
    );
  }
}

class _LinhaNumerada extends StatelessWidget {
  const _LinhaNumerada({required this.numero, required this.texto});

  final int numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppTheme.verdePrincipal,
            child: Text(
              '$numero',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }
}

class _LinhaIcone extends StatelessWidget {
  const _LinhaIcone({
    required this.icone,
    required this.cor,
    required this.texto,
  });

  final IconData icone;
  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: cor, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }
}

class _CardDinamica extends StatelessWidget {
  const _CardDinamica({required this.numero, required this.dinamica});

  final int numero;
  final DinamicaTreino dinamica;

  @override
  Widget build(BuildContext context) {
    Widget campo(IconData icone, String rotulo, String valor, Color cor) {
      if (valor.trim().isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, size: 18, color: cor),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$rotulo: ',
                      style: TextStyle(fontWeight: FontWeight.w700, color: cor),
                    ),
                    TextSpan(text: valor),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: AppTheme.verdeClaro,
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppTheme.verdeEscuro,
                  child: Text(
                    '$numero',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    dinamica.nome,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                      color: AppTheme.verdeEscuro,
                    ),
                  ),
                ),
                if (dinamica.tempo.isNotEmpty)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.timer_outlined, size: 16),
                    label: Text(dinamica.tempo),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
            child: Column(
              children: [
                campo(
                  Icons.flag_outlined,
                  'Objetivo',
                  dinamica.objetivo,
                  AppTheme.verdePrincipal,
                ),
                campo(
                  Icons.directions_run,
                  'Como fazer',
                  dinamica.comoFazer,
                  AppTheme.azulMarinho,
                ),
                campo(
                  Icons.inventory_2_outlined,
                  'Material',
                  dinamica.material,
                  AppTheme.laranjaAlerta,
                ),
                campo(
                  Icons.visibility_outlined,
                  'Para observar',
                  dinamica.paraObservar,
                  AppTheme.dourado,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabelaPauta extends StatelessWidget {
  const _TabelaPauta({required this.plano});

  final PlanoDinamicas plano;

  @override
  Widget build(BuildContext context) {
    const estiloCab = TextStyle(
      fontWeight: FontWeight.w700,
      color: Colors.white,
    );
    TableRow linha(ItemPauta p, bool par) => TableRow(
          decoration: BoxDecoration(color: par ? Colors.white : AppTheme.fundo),
          children: [
            _celula(
              Text(p.parte,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            _celula(Text(p.dinamica)),
            _celula(Text(p.tempo)),
          ],
        );
    final minutos = plano.minutosPauta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(1.1),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(0.9),
            },
            children: [
              TableRow(
                decoration: const BoxDecoration(color: AppTheme.verdePrincipal),
                children: [
                  _celula(const Text('Parte', style: estiloCab)),
                  _celula(const Text('Dinâmica', style: estiloCab)),
                  _celula(const Text('Tempo', style: estiloCab)),
                ],
              ),
              for (var i = 0; i < plano.pauta.length; i++)
                linha(plano.pauta[i], i.isEven),
            ],
          ),
        ),
        if (minutos > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Total planejado: $minutos min de atividades',
              style: const TextStyle(color: AppTheme.textoSec, fontSize: 12.5),
            ),
          ),
      ],
    );
  }

  static Widget _celula(Widget child) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: child,
      );
}

// ---------------------------------------------------------------------------
// Editor
// ---------------------------------------------------------------------------

Future<void> abrirEditorPlano(
  BuildContext context, {
  PlanoDinamicas? base,
  bool ehNovo = false,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          _EditorPlanoScreen(base: base, ehNovo: base == null || ehNovo),
    ),
  );
}

class _EditorPlanoScreen extends StatefulWidget {
  const _EditorPlanoScreen({this.base, required this.ehNovo});

  final PlanoDinamicas? base;
  final bool ehNovo;

  @override
  State<_EditorPlanoScreen> createState() => _EditorPlanoScreenState();
}

class _EditorPlanoScreenState extends State<_EditorPlanoScreen> {
  late final TextEditingController _titulo;
  late final TextEditingController _publico;
  late final TextEditingController _resumo;
  late final TextEditingController _avalIntro;
  late final TextEditingController _sinais;
  late final TextEditingController _avalConclusao;
  late final TextEditingController _pautaTitulo;
  late final TextEditingController _pauta;
  late final TextEditingController _regras;
  late List<DinamicaTreino> _dinamicas;
  DateTime? _data;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final b = widget.base;
    _titulo = TextEditingController(
      text: b?.titulo ?? 'Dinâmicas de Treino — ${Marca.nome}',
    );
    _publico = TextEditingController(
      text: b?.publicoFoco ??
          'Crianças de 7 a 11 anos | Foco: diversão, passe e trabalho em equipe',
    );
    _resumo = TextEditingController(text: (b?.resumoFeito ?? []).join('\n'));
    _avalIntro = TextEditingController(
      text: b?.avaliacaoIntro ??
          'Não é pelo placar. É vendo no jogo livre se eles:',
    );
    _sinais = TextEditingController(
      text: (b?.sinaisAprendizado ?? []).join('\n'),
    );
    _avalConclusao = TextEditingController(text: b?.avaliacaoConclusao ?? '');
    _pautaTitulo = TextEditingController(
      text: b?.pautaTitulo ?? 'Sugestão de pauta para o próximo treino',
    );
    _pauta = TextEditingController(
      text: ItemPauta.paraTexto(b?.pauta ?? const []),
    );
    _regras = TextEditingController(
      text: (b?.regrasOuro ?? PlanoDinamicas.exemplo().regrasOuro).join('\n'),
    );
    _dinamicas = List.of(b?.dinamicas ?? const []);
    _data =
        widget.ehNovo && b?.dataTreino == null ? DateTime.now() : b?.dataTreino;
  }

  @override
  void dispose() {
    for (final c in [
      _titulo,
      _publico,
      _resumo,
      _avalIntro,
      _sinais,
      _avalConclusao,
      _pautaTitulo,
      _pauta,
      _regras,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  static List<String> _linhas(String t) => t
      .split('\n')
      .map((l) => l.trim().replaceFirst(RegExp(r'^[•\-\*]\s*'), ''))
      .where((l) => l.isNotEmpty)
      .toList();

  Future<void> _salvar() async {
    final titulo = _titulo.text.trim();
    if (titulo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dê um título para a ficha.')),
      );
      return;
    }
    setState(() => _salvando = true);
    final plano = PlanoDinamicas(
      id: widget.base?.id ?? 'din_${DateTime.now().microsecondsSinceEpoch}',
      titulo: titulo,
      publicoFoco: _publico.text.trim(),
      dataTreino: _data,
      resumoFeito: _linhas(_resumo.text),
      avaliacaoIntro: _avalIntro.text.trim(),
      sinaisAprendizado: _linhas(_sinais.text),
      avaliacaoConclusao: _avalConclusao.text.trim(),
      dinamicas: _dinamicas,
      pautaTitulo: _pautaTitulo.text.trim(),
      pauta: ItemPauta.deTexto(_pauta.text),
      regrasOuro: _linhas(_regras.text),
      atualizadoEm: DateTime.now(),
    );
    await context.read<EscolinhaProvider>().salvarPlanoDinamicas(plano);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _editarDinamica({int? indice}) async {
    final atual = indice == null ? null : _dinamicas[indice];
    final nome = TextEditingController(text: atual?.nome ?? '');
    final objetivo = TextEditingController(text: atual?.objetivo ?? '');
    final como = TextEditingController(text: atual?.comoFazer ?? '');
    final tempo = TextEditingController(text: atual?.tempo ?? '');
    final material = TextEditingController(text: atual?.material ?? '');
    final observar = TextEditingController(text: atual?.paraObservar ?? '');

    final resultado = await showDialog<DinamicaTreino>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(atual == null ? 'Nova dinâmica' : 'Editar dinâmica'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nome,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nome da dinâmica *',
                    hintText: 'Ex.: Passe e Troca de Lugar',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: objetivo,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Objetivo',
                    hintText:
                        'Ex.: passar rápido e se movimentar depois do passe.',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: como,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Como fazer'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: tempo,
                        decoration: const InputDecoration(
                          labelText: 'Tempo',
                          hintText: 'Ex.: 15 minutos',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: material,
                        decoration: const InputDecoration(
                          labelText: 'Material',
                          hintText: 'Ex.: 1 bola, coletes',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: observar,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Para observar',
                    hintText: 'Ex.: eles se mexem depois de passar?',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nome.text.trim().isEmpty) return;
              Navigator.pop(
                ctx,
                DinamicaTreino(
                  nome: nome.text.trim(),
                  objetivo: objetivo.text.trim(),
                  comoFazer: como.text.trim(),
                  tempo: tempo.text.trim(),
                  material: material.text.trim(),
                  paraObservar: observar.text.trim(),
                ),
              );
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (resultado == null) return;
    setState(() {
      if (indice == null) {
        _dinamicas.add(resultado);
      } else {
        _dinamicas[indice] = resultado;
      }
    });
  }

  void _mover(int i, int delta) {
    final j = i + delta;
    if (j < 0 || j >= _dinamicas.length) return;
    setState(() {
      final d = _dinamicas.removeAt(i);
      _dinamicas.insert(j, d);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget campo(
      TextEditingController c,
      String rotulo, {
      String? dica,
      int linhas = 1,
      String? ajuda,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          minLines: linhas,
          maxLines: linhas == 1 ? 1 : linhas + 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: rotulo,
            hintText: dica,
            helperText: ajuda,
            alignLabelWithHint: linhas > 1,
          ),
        ),
      );
    }

    Widget titulo(String t, IconData icone) => Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 10),
          child: Row(
            children: [
              Icon(icone, color: AppTheme.verdePrincipal, size: 20),
              const SizedBox(width: 8),
              Text(
                t,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppTheme.verdeEscuro,
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ehNovo ? 'Nova ficha de dinâmicas' : 'Editar ficha'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: const Icon(Icons.check, color: AppTheme.amarelo),
              label: const Text(
                'Salvar',
                style: TextStyle(color: AppTheme.amarelo),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            children: [
              titulo('Identificação', Icons.badge_outlined),
              campo(_titulo, 'Título *'),
              campo(
                _publico,
                'Público e foco',
                dica: 'Crianças de 7 a 11 anos | Foco: ...',
              ),
              Row(
                children: [
                  const Icon(Icons.event, color: AppTheme.textoSec),
                  const SizedBox(width: 8),
                  Text(
                    _data == null
                        ? 'Sem data do treino'
                        : 'Treino de ${_fmtData(_data!)}',
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _data ?? DateTime.now(),
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2035),
                      );
                      if (d != null) setState(() => _data = d);
                    },
                    child: const Text('Escolher data'),
                  ),
                  if (_data != null)
                    IconButton(
                      tooltip: 'Remover data',
                      onPressed: () => setState(() => _data = null),
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
              const Divider(height: 28),
              titulo('O que foi feito hoje', Icons.history_edu),
              campo(
                _resumo,
                'Resumo do treino',
                linhas: 3,
                ajuda: 'Uma atividade por linha.',
                dica: 'Máximo 3 toques e passar para um colega — ...',
              ),
              titulo(
                'Como saber se eles aprenderam',
                Icons.visibility_outlined,
              ),
              campo(_avalIntro, 'Introdução'),
              campo(
                _sinais,
                'Sinais de aprendizado',
                linhas: 3,
                ajuda: 'Um comportamento por linha.',
                dica: 'passam a bola sem segurar demais;',
              ),
              campo(
                _avalConclusao,
                'Conclusão',
                dica: 'Se isso aparecer no jogo livre, a dinâmica funcionou.',
              ),
              const Divider(height: 28),
              titulo('Dinâmicas para os próximos treinos', Icons.sports),
              for (var i = 0; i < _dinamicas.length; i++)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.verdeClaro,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(color: AppTheme.verdeEscuro),
                      ),
                    ),
                    title: Text(_dinamicas[i].nome),
                    subtitle: Text(
                      [
                        _dinamicas[i].tempo,
                        _dinamicas[i].objetivo,
                      ].where((s) => s.isNotEmpty).join(' • '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _editarDinamica(indice: i),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Subir',
                          icon: const Icon(Icons.arrow_upward, size: 20),
                          onPressed: i == 0 ? null : () => _mover(i, -1),
                        ),
                        IconButton(
                          tooltip: 'Descer',
                          icon: const Icon(Icons.arrow_downward, size: 20),
                          onPressed: i == _dinamicas.length - 1
                              ? null
                              : () => _mover(i, 1),
                        ),
                        IconButton(
                          tooltip: 'Remover',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppTheme.vermelhoAlerta,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _dinamicas.removeAt(i)),
                        ),
                      ],
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => _editarDinamica(),
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar dinâmica'),
                ),
              ),
              const Divider(height: 28),
              titulo('Pauta do treino', Icons.schedule),
              campo(_pautaTitulo, 'Título da pauta'),
              campo(
                _pauta,
                'Pauta',
                linhas: 4,
                dica: 'Aquecimento | Passe e Troca de Lugar | 15 min',
                ajuda:
                    'Uma linha por parte, no formato: Parte | Dinâmica | Tempo',
              ),
              const Divider(height: 28),
              titulo('Regras de ouro', Icons.star_rounded),
              campo(
                _regras,
                'Regras',
                linhas: 4,
                ajuda: 'Uma regra por linha.',
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _salvando ? null : _salvar,
                icon: const Icon(Icons.check),
                label: const Text('Salvar ficha'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
