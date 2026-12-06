import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'landing_tokens.dart';

/// Cabeçalho Hero da página inicial:
/// - Fotos de fundo com crossfade + zoom lento (Ken Burns)
/// - Filtro verde + gradiente legível
/// - Barra de navegação com âncoras e botão "Entrar — Equipe"
/// - Título "Futebol da Criançada", pílulas e botões principais
/// - Respeita `prefers-reduced-motion` (`MediaQuery.disableAnimationsOf`)
class LandingHero extends StatefulWidget {
  const LandingHero({
    super.key,
    required this.onEntrar,
    required this.onEntrarComoResponsavel,
    required this.onIrTurmas,
    required this.onIrProximoTreino,
    required this.onIrRateio,
  });

  final VoidCallback onEntrar;
  final VoidCallback onEntrarComoResponsavel;
  final VoidCallback onIrTurmas;
  final VoidCallback onIrProximoTreino;
  final VoidCallback onIrRateio;

  @override
  State<LandingHero> createState() => _LandingHeroState();
}

class _LandingHeroState extends State<LandingHero>
    with TickerProviderStateMixin {
  late final AnimationController _slideCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: LandingHeroConfig.totalDuration,
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduzir = MediaQuery.disableAnimationsOf(context);
    if (reduzir) {
      _slideCtrl.stop();
      _pulseCtrl.stop();
    } else {
      if (!_slideCtrl.isAnimating) {
        _slideCtrl.repeat();
      }
      if (!_pulseCtrl.isAnimating) {
        _pulseCtrl.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  /// Calcula opacidade e escala Ken Burns (1.02 -> 1.14) equivalentes ao `@keyframes kb`.
  (double opacity, double scale) _estadoSlide(int index, double globalT, int total) {
    if (total <= 1) return (1.0, 1.04);
    final slot = 1.0 / total;
    final offset = index * slot;
    // Adianta 25% de um slide no início para começar já visível, igual ao CSS
    final localT = (globalT - offset + slot * 0.25) % 1.0;

    final fadeInEnd = slot * 0.20; // 5% de 24s em 4 slides
    final holdEnd = slot * 0.80; // 20%
    final fadeOutEnd = slot * 1.04; // 26%

    double opacity;
    if (localT < fadeInEnd) {
      opacity = (localT / fadeInEnd).clamp(0.0, 1.0);
    } else if (localT < holdEnd) {
      opacity = 1.0;
    } else if (localT < fadeOutEnd) {
      opacity = (1.0 - (localT - holdEnd) / (fadeOutEnd - holdEnd)).clamp(0.0, 1.0);
    } else {
      opacity = 0.0;
    }

    final zoomProgress = (localT / fadeOutEnd).clamp(0.0, 1.0);
    final scale = 1.02 + 0.12 * zoomProgress;
    return (opacity, scale);
  }

  int _indiceSlideAtivo(double globalT, int total) {
    if (total <= 1) return 0;
    final slot = 1.0 / total;
    final ajustado = (globalT + slot * 0.15) % 1.0;
    return (ajustado / slot).floor().clamp(0, total - 1);
  }

  Widget _buildImagemSlide(String assetPath) {
    if (assetPath.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        assetPath,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduzir = MediaQuery.disableAnimationsOf(context);
    final fotos = LandingHeroConfig.backgroundImages;
    final largura = MediaQuery.sizeOf(context).width;
    final isMobile = largura < 720;
    final padH = isMobile ? 20.0 : 32.0;
    final tituloSize = (largura * 0.064).clamp(42.0, 84.0);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
      child: Container(
        constraints: BoxConstraints(minHeight: isMobile ? 540 : 620),
        color: LandingTokens.verdeEscuroHero,
        child: Stack(
          children: [
            // 1. Fotos de fundo passando (crossfade + Ken Burns zoom lento)
            Positioned.fill(
              child: Transform.scale(
                scale: 1.06,
                child: LandingHeroConfig.blurSigma > 0
                    ? ImageFiltered(
                        imageFilter: ImageFilter.blur(
                          sigmaX: LandingHeroConfig.blurSigma,
                          sigmaY: LandingHeroConfig.blurSigma,
                        ),
                        child: _buildSlideshow(fotos, reduzir),
                      )
                    : _buildSlideshow(fotos, reduzir),
              ),
            ),

            // 2. Filtro verde multiplicado por cima das fotos (--overlay)
            Positioned.fill(
              child: ColoredBox(
                color: LandingTokens.verdeEscuroHero.withValues(
                  alpha: LandingHeroConfig.greenOverlayOpacity,
                ),
              ),
            ),

            // 3. Gradiente esquerdo -> direito para máxima leitura do título
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: const [0.0, 0.55, 1.0],
                    colors: [
                      LandingTokens.verdeEscuroHero.withValues(alpha: 0.92),
                      LandingTokens.verdeEscuroHero.withValues(alpha: 0.58),
                      LandingTokens.verdeEscuroHero.withValues(alpha: 0.28),
                    ],
                  ),
                ),
              ),
            ),

            // 4. Conteúdo do Hero
            SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(padH, 20, padH, 48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Barra de navegação superior
                        Wrap(
                          spacing: 16,
                          runSpacing: 12,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: LandingTokens.verdeLimao,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.sports_soccer,
                                    size: 20,
                                    color: LandingTokens.verdeEscuroHero,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Futebol da Criançada',
                                  style: LandingTokens.display(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: LandingTokens.textoClaro,
                                  ),
                                ),
                              ],
                            ),
                            Wrap(
                              spacing: 4,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (!isMobile) ...[
                                  _NavLink(
                                    label: 'Turmas',
                                    onTap: widget.onIrTurmas,
                                  ),
                                  _NavLink(
                                    label: 'Próximo treino',
                                    onTap: widget.onIrProximoTreino,
                                  ),
                                  _NavLink(
                                    label: 'Rateio',
                                    onTap: widget.onIrRateio,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                OutlinedButton(
                                  onPressed: widget.onEntrar,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: LandingTokens.textoClaro,
                                    side: BorderSide(
                                      color: LandingTokens.textoClaro
                                          .withValues(alpha: 0.35),
                                    ),
                                    shape: const StadiumBorder(),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 12,
                                    ),
                                  ),
                                  child: Text(
                                    'Entrar — Equipe',
                                    style: LandingTokens.body(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                      color: LandingTokens.textoClaro,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        SizedBox(height: isMobile ? 32 : 48),

                        // Bloco principal do Hero (esquerda título + direita chips/botões)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final ladoALado = constraints.maxWidth >= 860;
                            final blocoEsquerdo = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Pílula "CONDOMÍNIO FLOR DO ANANIN" com pontinho pulsante
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: LandingTokens.verdeLimao
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedBuilder(
                                        animation: _pulseCtrl,
                                        builder: (_, __) {
                                          final op = reduzir
                                              ? 1.0
                                              : 0.35 + 0.65 * _pulseCtrl.value;
                                          return Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: LandingTokens.verdeLimao
                                                  .withValues(alpha: op),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'CONDOMÍNIO FLOR DO ANANIN',
                                        style: LandingTokens.body(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: LandingTokens.verdeLimao,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                RichText(
                                  text: TextSpan(
                                    style: LandingTokens.display(
                                      fontSize: tituloSize,
                                      fontWeight: FontWeight.w700,
                                      height: 0.96,
                                      letterSpacing: -1.8,
                                      color: LandingTokens.textoClaro,
                                    ),
                                    children: [
                                      const TextSpan(text: 'Futebol da\n'),
                                      TextSpan(
                                        text: 'Criançada',
                                        style: LandingTokens.display(
                                          fontSize: tituloSize,
                                          fontWeight: FontWeight.w700,
                                          height: 0.96,
                                          letterSpacing: -1.8,
                                          color: LandingTokens.verdeLimao,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 560),
                                  child: Text(
                                    'Escolinha de futebol infantil feita para a diversão das crianças — sem mensalidade, sem venda e sem lucro.',
                                    style: LandingTokens.body(
                                      fontSize: isMobile ? 16 : 18,
                                      height: 1.55,
                                      color: LandingTokens.textoSuaveHero,
                                    ),
                                  ),
                                ),
                              ],
                            );

                            final blocoDireito = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _HeroTagPill('Diversão em primeiro lugar'),
                                    _HeroTagPill('100% colaborativa'),
                                    _HeroTagPill('Uniforme no rateio'),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    FilledButton(
                                      onPressed: widget.onEntrarComoResponsavel,
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            LandingTokens.amareloBotao,
                                        foregroundColor:
                                            LandingTokens.textoEscuro,
                                        minimumSize: const Size(0, 48),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 22,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Área dos Responsáveis',
                                            style: LandingTokens.body(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: LandingTokens.textoEscuro,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                    FilledButton(
                                      onPressed: widget.onEntrar,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: LandingTokens.textoClaro
                                            .withValues(alpha: 0.12),
                                        foregroundColor:
                                            LandingTokens.textoClaro,
                                        minimumSize: const Size(0, 48),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: Text(
                                        'Entrar — Equipe',
                                        style: LandingTokens.body(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: LandingTokens.textoClaro,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );

                            if (ladoALado) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(flex: 6, child: blocoEsquerdo),
                                  const SizedBox(width: 32),
                                  SizedBox(width: 390, child: blocoDireito),
                                ],
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                blocoEsquerdo,
                                const SizedBox(height: 28),
                                blocoDireito,
                              ],
                            );
                          },
                        ),

                        SizedBox(height: isMobile ? 32 : 48),

                        // Rodapé do Hero: indicadores de slide + selo LGPD
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            AnimatedBuilder(
                              animation: _slideCtrl,
                              builder: (_, __) {
                                final ativo = reduzir
                                    ? 0
                                    : _indiceSlideAtivo(
                                        _slideCtrl.value,
                                        fotos.length,
                                      );
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (var i = 0; i < fotos.length; i++)
                                      AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        margin: const EdgeInsets.only(right: 6),
                                        width: i == ativo ? 28 : 12,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          color: i == ativo
                                              ? LandingTokens.verdeLimao
                                              : LandingTokens.textoClaro
                                                  .withValues(alpha: 0.35),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_user_outlined,
                                  size: 16,
                                  color: LandingTokens.textoSuaveHero,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Só usamos fotos com autorização dos responsáveis',
                                    style: LandingTokens.body(
                                      fontSize: 13,
                                      color: LandingTokens.textoSuaveHero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlideshow(List<String> fotos, bool reduzir) {
    if (fotos.isEmpty) return const SizedBox.shrink();
    if (reduzir) {
      return _buildImagemSlide(fotos.first);
    }

    return AnimatedBuilder(
      animation: _slideCtrl,
      builder: (_, __) {
        final t = _slideCtrl.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < fotos.length; i++)
              Builder(
                builder: (_) {
                  final (op, sc) = _estadoSlide(i, t, fotos.length);
                  if (op <= 0.005) return const SizedBox.shrink();
                  return Opacity(
                    opacity: op,
                    child: Transform.scale(
                      scale: sc,
                      child: _buildImagemSlide(fotos[i]),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: LandingTokens.textoSuaveHero,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      child: Text(
        label,
        style: LandingTokens.body(
          fontSize: 15,
          color: LandingTokens.textoSuaveHero,
        ),
      ),
    );
  }
}

class _HeroTagPill extends StatelessWidget {
  const _HeroTagPill(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: LandingTokens.textoClaro.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        texto,
        style: LandingTokens.body(
          fontSize: 13,
          color: LandingTokens.textoPilulaHero,
        ),
      ),
    );
  }
}
