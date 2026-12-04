import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cronograma_mes.dart';
import '../models/encontro.dart';
import '../models/proximo_treino.dart';
import '../models/turma.dart';
import '../providers/escolinha_provider.dart';
import '../services/whatsapp_service.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';
import 'aluno_form_screen.dart';
import 'configuracoes_screen.dart';
import 'materiais_screen.dart';
import 'qr_presenca_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavegarAba;

  const DashboardScreen({super.key, required this.onNavegarAba});

  List<int> _calcularPresencaSemana(EscolinhaProvider provider) {
    // Seg..Sáb (6 barras para cobrir treinos de semana e sábado no condomínio)
    final agora = DateTime.now();
    final inicioSemana = DateTime(
      agora.year,
      agora.month,
      agora.day,
    ).subtract(Duration(days: agora.weekday - 1));
    final fimSemana = inicioSemana.add(const Duration(days: 6));

    final totais = List<int>.filled(6, 0);
    final encontrosPorId = {for (final e in provider.encontros) e.id: e};

    for (final reg in provider.frequencias) {
      if (reg.status != StatusPresenca.presente) continue;
      final enc = encontrosPorId[reg.encontroId];
      if (enc == null) continue;
      final data = DateTime(enc.data.year, enc.data.month, enc.data.day);
      if (!data.isBefore(inicioSemana) && data.isBefore(fimSemana)) {
        final idx = data.weekday - 1;
        if (idx >= 0 && idx < 6) {
          totais[idx]++;
        }
      }
    }
    return totais;
  }

  List<(IconData, String)> _montarAtividadesRecentes(
    EscolinhaProvider provider,
  ) {
    final itens = <(IconData, String)>[];

    // Últimas presenças registradas
    final encontrosPorId = {for (final e in provider.encontros) e.id: e};
    final presencas = provider.frequencias
        .where((f) => f.status == StatusPresenca.presente)
        .toList()
        .reversed;
    for (final reg in presencas.take(2)) {
      final aluno = provider.buscarAlunoPorId(reg.alunoId);
      final enc = encontrosPorId[reg.encontroId];
      if (aluno != null) {
        final turmaLabel = enc?.turma.label ?? aluno.turma.label;
        itens.add((
          Icons.check_circle_outline,
          '${aluno.nomeCompleto.split(' ').first} marcou presença ($turmaLabel)',
        ));
      }
    }

    // Últimos alunos cadastrados
    final alunosRecentes = List.of(provider.alunosAtivos)
      ..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
    for (final aluno in alunosRecentes.take(2)) {
      itens.add((
        Icons.person_add_alt_1,
        'Atleta no ${aluno.turma.label}: ${aluno.nomeCompleto}',
      ));
    }

    // Última sincronização com a nuvem
    if (provider.ultimaSincronizacao != null) {
      final t = provider.ultimaSincronizacao!;
      final hh = t.hour.toString().padLeft(2, '0');
      final mm = t.minute.toString().padLeft(2, '0');
      itens.add((Icons.cloud_done_outlined, 'Sincronizado às $hh:$mm'));
    }

    return itens.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final ativos = provider.alunosAtivos;
    final mesAtual = provider.cronogramaDoMes(DateTime.now().month);

    final qtdSub7 = ativos.where((a) => a.turma == Turma.sub7).length;
    final qtdSub11 = ativos.where((a) => a.turma == Turma.sub11).length;
    final qtdSub14 = ativos.where((a) => a.turma == Turma.sub14).length;
    final qtdAlertasSaude = ativos.where((a) => a.possuiAlertaSaude).length;
    final qtdSemFoto = ativos.where((a) => !a.autorizaFotosVideos).length;

    final presencaSemana = _calcularPresencaSemana(provider);
    final atividades = _montarAtividadesRecentes(provider);
    final proximoTreino = provider.proximoTreino;

    final larguraTela = MediaQuery.sizeOf(context).width;

    void abrirConfiguracoes() {
      if (larguraTela >= 700) {
        onNavegarAba(6);
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ctx) => FieldBackground(
              style: ctx.watch<EscolinhaProvider>().estiloFundo,
              child: const ConfiguracoesScreen(),
            ),
          ),
        );
      }
    }

    void abrirMateriais() {
      if (larguraTela >= 700) {
        onNavegarAba(5);
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ctx) => FieldBackground(
              style: ctx.watch<EscolinhaProvider>().estiloFundo,
              child: const MateriaisScreen(),
            ),
          ),
        );
      }
    }

    void abrirQrPresenca() {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const QrPresencaScreen()),
      );
    }

    void abrirCadastro() {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AlunoFormScreen()),
      );
    }

    Future<void> editarProximoTreino() async {
      final prov = context.read<EscolinhaProvider>();
      final salvo = await showDialog<ProximoTreino>(
        context: context,
        builder: (_) => _ProximoTreinoDialog(inicial: prov.proximoTreino),
      );
      if (salvo == null) return;
      await prov.salvarProximoTreino(salvo);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Próximo treino atualizado com sucesso!'),
        ),
      );
    }

    final fundoEscuro = provider.estiloFundo == FieldStyle.gramado;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final wide = w >= 900;
            final pad = w < 700 ? 16.0 : 28.0;

            return RefreshIndicator(
              onRefresh: () => provider.sincronizarComNuvem(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(pad),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(
                          compacto: w < 560,
                          fundoEscuro: fundoEscuro,
                          conectado: provider.nuvemConectada,
                          sincronizando: provider.sincronizando,
                          onSincronizar: provider.nuvemConectada
                              ? () => provider.sincronizarComNuvem()
                              : abrirConfiguracoes,
                          onConfig: abrirConfiguracoes,
                        ),
                        const SizedBox(height: 16),

                        // Alerta de erro de nuvem (se houver)
                        if (provider.ultimoErroNuvem != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3E0),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.laranjaAlerta),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.cloud_off,
                                  color: AppTheme.laranjaAlerta,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    provider.ultimoErroNuvem!,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppTheme.laranjaAlerta,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      provider.sincronizarComNuvem(),
                                  child: const Text('Sincronizar'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Linha 1: Banner do tema do mês (2/3) + Próximo treino (1/3)
                        _ResponsiveRow(
                          wide: wide,
                          flexes: const [2, 1],
                          children: [
                            _ThemeBanner(
                              mes: mesAtual,
                              onWhatsApp: () {
                                final msg =
                                    WhatsAppService.montarMensagemTemaDoMes(
                                  mesAtual,
                                );
                                WhatsAppService.abrirConversa(
                                  telefone: '',
                                  mensagem: msg,
                                );
                              },
                              onCronograma: () => onNavegarAba(4),
                            ),
                            _NextTrainingCard(
                              treino: proximoTreino,
                              onEditar: editarProximoTreino,
                              onWhatsApp: () {
                                final msg = WhatsAppService
                                    .montarMensagemProximoTreino(
                                  proximoTreino,
                                );
                                WhatsAppService.abrirConversa(
                                  telefone: '',
                                  mensagem: msg,
                                );
                              },
                              onPresenca: abrirQrPresenca,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        _SectionTitle(
                          'Atletas por faixa etária',
                          fundoEscuro: fundoEscuro,
                        ),
                        _StatsGrid(
                          total: ativos.length,
                          sub7: qtdSub7,
                          sub11: qtdSub11,
                          sub14: qtdSub14,
                          onTapCard: () => onNavegarAba(1),
                        ),
                        const SizedBox(height: 24),

                        // Alertas de saúde / foto na quadra
                        if (qtdAlertasSaude > 0 || qtdSemFoto > 0) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF5F5),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppTheme.vermelhoAlerta
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.health_and_safety,
                                  color: AppTheme.vermelhoAlerta,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Atenção na Quadra',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.vermelhoAlerta,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        [
                                          if (qtdAlertasSaude > 0)
                                            '$qtdAlertasSaude criança(s) com alerta de saúde/alergia',
                                          if (qtdSemFoto > 0)
                                            '$qtdSemFoto criança(s) SEM autorização de foto/vídeo',
                                        ].join(' • '),
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => onNavegarAba(1),
                                  child: const Text('Ver lista'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        _SectionTitle(
                          'Ações rápidas',
                          fundoEscuro: fundoEscuro,
                        ),
                        _QuickActions(
                          actions: [
                            (
                              Icons.person_add_alt_1,
                              'Cadastrar criança',
                              abrirCadastro,
                            ),
                            (
                              Icons.qr_code_scanner,
                              'Presença via QR',
                              abrirQrPresenca,
                            ),
                            (
                              Icons.fact_check,
                              'Chamada / Cartões',
                              () => onNavegarAba(2),
                            ),
                            (
                              Icons.timer,
                              'Cronômetro',
                              () => onNavegarAba(3),
                            ),
                            (
                              Icons.inventory_2_outlined,
                              'Materiais',
                              abrirMateriais,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Linha 3: Frequência da semana + Atividade recente
                        _ResponsiveRow(
                          wide: wide,
                          flexes: const [1, 1],
                          children: [
                            _WeeklyAttendance(values: presencaSemana),
                            _RecentActivity(items: atividades),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Helpers de layout ────────────────────────────────────────
class _ResponsiveRow extends StatelessWidget {
  const _ResponsiveRow({
    required this.wide,
    required this.children,
    required this.flexes,
  });
  final bool wide;
  final List<Widget> children;
  final List<int> flexes;

  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            children[i],
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(flex: flexes[i], child: children[i]),
          ],
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borda),
        ),
        child: child,
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.fundoEscuro = false});
  final String text;
  final bool fundoEscuro;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: fundoEscuro ? Colors.white : AppTheme.verdeEscuro,
          ),
        ),
      );
}

// ── Cabeçalho ────────────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header({
    required this.compacto,
    required this.fundoEscuro,
    required this.conectado,
    required this.sincronizando,
    this.onSincronizar,
    this.onConfig,
  });

  final bool compacto;
  final bool fundoEscuro;
  final bool conectado;
  final bool sincronizando;
  final VoidCallback? onSincronizar;
  final VoidCallback? onConfig;

  String _dataHoje() {
    const dias = [
      'segunda',
      'terça',
      'quarta',
      'quinta',
      'sexta',
      'sábado',
      'domingo',
    ];
    const meses = [
      'janeiro',
      'fevereiro',
      'março',
      'abril',
      'maio',
      'junho',
      'julho',
      'agosto',
      'setembro',
      'outubro',
      'novembro',
      'dezembro',
    ];
    final d = DateTime.now();
    final dia = dias[d.weekday - 1];
    return '${dia[0].toUpperCase()}${dia.substring(1)}, ${d.day} de ${meses[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sports_soccer,
                      color: fundoEscuro
                          ? AppTheme.amarelo
                          : AppTheme.verdePrincipal,
                      size: 24,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'FUTEBOL DA CRIANÇADA',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                        color: fundoEscuro ? Colors.white : AppTheme.verdeEscuro,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Icon(
                      Icons.sports_soccer,
                      color: fundoEscuro
                          ? AppTheme.amarelo
                          : AppTheme.verdePrincipal,
                      size: 24,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Flor do Ananin · ${_dataHoje()}',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fundoEscuro
                      ? const Color(0xFFD9EBC4)
                      : AppTheme.textoSec,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (compacto)
          Tooltip(
            message: sincronizando
                ? 'Sincronizando...'
                : (conectado ? 'Sincronizado com a nuvem' : 'Offline'),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onSincronizar,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color:
                      conectado ? AppTheme.verdeClaro : const Color(0xFFFFF3E0),
                  shape: BoxShape.circle,
                ),
                child: sincronizando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.verdePrincipal,
                        ),
                      )
                    : Icon(
                        conectado ? Icons.cloud_done : Icons.cloud_off,
                        size: 20,
                        color:
                            conectado ? AppTheme.verdePrincipal : Colors.orange,
                      ),
              ),
            ),
          )
        else
          ActionChip(
            onPressed: onSincronizar,
            avatar: sincronizando
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.verdePrincipal,
                    ),
                  )
                : Icon(
                    conectado ? Icons.cloud_done : Icons.cloud_off,
                    size: 18,
                    color: conectado ? AppTheme.verdePrincipal : Colors.orange,
                  ),
            label: Text(
              sincronizando
                  ? 'Sincronizando...'
                  : (conectado ? 'Sincronizado' : 'Offline'),
              style:
                  const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
            backgroundColor:
                conectado ? AppTheme.verdeClaro : const Color(0xFFFFF3E0),
            side: BorderSide.none,
          ),
        const SizedBox(width: 2),
        IconButton(
          tooltip: 'Configurações e Nuvem',
          onPressed: onConfig,
          icon: Icon(
            Icons.settings_outlined,
            color: fundoEscuro ? Colors.white : null,
          ),
        ),
      ],
    );
  }
}

// ── Banner do tema do mês ────────────────────────────────────
class _ThemeBanner extends StatelessWidget {
  const _ThemeBanner({
    required this.mes,
    this.onWhatsApp,
    this.onCronograma,
  });

  final CronogramaMes mes;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onCronograma;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [AppTheme.verdeEscuro, AppTheme.verdePrincipal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -20,
            bottom: -30,
            child: Icon(Icons.sports_soccer, size: 140, color: Colors.white10),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.amarelo,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'TEMA DE ${mes.nomeMes.toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.amareloTexto,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                mes.temaGerador,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${mes.dinamicaTitulo} — ${mes.dinamicaDescricao}',
                style: const TextStyle(color: Color(0xFFD9EBC4), height: 1.4),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onWhatsApp,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.amarelo,
                      foregroundColor: AppTheme.amareloTexto,
                    ),
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text('Enviar no WhatsApp dos pais'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onCronograma,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                    icon: const Icon(Icons.calendar_month, size: 18),
                    label: const Text('Ver cronograma'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Próximo treino ───────────────────────────────────────────
class _NextTrainingCard extends StatelessWidget {
  const _NextTrainingCard({
    required this.treino,
    this.onEditar,
    this.onWhatsApp,
    this.onPresenca,
  });

  final ProximoTreino treino;
  final VoidCallback? onEditar;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onPresenca;

  @override
  Widget build(BuildContext context) {
    final obs = treino.observacao.trim();
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.event_available, color: AppTheme.verdePrincipal),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Próximo treino',
                  style: TextStyle(
                    color: AppTheme.textoSec,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: onWhatsApp,
                tooltip: 'Avisar pais no WhatsApp',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.share_outlined,
                  size: 19,
                  color: AppTheme.textoSec,
                ),
              ),
              IconButton(
                onPressed: onEditar,
                tooltip: 'Editar data e horário',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: AppTheme.verdePrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: onEditar,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF4DF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 13,
                          color: AppTheme.verdePrincipal,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            treino.dataFormatada,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.verdePrincipal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      treino.horarioFormatado,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: Color(0xFF1A2414),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${treino.turmas} · ${treino.local}',
                    style: const TextStyle(
                      color: AppTheme.textoSec,
                      fontSize: 13,
                    ),
                  ),
                  if (obs.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      obs,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.verdeEscuro,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onPresenca,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.verdePrincipal,
              ),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Abrir presença'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProximoTreinoDialog extends StatefulWidget {
  const _ProximoTreinoDialog({required this.inicial});

  final ProximoTreino inicial;

  @override
  State<_ProximoTreinoDialog> createState() => _ProximoTreinoDialogState();
}

class _ProximoTreinoDialogState extends State<_ProximoTreinoDialog> {
  late DateTime _data;
  late TimeOfDay _inicio;
  late TimeOfDay _fim;
  late final TextEditingController _turmasCtrl;
  late final TextEditingController _localCtrl;
  late final TextEditingController _obsCtrl;

  static const _atalhosTurma = [
    'Sub-7 / Sub-11 / Sub-14',
    'Sub-7',
    'Sub-11',
    'Sub-14',
  ];

  @override
  void initState() {
    super.initState();
    _data = widget.inicial.data;
    _inicio = _parseHora(
      widget.inicial.horaInicio,
      const TimeOfDay(hour: 16, minute: 0),
    );
    _fim = _parseHora(
      widget.inicial.horaFim,
      const TimeOfDay(hour: 17, minute: 30),
    );
    _turmasCtrl = TextEditingController(text: widget.inicial.turmas);
    _localCtrl = TextEditingController(text: widget.inicial.local);
    _obsCtrl = TextEditingController(text: widget.inicial.observacao);
  }

  @override
  void dispose() {
    _turmasCtrl.dispose();
    _localCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  TimeOfDay _parseHora(String raw, TimeOfDay fallback) {
    final partes = raw.split(':');
    if (partes.length != 2) return fallback;
    final h = int.tryParse(partes[0]);
    final m = int.tryParse(partes[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return fallback;
    }
    return TimeOfDay(hour: h, minute: m);
  }

  String _formatarHora(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _formatarDataPreview(DateTime d) {
    return ProximoTreino(
      data: d,
      horaInicio: _formatarHora(_inicio),
      horaFim: _formatarHora(_fim),
      turmas: '',
      local: '',
    ).dataFormatada;
  }

  Future<void> _selecionarData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
      locale: const Locale('pt', 'BR'),
      helpText: 'Data do próximo treino',
    );
    if (escolhida != null && mounted) {
      setState(() => _data = escolhida);
    }
  }

  Future<void> _selecionarHora({required bool ehInicio}) async {
    final atual = ehInicio ? _inicio : _fim;
    final escolhida = await showTimePicker(
      context: context,
      initialTime: atual,
      helpText: ehInicio ? 'Horário de início' : 'Horário de término',
      builder: (ctx, child) {
        return MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (escolhida != null && mounted) {
      setState(() {
        if (ehInicio) {
          _inicio = escolhida;
        } else {
          _fim = escolhida;
        }
      });
    }
  }

  void _salvar() {
    final turmas = _turmasCtrl.text.trim().isEmpty
        ? 'Sub-7 / Sub-11 / Sub-14'
        : _turmasCtrl.text.trim();
    final local = _localCtrl.text.trim().isEmpty
        ? 'Quadra Flor do Ananin'
        : _localCtrl.text.trim();

    Navigator.of(context).pop(
      ProximoTreino(
        data: DateTime(_data.year, _data.month, _data.day),
        horaInicio: _formatarHora(_inicio),
        horaFim: _formatarHora(_fim),
        turmas: turmas,
        local: local,
        observacao: _obsCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final minutosInicio = _inicio.hour * 60 + _inicio.minute;
    final minutosFim = _fim.hour * 60 + _fim.minute;
    final horarioInvertido = minutosFim <= minutosInicio;

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.event_available, color: AppTheme.verdePrincipal),
          SizedBox(width: 8),
          Expanded(child: Text('Editar próximo treino')),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Data do treino',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textoSec,
                ),
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: _selecionarData,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  alignment: Alignment.centerLeft,
                ),
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(_formatarDataPreview(_data)),
              ),
              const SizedBox(height: 14),
              const Text(
                'Horário do treino',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textoSec,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selecionarHora(ehInicio: true),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: Text('Início: ${_formatarHora(_inicio)}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selecionarHora(ehInicio: false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.stop_rounded, size: 20),
                      label: Text('Fim: ${_formatarHora(_fim)}'),
                    ),
                  ),
                ],
              ),
              if (horarioInvertido) ...[
                const SizedBox(height: 6),
                const Text(
                  'Atenção: o horário de fim está igual ou anterior ao início.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.vermelhoAlerta,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const Text(
                'Turmas participantes',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textoSec,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _atalhosTurma.map((opcao) {
                  final selecionada = _turmasCtrl.text.trim() == opcao;
                  return ChoiceChip(
                    label: Text(
                      opcao == 'Sub-7 / Sub-11 / Sub-14' ? 'Todas' : opcao,
                    ),
                    selected: selecionada,
                    onSelected: (_) {
                      setState(() => _turmasCtrl.text = opcao);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _turmasCtrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Turmas',
                  hintText: 'Ex.: Sub-7 / Sub-11 / Sub-14',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _localCtrl,
                decoration: const InputDecoration(
                  labelText: 'Local',
                  hintText: 'Ex.: Quadra Flor do Ananin',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _obsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Observação (opcional)',
                  hintText: 'Ex.: Trazer garrafinha de água e colete',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: _salvar,
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Salvar treino'),
        ),
      ],
    );
  }
}

// ── KPIs por faixa etária ────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.total,
    required this.sub7,
    required this.sub11,
    required this.sub14,
    this.onTapCard,
  });

  final int total;
  final int sub7;
  final int sub11;
  final int sub14;
  final VoidCallback? onTapCard;

  @override
  Widget build(BuildContext context) {
    final t = total == 0 ? 1 : total;
    final cards = [
      _StatCard(
        icon: Icons.groups,
        label: 'Total ativos',
        value: total,
        sub: 'Crianças cadastradas',
        color: AppTheme.verdeEscuro,
        percent: null,
        onTap: onTapCard,
      ),
      _StatCard(
        icon: Icons.child_care,
        label: 'Sub-7',
        value: sub7,
        sub: 'Até 7 anos',
        color: AppTheme.verdePrincipal,
        percent: sub7 / t,
        onTap: onTapCard,
      ),
      _StatCard(
        icon: Icons.sports_soccer,
        label: 'Sub-11',
        value: sub11,
        sub: '8 a 11 anos',
        color: AppTheme.azulMarinho,
        percent: sub11 / t,
        onTap: onTapCard,
      ),
      _StatCard(
        icon: Icons.emoji_events,
        label: 'Sub-14',
        value: sub14,
        sub: '12 a 14 anos',
        color: AppTheme.dourado,
        percent: sub14 / t,
        onTap: onTapCard,
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 4 : 2;
        const gap = 16.0;
        final itemW = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: itemW, child: card),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
    required this.percent,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String sub;
  final int value;
  final Color color;
  final double? percent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.borda),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        hoverColor: AppTheme.verdeClaro.withValues(alpha: 0.4),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                sub,
                style: const TextStyle(color: AppTheme.textoSec, fontSize: 12),
              ),
              if (percent != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 6,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Ações rápidas (tiles grandes, fáceis de tocar) ──────────
class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.actions});
  final List<(IconData, String, VoidCallback?)> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 5 : (c.maxWidth >= 600 ? 3 : 2);
        const gap = 14.0;
        final itemW = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final a in actions)
              SizedBox(
                width: itemW,
                height: 96,
                child: Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppTheme.borda),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: a.$3,
                    hoverColor: AppTheme.verdeClaro,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(a.$1, size: 30, color: AppTheme.verdePrincipal),
                        const SizedBox(height: 8),
                        Text(
                          a.$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ── Frequência da semana (gráfico de barras puro Flutter) ───
class _WeeklyAttendance extends StatelessWidget {
  const _WeeklyAttendance({required this.values});
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];
    final max = values.fold<int>(1, (m, v) => v > m ? v : m);
    final hoje = DateTime.now().weekday - 1;

    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Frequência da semana',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < dias.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${i < values.length ? values[i] : 0}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textoSec,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            height: 100 *
                                ((i < values.length ? values[i] : 0) / max)
                                    .clamp(0.05, 1.0),
                            decoration: BoxDecoration(
                              color: i == hoje
                                  ? AppTheme.verdePrincipal
                                  : AppTheme.verdeBarra,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(dias[i], style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Atividade recente ────────────────────────────────────────
class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.items});
  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Atividade recente',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'As presenças e cadastros do dia aparecem aqui.',
                  style: TextStyle(color: AppTheme.textoSec),
                ),
              ),
            )
          else
            for (final it in items.take(5))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppTheme.verdeClaro,
                  child: Icon(
                    it.$1,
                    size: 16,
                    color: AppTheme.verdePrincipal,
                  ),
                ),
                title: Text(
                  it.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
        ],
      ),
    );
  }
}
