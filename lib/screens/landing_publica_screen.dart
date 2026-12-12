import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/escolinha_provider.dart';
import '../widgets/field_background.dart';
import '../widgets/landing/landing_bento_section.dart';
import '../widgets/landing/landing_cta_section.dart';
import '../widgets/landing/landing_hero.dart';
import '../widgets/landing/landing_rateio_section.dart';
import '../widgets/landing/landing_top_bar.dart';
import '../widgets/landing/landing_turmas_section.dart';

/// Página pública inicial (Web, antes do login).
///
/// Reúne os componentes modulares do novo layout:
/// - `FieldBackground(style: FieldStyle.jogoSuave)` — animação 5x5 original preservada
/// - `LandingTopBar` — cabeçalho fixo no topo sem cobrir o conteúdo
/// - `LandingHero` — título, chamada, botões legíveis e vitrine ilustrada sem corte
/// - `LandingBentoSection` — sobre + tema do mês real + próximo treino real/ao vivo
/// - `LandingTurmasSection` — Sub-7, Sub-11 e Sub-14
/// - `LandingRateioSection` — os 4 passos do rateio colaborativo
/// - `LandingCtaSection` — chamada final "Criar conta de responsável"
class LandingPublicaScreen extends StatefulWidget {
  const LandingPublicaScreen({
    super.key,
    required this.onEntrar,
    required this.onEntrarComoResponsavel,
  });

  final VoidCallback onEntrar;
  final VoidCallback onEntrarComoResponsavel;

  @override
  State<LandingPublicaScreen> createState() => _LandingPublicaScreenState();
}

class _LandingPublicaScreenState extends State<LandingPublicaScreen> {
  final _scrollController = ScrollController();
  final _treinoKey = GlobalKey();
  final _turmasKey = GlobalKey();
  final _rateioKey = GlobalKey();
  bool _cabecalhoElevado = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final elevado = _scrollController.hasClients && _scrollController.offset > 8;
    if (elevado != _cabecalhoElevado) {
      setState(() => _cabecalhoElevado = elevado);
    }
  }

  void _rolarParaTopo() {
    if (!_scrollController.hasClients) return;
    final reduzir = MediaQuery.disableAnimationsOf(context);
    if (reduzir) {
      _scrollController.jumpTo(0);
    } else {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _rolarPara(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    final reduzir = MediaQuery.disableAnimationsOf(context);
    Scrollable.ensureVisible(
      ctx,
      duration: reduzir ? Duration.zero : const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final treino = provider.proximoTreino;
    final mesAtual = provider.cronogramaDoMes(DateTime.now().month);
    final isMobile = MediaQuery.sizeOf(context).width < 680;

    return FieldBackground(
      style: FieldStyle.jogoSuave,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            LandingTopBar(
              elevado: _cabecalhoElevado,
              onIrTopo: _rolarParaTopo,
              onIrTurmas: () => _rolarPara(_turmasKey),
              onIrProximoTreino: () => _rolarPara(_treinoKey),
              onIrRateio: () => _rolarPara(_rateioKey),
              onEntrar: widget.onEntrar,
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LandingHero(
                      onEntrar: widget.onEntrar,
                      onEntrarComoResponsavel: widget.onEntrarComoResponsavel,
                    ),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            isMobile ? 16 : 24,
                            isMobile ? 36 : 56,
                            isMobile ? 16 : 24,
                            48,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              LandingBentoSection(
                                mesAtual: mesAtual,
                                treino: treino,
                                treinoSectionKey: _treinoKey,
                              ),
                              SizedBox(height: isMobile ? 28 : 40),
                              KeyedSubtree(
                                key: _turmasKey,
                                child: LandingTurmasSection(
                                  onSelecionarTurma:
                                      widget.onEntrarComoResponsavel,
                                ),
                              ),
                              SizedBox(height: isMobile ? 28 : 40),
                              KeyedSubtree(
                                key: _rateioKey,
                                child: const LandingRateioSection(),
                              ),
                              SizedBox(height: isMobile ? 40 : 56),
                              LandingCtaSection(
                                onCriarContaResponsavel:
                                    widget.onEntrarComoResponsavel,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
