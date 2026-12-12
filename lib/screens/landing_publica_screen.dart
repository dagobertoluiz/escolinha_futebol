import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/escolinha_provider.dart';
import '../widgets/field_background.dart';
import '../widgets/landing/landing_bento_section.dart';
import '../widgets/landing/landing_hero.dart';
import '../widgets/landing/landing_info_sections.dart';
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
/// - `LandingNumerosStrip` e `LandingSobreSection` — números e valores do projeto
/// - `LandingAgendaSection` — agenda fixa por turma (quando preenchida)
/// - `LandingTurmasSection` — Sub-7, Sub-11 e Sub-14
/// - `LandingDiaDeTreinoSection` — o que levar e combinados (quando ligados)
/// - `LandingInscricaoSection` — passos e botão "Criar conta de responsável"
/// - `LandingRateioSection` — os 4 passos do rateio colaborativo
/// - Galeria, equipe, depoimentos, dúvidas, contato e rodapé
///
/// Os textos ficam em `landing_conteudo.dart`; o que não foi preenchido lá
/// não aparece no site.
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
  final _sobreKey = GlobalKey();
  final _treinoKey = GlobalKey();
  final _turmasKey = GlobalKey();
  final _inscricaoKey = GlobalKey();
  final _rateioKey = GlobalKey();
  final _duvidasKey = GlobalKey();
  final _contatoKey = GlobalKey();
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
    final espaco = SizedBox(height: isMobile ? 28 : 40);
    final evento = LandingEventoSection.eventoVisivel(DateTime.now());

    return FieldBackground(
      style: FieldStyle.jogoSuave,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            LandingTopBar(
              elevado: _cabecalhoElevado,
              onIrTopo: _rolarParaTopo,
              links: [
                ('Sobre', () => _rolarPara(_sobreKey)),
                ('Próximo treino', () => _rolarPara(_treinoKey)),
                ('Turmas', () => _rolarPara(_turmasKey)),
                ('Inscrição', () => _rolarPara(_inscricaoKey)),
                ('Rateio', () => _rolarPara(_rateioKey)),
                ('Dúvidas', () => _rolarPara(_duvidasKey)),
                ('Contato', () => _rolarPara(_contatoKey)),
              ],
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
                              if (evento != null) ...[
                                LandingEventoSection(evento: evento),
                                espaco,
                              ],
                              const LandingNumerosStrip(),
                              espaco,
                              KeyedSubtree(
                                key: _sobreKey,
                                child: const LandingSobreSection(),
                              ),
                              espaco,
                              LandingBentoSection(
                                mesAtual: mesAtual,
                                treino: treino,
                                treinoSectionKey: _treinoKey,
                              ),
                              if (LandingAgendaSection.visivel) ...[
                                espaco,
                                const LandingAgendaSection(),
                              ],
                              espaco,
                              KeyedSubtree(
                                key: _turmasKey,
                                child: LandingTurmasSection(
                                  onSelecionarTurma:
                                      widget.onEntrarComoResponsavel,
                                ),
                              ),
                              if (LandingDiaDeTreinoSection.visivel) ...[
                                espaco,
                                const LandingDiaDeTreinoSection(),
                              ],
                              espaco,
                              KeyedSubtree(
                                key: _inscricaoKey,
                                child: LandingInscricaoSection(
                                  onCriarContaResponsavel:
                                      widget.onEntrarComoResponsavel,
                                ),
                              ),
                              espaco,
                              KeyedSubtree(
                                key: _rateioKey,
                                child: const LandingRateioSection(),
                              ),
                              if (LandingGaleriaSection.visivel) ...[
                                espaco,
                                const LandingGaleriaSection(),
                              ],
                              if (LandingEquipeSection.visivel) ...[
                                espaco,
                                const LandingEquipeSection(),
                              ],
                              if (LandingDepoimentosSection.visivel) ...[
                                espaco,
                                const LandingDepoimentosSection(),
                              ],
                              espaco,
                              KeyedSubtree(
                                key: _duvidasKey,
                                child: const LandingFaqSection(),
                              ),
                              espaco,
                              KeyedSubtree(
                                key: _contatoKey,
                                child: const LandingContatoSection(),
                              ),
                              SizedBox(height: isMobile ? 40 : 56),
                              LandingRodape(
                                onAreaResponsaveis:
                                    widget.onEntrarComoResponsavel,
                                onEntrarEquipe: widget.onEntrar,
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
