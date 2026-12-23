import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/proximo_treino.dart';
import '../providers/escolinha_provider.dart';
import '../services/whatsapp_service.dart';
import '../theme/app_theme.dart';

/// Card vivo de Próximo Treino com cronômetro regressivo sincronizado.
/// - Para monitores (`modoMonitor: true`): permite iniciar, encerrar, editar,
///   abrir QR de presença e disparar avisos de início/fim no grupo do WhatsApp.
/// - Para pais (`modoMonitor: false`): exibe ao vivo se o treino está agendado,
///   em andamento (com contagem regressiva) ou encerrado (hora de buscar).
class ProximoTreinoCard extends StatefulWidget {
  const ProximoTreinoCard({
    super.key,
    required this.treino,
    required this.modoMonitor,
    this.onEditar,
    this.onPresenca,
  });

  final ProximoTreino treino;
  final bool modoMonitor;
  final VoidCallback? onEditar;
  final VoidCallback? onPresenca;

  @override
  State<ProximoTreinoCard> createState() => _ProximoTreinoCardState();
}

class _ProximoTreinoCardState extends State<ProximoTreinoCard> {
  Timer? _ticker;
  DateTime _agora = DateTime.now();
  String? _autoEncerradoIniciadoEm;

  @override
  void initState() {
    super.initState();
    _sincronizarTicker();
  }

  @override
  void didUpdateWidget(covariant ProximoTreinoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.treino.status != widget.treino.status ||
        oldWidget.treino.iniciadoEm != widget.treino.iniciadoEm ||
        oldWidget.treino.data != widget.treino.data ||
        oldWidget.treino.horaInicio != widget.treino.horaInicio) {
      _agora = DateTime.now();
      _sincronizarTicker();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _sincronizarTicker() {
    _ticker?.cancel();
    _ticker = null;
    if (!widget.treino.estaEmAndamento && !widget.treino.estaAgendado) return;

    if (widget.treino.estaEmAndamento) {
      _verificarTempoEsgotado();
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _agora = DateTime.now());
      if (widget.treino.estaEmAndamento) {
        _verificarTempoEsgotado();
      }
    });
  }

  void _verificarTempoEsgotado() {
    if (!widget.modoMonitor) return;
    final treino = widget.treino;
    if (!treino.tempoEsgotado(_agora)) return;

    final chave = treino.iniciadoEm?.toIso8601String() ?? 'sem_inicio';
    if (_autoEncerradoIniciadoEm == chave) return;
    _autoEncerradoIniciadoEm = chave;

    _concluirTreinoAutomaticamente();
  }

  Future<void> _concluirTreinoAutomaticamente() async {
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
    final provider = context.read<EscolinhaProvider>();
    await provider.encerrarProximoTreino();
    if (!mounted) return;
    await _perguntarAvisoWhatsAppFim(automatico: true);
  }

  Future<void> _iniciarTreino() async {
    final provider = context.read<EscolinhaProvider>();
    await provider.iniciarProximoTreino();
    if (!mounted) return;

    final enviar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.play_circle_filled, color: AppTheme.verdePrincipal),
            SizedBox(width: 8),
            Expanded(child: Text('Treino iniciado!')),
          ],
        ),
        content: Text(
          'O cronômetro regressivo (${provider.proximoTreino.duracaoFormatada}) já está rodando para toda a equipe e para os pais.\n\nDeseja abrir o WhatsApp agora com o aviso de início pronto para o grupo dos pais?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Agora não'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.verdePrincipal,
            ),
            icon: const Icon(Icons.share, size: 18),
            label: const Text('Avisar no WhatsApp'),
          ),
        ],
      ),
    );

    if (enviar == true && mounted) {
      _enviarWhatsAppInicio();
    }
  }

  Future<void> _encerrarTreinoManual() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.flag_circle, color: AppTheme.laranjaAlerta),
            SizedBox(width: 8),
            Expanded(child: Text('Encerrar treino agora?')),
          ],
        ),
        content: const Text(
          'O cronômetro será finalizado e o status mudará para "Treino encerrado" para todos os monitores e pais.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Continuar treino'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.laranjaAlerta,
            ),
            icon: const Icon(Icons.stop_circle_outlined, size: 18),
            label: const Text('Encerrar treino'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;
    final provider = context.read<EscolinhaProvider>();
    await provider.encerrarProximoTreino();
    if (!mounted) return;
    await _perguntarAvisoWhatsAppFim(automatico: false);
  }

  Future<void> _perguntarAvisoWhatsAppFim({required bool automatico}) async {
    final enviar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.sports_score, color: AppTheme.verdePrincipal),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                automatico
                    ? 'Tempo do treino encerrado!'
                    : 'Treino encerrado!',
              ),
            ),
          ],
        ),
        content: Text(
          automatico
              ? 'O cronômetro chegou a 00:00:00! Deseja abrir o WhatsApp agora para avisar o grupo dos pais que já podem buscar a criançada?'
              : 'Deseja abrir o WhatsApp agora com o aviso de encerramento pronto para o grupo dos pais?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Depois'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.verdePrincipal,
            ),
            icon: const Icon(Icons.share, size: 18),
            label: const Text('Avisar pais no WhatsApp'),
          ),
        ],
      ),
    );

    if (enviar == true && mounted) {
      _enviarWhatsAppFim();
    }
  }

  void _enviarWhatsAppAgendado() {
    final msg = WhatsAppService.montarMensagemProximoTreino(widget.treino);
    WhatsAppService.abrirConversa(telefone: '', mensagem: msg);
  }

  void _enviarWhatsAppInicio() {
    final msg = WhatsAppService.montarMensagemInicioTreino(widget.treino);
    WhatsAppService.abrirConversa(telefone: '', mensagem: msg);
  }

  void _enviarWhatsAppFim() {
    final msg = WhatsAppService.montarMensagemFimTreino(widget.treino);
    WhatsAppService.abrirConversa(telefone: '', mensagem: msg);
  }

  @override
  Widget build(BuildContext context) {
    final treino = widget.treino;
    final obs = treino.observacao.trim();
    final restante = treino.tempoRestante(_agora);
    final progresso = treino.progresso(_agora);
    final emAndamento = treino.estaEmAndamento;
    final encerrado = treino.estaEncerrado;

    final corBorda = emAndamento
        ? AppTheme.verdePrincipal
        : encerrado
            ? AppTheme.laranjaAlerta.withValues(alpha: 0.55)
            : AppTheme.borda;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: corBorda,
          width: emAndamento ? 1.8 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Cabeçalho
          Row(
            children: [
              Icon(
                emAndamento
                    ? Icons.timer
                    : encerrado
                        ? Icons.sports_score
                        : Icons.event_available,
                color: emAndamento
                    ? AppTheme.verdePrincipal
                    : encerrado
                        ? AppTheme.laranjaAlerta
                        : AppTheme.verdePrincipal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  emAndamento
                      ? 'Treino em andamento'
                      : encerrado
                          ? 'Treino encerrado'
                          : 'Próximo treino',
                  style: TextStyle(
                    color: emAndamento
                        ? AppTheme.verdePrincipal
                        : encerrado
                            ? AppTheme.laranjaAlerta
                            : AppTheme.textoSec,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.modoMonitor) ...[
                IconButton(
                  onPressed: emAndamento
                      ? _enviarWhatsAppInicio
                      : encerrado
                          ? _enviarWhatsAppFim
                          : _enviarWhatsAppAgendado,
                  tooltip: emAndamento
                      ? 'Reenviar aviso de início no WhatsApp'
                      : encerrado
                          ? 'Avisar encerramento no WhatsApp'
                          : 'Avisar próximo treino no WhatsApp',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.share_outlined,
                    size: 19,
                    color: AppTheme.textoSec,
                  ),
                ),
                IconButton(
                  onPressed: widget.onEditar,
                  tooltip: 'Editar data e horário',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: AppTheme.verdePrincipal,
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 8),

          // Corpo principal (status + cronômetro ou horário)
          InkWell(
            onTap: widget.modoMonitor ? widget.onEditar : null,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selo de data ou status ao vivo
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: emAndamento
                              ? AppTheme.verdePrincipal
                              : encerrado
                                  ? const Color(0xFFFFF3E0)
                                  : const Color(0xFFEAF4DF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              emAndamento
                                  ? Icons.circle
                                  : encerrado
                                      ? Icons.flag
                                      : Icons.calendar_today,
                              size: emAndamento ? 10 : 13,
                              color: emAndamento
                                  ? AppTheme.amarelo
                                  : encerrado
                                      ? AppTheme.laranjaAlerta
                                      : AppTheme.verdePrincipal,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              emAndamento
                                  ? 'AO VIVO • ${treino.dataFormatada}'
                                  : encerrado
                                      ? 'ENCERRADO${treino.horaEncerramentoFormatada != null ? ' ÀS ${treino.horaEncerramentoFormatada}' : ''}'
                                      : treino.dataFormatada,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: emAndamento
                                    ? Colors.white
                                    : encerrado
                                        ? AppTheme.laranjaAlerta
                                        : AppTheme.verdePrincipal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (emAndamento) ...[
                    const Text(
                      'Tempo restante',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textoSec,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        ProximoTreino.formatarContagem(restante),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          fontFeatures: [FontFeature.tabularFigures()],
                          color: AppTheme.verdeEscuro,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progresso,
                        minHeight: 7,
                        backgroundColor: const Color(0xFFEAF4DF),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.verdePrincipal,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Horário: ${treino.horarioFormatado} · ${treino.turmas}',
                      style: const TextStyle(
                        color: AppTheme.textoSec,
                        fontSize: 12.5,
                      ),
                    ),
                    Text(
                      treino.local,
                      style: const TextStyle(
                        color: AppTheme.textoSec,
                        fontSize: 12.5,
                      ),
                    ),
                  ] else if (encerrado) ...[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        treino.horarioFormatado,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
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
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppTheme.amarelo.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Text(
                        widget.modoMonitor
                            ? 'Treino concluído! Envie o aviso de saída no WhatsApp dos pais ou reagende o próximo encontro.'
                            : 'O treino terminou! Já podem buscar a criançada em ${treino.local}.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5D4037),
                        ),
                      ),
                    ),
                  ] else ...[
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
                    const SizedBox(height: 10),
                    Builder(
                      builder: (_) {
                        final ateInicio = treino.tempoAteInicio(_agora);
                        final chegouHora = ateInicio == Duration.zero;
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: chegouHora
                                ? const Color(0xFFFFF8E1)
                                : const Color(0xFFEAF4DF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: (chegouHora
                                      ? AppTheme.amarelo
                                      : AppTheme.verdePrincipal)
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: chegouHora
                              ? const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.sports_soccer,
                                      size: 16,
                                      color: AppTheme.verdeEscuro,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Hora de começar!',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.verdeEscuro,
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        'Faltam para começar',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textoSec,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      ProximoTreino.formatarContagem(ateInicio),
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                        color: AppTheme.verdeEscuro,
                                      ),
                                    ),
                                  ],
                                ),
                        );
                      },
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
                ],
              ),
            ),
          ),

          // Botões de ação exclusivos para Monitores
          if (widget.modoMonitor) ...[
            const SizedBox(height: 12),
            if (treino.estaAgendado) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _iniciarTreino,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.amarelo,
                    foregroundColor: AppTheme.amareloTexto,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text(
                    'Iniciar treino',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: widget.onPresenca,
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: const Text('Abrir presença'),
                ),
              ),
            ] else if (emAndamento) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _enviarWhatsAppInicio,
                      icon: const Icon(Icons.share, size: 17),
                      label: const Text('WhatsApp'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _encerrarTreinoManual,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.laranjaAlerta,
                      ),
                      icon: const Icon(Icons.stop_circle_outlined, size: 18),
                      label: const Text('Encerrar'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: widget.onPresenca,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.verdePrincipal,
                  ),
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: const Text('Abrir presença'),
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _enviarWhatsAppFim,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.amarelo,
                    foregroundColor: AppTheme.amareloTexto,
                  ),
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text(
                    'Avisar fim no WhatsApp',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onEditar,
                      icon: const Icon(Icons.event_repeat, size: 17),
                      label: const Text('Reagendar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onPresenca,
                      icon: const Icon(Icons.fact_check_outlined, size: 17),
                      label: const Text('Presença'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
