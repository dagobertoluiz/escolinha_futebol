import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/whatsapp_service.dart';
import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/registros.dart';
import '../services/arena_regras.dart';
import 'painel_arena_screen.dart' show corStatus, textoStatus;

class FinanceiroScreen extends StatefulWidget {
  const FinanceiroScreen({super.key});

  @override
  State<FinanceiroScreen> createState() => _FinanceiroScreenState();
}

class _FinanceiroScreenState extends State<FinanceiroScreen> {
  DateTime _mes = DateTime(DateTime.now().year, DateTime.now().month);
  StatusMensalidade? _filtro;

  void _mudarMes(int delta) =>
      setState(() => _mes = DateTime(_mes.year, _mes.month + delta));

  Future<void> _gerar() async {
    final p = context.read<ArenaProvider>();
    if (p.config.precoJiuJitsu == 0 &&
        p.config.precoFuncional == 0 &&
        p.config.precoCombo == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cadastre os preços dos planos em Configurações antes de gerar.',
          ),
        ),
      );
      return;
    }
    final n = await p.gerarMensalidades(_mes);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          n == 0
              ? 'Todos os alunos ativos já têm mensalidade neste mês.'
              : '$n mensalidade(s) gerada(s).',
        ),
      ),
    );
  }

  Future<void> _registrarPagamento(Mensalidade m) async {
    final p = context.read<ArenaProvider>();
    var forma = 'Pix';
    var data = DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Registrar pagamento'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${p.alunosPorId[m.alunoId]?.nome ?? 'Aluno'} · '
                '${ArenaRegras.formatarMoeda(m.valor)}',
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Pix', label: Text('Pix')),
                  ButtonSegment(value: 'Dinheiro', label: Text('Dinheiro')),
                  ButtonSegment(value: 'Cartão', label: Text('Cartão')),
                ],
                selected: {forma},
                onSelectionChanged: (s) => setD(() => forma = s.first),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: data,
                    firstDate: DateTime(2024),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setD(() => data = d);
                },
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text('Pago em ${ArenaRegras.formatarData(data)}'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) await p.salvarMensalidade(m.marcarPaga(data, forma));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final hoje = DateTime.now();
    final todas = p.mensalidadesDoMes(_mes);
    final lista = _filtro == null
        ? todas
        : todas.where((m) => m.statusEm(hoje) == _filtro).toList();
    double soma(StatusMensalidade s) => todas
        .where((m) => m.statusEm(hoje) == s)
        .fold<double>(0, (t, m) => t + m.valor);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _gerar,
        icon: const Icon(Icons.playlist_add),
        label: const Text('Gerar mensalidades do mês'),
      ),
      body: LarguraMax(
        max: 900,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mês anterior',
                  onPressed: () => _mudarMes(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    '${ArenaRegras.nomesMeses[_mes.month - 1]} de ${_mes.year}',
                    textAlign: TextAlign.center,
                    style: ArenaTheme.titulo(20),
                  ),
                ),
                IconButton(
                  tooltip: 'Próximo mês',
                  onPressed: () => _mudarMes(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final s in StatusMensalidade.values) ...[
                  Expanded(
                    child: IndicadorCard(
                      titulo: textoStatus(s),
                      valor: ArenaRegras.formatarMoeda(soma(s)),
                      icone: s == StatusMensalidade.paga
                          ? Icons.check_circle
                          : s == StatusMensalidade.atrasada
                              ? Icons.error
                              : Icons.schedule,
                      cor: corStatus(s),
                      detalhe:
                          '${todas.where((m) => m.statusEm(hoje) == s).length} aluno(s)',
                      onTap: () => setState(
                        () => _filtro = _filtro == s ? null : s,
                      ),
                    ),
                  ),
                  if (s != StatusMensalidade.values.last) const SizedBox(width: 8),
                ],
              ],
            ),
            if (_filtro != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: InputChip(
                  label: Text('Filtrando: ${textoStatus(_filtro!)}'),
                  onDeleted: () => setState(() => _filtro = null),
                ),
              ),
            const SizedBox(height: 12),
            if (lista.isEmpty)
              const EstadoVazio(
                icone: Icons.receipt_long,
                mensagem:
                    'Nenhuma mensalidade neste mês.\nToque em "Gerar mensalidades do mês" '
                    'para criar uma por aluno ativo, com o valor do plano.',
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final m in lista) _linha(p, m, hoje),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _linha(ArenaProvider p, Mensalidade m, DateTime hoje) {
    final a = p.alunosPorId[m.alunoId];
    final st = m.statusEm(hoje);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: corStatus(st).withValues(alpha: 0.15),
        child: Icon(
          st == StatusMensalidade.paga ? Icons.check : Icons.attach_money,
          color: corStatus(st),
        ),
      ),
      title: Text(a?.nome ?? 'Aluno removido'),
      subtitle: Text(
        '${ArenaRegras.formatarMoeda(m.valor)} · vence ${ArenaRegras.formatarData(m.vencimento)}'
        '${m.paga ? '\nPago em ${ArenaRegras.formatarData(m.pagoEm!)} · ${m.formaPagamento}' : ''}',
      ),
      isThreeLine: m.paga,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            textoStatus(st),
            style: TextStyle(color: corStatus(st), fontWeight: FontWeight.w700),
          ),
          if (!m.paga && a != null && a.whatsapp.isNotEmpty)
            IconButton(
              tooltip: 'Lembrar pelo WhatsApp',
              icon: const Icon(Icons.chat_outlined),
              onPressed: () => WhatsAppService.abrirConversa(
                telefone: a.whatsapp,
                mensagem: ArenaRegras.mensagemCobranca(
                  aluno: a,
                  mensalidade: m,
                  config: p.config,
                  hoje: hoje,
                ),
              ),
            ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'pagar') await _registrarPagamento(m);
              if (v == 'desfazer') await p.salvarMensalidade(m.desfazerPagamento());
              if (v == 'excluir') await p.excluirMensalidade(m.id);
            },
            itemBuilder: (_) => [
              if (!m.paga)
                const PopupMenuItem(value: 'pagar', child: Text('Registrar pagamento')),
              if (m.paga)
                const PopupMenuItem(value: 'desfazer', child: Text('Desfazer pagamento')),
              const PopupMenuItem(value: 'excluir', child: Text('Excluir mensalidade')),
            ],
          ),
        ],
      ),
      onTap: m.paga ? null : () => _registrarPagamento(m),
    );
  }
}
