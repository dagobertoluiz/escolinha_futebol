import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/cronograma_mes.dart';
import '../../models/proximo_treino.dart';
import 'landing_tokens.dart';

/// Bloco Bento da página inicial:
/// - Esquerda: "O que é a escolinha" + card amarelo "Tema do Mês" (dado real)
/// - Direita: card escuro "Próximo treino" (dado real + cronômetro ao vivo)
class LandingBentoSection extends StatelessWidget {
  const LandingBentoSection({
    super.key,
    required this.mesAtual,
    required this.treino,
    this.treinoSectionKey,
  });

  final CronogramaMes mesAtual;
  final ProximoTreino treino;
  final Key? treinoSectionKey;

  @override
  Widget build(BuildContext context) {
    final cardSobre = Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1410261A),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O QUE É A ESCOLINHA',
            style: LandingTokens.body(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: LandingTokens.eyebrowVerde,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Um projeto colaborativo: monitores organizam, famílias participam juntas.',
            style: LandingTokens.display(
              fontSize: 27,
              height: 1.15,
              color: LandingTokens.textoEscuro,
            ),
          ),
        ],
      ),
    );

    final cardTema = Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: LandingTokens.amareloBotao,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: LandingTokens.textoEscuro,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.emoji_events_outlined,
              color: LandingTokens.amareloBotao,
              size: 24,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TEMA DE ${mesAtual.nomeMes.toUpperCase()}',
                  style: LandingTokens.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                    color: LandingTokens.amareloEyebrow,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  mesAtual.temaGerador,
                  style: LandingTokens.display(
                    fontSize: 22,
                    color: LandingTokens.textoEscuro,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  mesAtual.focoEducativo,
                  style: LandingTokens.body(
                    fontSize: 15,
                    height: 1.5,
                    color: LandingTokens.amareloTexto,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final cardTreino = _LandingProximoTreinoDarkCard(
      key: treinoSectionKey,
      treino: treino,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 820;
        if (wide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 54,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      cardSobre,
                      const SizedBox(height: 18),
                      Expanded(child: cardTema),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(flex: 42, child: cardTreino),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            cardSobre,
            const SizedBox(height: 18),
            cardTema,
            const SizedBox(height: 18),
            cardTreino,
          ],
        );
      },
    );
  }
}

class _LandingProximoTreinoDarkCard extends StatefulWidget {
  const _LandingProximoTreinoDarkCard({
    super.key,
    required this.treino,
  });

  final ProximoTreino treino;

  @override
  State<_LandingProximoTreinoDarkCard> createState() =>
      _LandingProximoTreinoDarkCardState();
}

class _LandingProximoTreinoDarkCardState
    extends State<_LandingProximoTreinoDarkCard> {
  Timer? _ticker;
  DateTime _agora = DateTime.now();

  @override
  void initState() {
    super.initState();
    _sincronizarTicker();
  }

  @override
  void didUpdateWidget(covariant _LandingProximoTreinoDarkCard oldWidget) {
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
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _agora = DateTime.now());
      }
    });
  }

  List<String> _extrairTurmas(String raw) {
    final partes = raw
        .split(RegExp(r'[/,•·|]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return partes.isEmpty ? const ['Sub-7', 'Sub-11', 'Sub-14'] : partes;
  }

  @override
  Widget build(BuildContext context) {
    final treino = widget.treino;
    final emAndamento = treino.estaEmAndamento;
    final encerrado = treino.estaEncerrado;
    final turmas = _extrairTurmas(treino.turmas);
    final obs = treino.observacao.trim();

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: LandingTokens.verdeEscuroHero,
        borderRadius: BorderRadius.circular(24),
        border: emAndamento
            ? Border.all(color: LandingTokens.verdeLimao, width: 1.8)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Topo: rótulo + pílula de data/status
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                emAndamento
                    ? 'TREINO AO VIVO'
                    : encerrado
                        ? 'TREINO ENCERRADO'
                        : 'PRÓXIMO TREINO',
                style: LandingTokens.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                  color: encerrado
                      ? LandingTokens.amareloBotao
                      : LandingTokens.verdeLimao,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: (encerrado
                          ? LandingTokens.amareloBotao
                          : LandingTokens.verdeLimao)
                      .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  encerrado && treino.horaEncerramentoFormatada != null
                      ? 'Encerrado às ${treino.horaEncerramentoFormatada}'
                      : treino.dataFormatada,
                  style: LandingTokens.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: encerrado
                        ? LandingTokens.amareloBotao
                        : LandingTokens.verdeLimao,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Centro: horário grande OU cronômetro regressivo ao vivo
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (emAndamento) ...[
                Text(
                  'Tempo restante',
                  style: LandingTokens.body(
                    fontSize: 13,
                    color: LandingTokens.textoSuaveHero,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    ProximoTreino.formatarContagem(
                      treino.tempoRestante(_agora),
                    ),
                    style: LandingTokens.display(
                      fontSize: 58,
                      height: 1.0,
                      letterSpacing: -1.0,
                      color: LandingTokens.verdeLimao,
                    ).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: treino.progresso(_agora),
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      LandingTokens.verdeLimao,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${treino.horarioFormatado} • ${treino.local}',
                  style: LandingTokens.body(
                    fontSize: 15,
                    color: LandingTokens.textoSuaveHero,
                  ),
                ),
              ] else ...[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: RichText(
                    text: TextSpan(
                      style: LandingTokens.display(
                        fontSize: 60,
                        height: 1.0,
                        letterSpacing: -1.8,
                        color: LandingTokens.textoClaro,
                      ),
                      children: [
                        TextSpan(text: treino.horaInicio),
                        TextSpan(
                          text: ' – ',
                          style: LandingTokens.display(
                            fontSize: 60,
                            height: 1.0,
                            color: LandingTokens.tracoHorario,
                          ),
                        ),
                        TextSpan(text: treino.horaFim),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  treino.local,
                  style: LandingTokens.body(
                    fontSize: 15,
                    color: LandingTokens.textoSuaveHero,
                  ),
                ),
                if (encerrado) ...[
                  const SizedBox(height: 10),
                  Text(
                    'O treino terminou! Já podem buscar a criançada na quadra.',
                    style: LandingTokens.body(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: LandingTokens.amareloBotao,
                    ),
                  ),
                ] else if (obs.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    obs,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LandingTokens.body(
                      fontSize: 13.5,
                      color: LandingTokens.verdeLimao,
                    ),
                  ),
                ],
              ],
            ],
          ),

          const SizedBox(height: 24),

          // Rodapé: pílulas das turmas + contagem regressiva até o início (quando agendado)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in turmas)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        t,
                        style: LandingTokens.body(
                          fontSize: 14,
                          color: LandingTokens.textoClaro,
                        ),
                      ),
                    ),
                ],
              ),
              if (treino.estaAgendado) ...[
                const SizedBox(height: 16),
                Builder(
                  builder: (_) {
                    final ateInicio = treino.tempoAteInicio(_agora);
                    final chegouHora = ateInicio == Duration.zero;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: (chegouHora
                                  ? LandingTokens.amareloBotao
                                  : LandingTokens.verdeLimao)
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: chegouHora
                          ? Row(
                              children: [
                                const Icon(
                                  Icons.sports_soccer,
                                  size: 20,
                                  color: LandingTokens.amareloBotao,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Hora de começar!',
                                    style: LandingTokens.display(
                                      fontSize: 20,
                                      color: LandingTokens.amareloBotao,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    'Faltam para começar',
                                    style: LandingTokens.body(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: LandingTokens.textoSuaveHero,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  ProximoTreino.formatarContagem(ateInicio),
                                  style: LandingTokens.display(
                                    fontSize: 24,
                                    color: LandingTokens.verdeLimao,
                                    letterSpacing: 0.5,
                                  ).copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    );
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
