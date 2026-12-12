import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'landing_tokens.dart';

/// Bloco Hero da página inicial:
/// - Fundo verde escuro limpo para máxima legibilidade do título, pílulas e botões
/// - Vitrine ilustrada separada (com margem e proporção 16:9, sem corte e sem
///   sobrepor texto ou botões) exibindo o slideshow com crossfade suave
/// - Indicadores de slide e aviso de autorização dos responsáveis (LGPD)
class LandingHero extends StatefulWidget {
  const LandingHero({
    super.key,
    required this.onEntrar,
    required this.onEntrarComoResponsavel,
  });

  final VoidCallback onEntrar;
  final VoidCallback onEntrarComoResponsavel;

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
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  /// Calcula opacidade suave de crossfade para cada slide (sem zoom com corte).
  double _opacidadeSlide(int index, double globalT, int total) {
    if (total <= 1) return 1.0;
    final slot = 1.0 / total;
    final offset = index * slot;
    // Adianta 25% de um slide no início para começar já visível
    final localT = (globalT - offset + slot * 0.25) % 1.0;

    final fadeInEnd = slot * 0.20;
    final holdEnd = slot * 0.80;
    final fadeOutEnd = slot * 1.04;

    if (localT < fadeInEnd) {
      return (localT / fadeInEnd).clamp(0.0, 1.0);
    }
    if (localT < holdEnd) {
      return 1.0;
    }
    if (localT < fadeOutEnd) {
      return (1.0 - (localT - holdEnd) / (fadeOutEnd - holdEnd))
          .clamp(0.0, 1.0);
    }
    return 0.0;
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
        fit: BoxFit.contain,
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
    const fotos = LandingHeroConfig.backgroundImages;
    final largura = MediaQuery.sizeOf(context).width;
    final isMobile = largura < 720;
    final padH = isMobile ? 20.0 : 32.0;
    final tituloSize = (largura * 0.056).clamp(38.0, 68.0);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              LandingTokens.verdeEscuroHero,
              Color(0xFF143A22),
              Color(0xFF0C2515),
            ],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                padH,
                isMobile ? 28 : 44,
                padH,
                isMobile ? 36 : 48,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final ladoALado = constraints.maxWidth >= 900;

                  final blocoTexto = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pílula "CONDOMÍNIO FLOR DO ANANIN" com pontinho pulsante
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color:
                              LandingTokens.verdeLimao.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedBuilder(
                              animation: _pulseCtrl,
                              builder: (_, __) {
                                final op = 0.35 + 0.65 * _pulseCtrl.value;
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
                            Flexible(
                              child: Text(
                                'CONDOMÍNIO FLOR DO ANANIN',
                                style: LandingTokens.body(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: LandingTokens.verdeLimao,
                                  letterSpacing: 0.6,
                                ),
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
                            height: 1.0,
                            letterSpacing: -1.6,
                            color: LandingTokens.textoClaro,
                          ),
                          children: [
                            const TextSpan(text: 'Futebol da\n'),
                            TextSpan(
                              text: 'Criançada',
                              style: LandingTokens.display(
                                fontSize: tituloSize,
                                fontWeight: FontWeight.w700,
                                height: 1.0,
                                letterSpacing: -1.6,
                                color: LandingTokens.verdeLimao,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: Text(
                          'Escolinha de futebol infantil feita para a diversão das crianças — sem mensalidade, sem venda e sem lucro.',
                          style: LandingTokens.body(
                            fontSize: isMobile ? 15.5 : 17.5,
                            height: 1.55,
                            color: LandingTokens.textoSuaveHero,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _HeroTagPill('Diversão em primeiro lugar'),
                          _HeroTagPill('100% colaborativa'),
                          _HeroTagPill('Uniforme no rateio'),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          FilledButton(
                            onPressed: widget.onEntrarComoResponsavel,
                            style: FilledButton.styleFrom(
                              backgroundColor: LandingTokens.amareloBotao,
                              foregroundColor: LandingTokens.textoEscuro,
                              minimumSize: const Size(0, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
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
                                  .withValues(alpha: 0.14),
                              foregroundColor: LandingTokens.textoClaro,
                              minimumSize: const Size(0, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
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

                  final blocoIlustracao = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Moldura dedicada com margem e proporção exata 16:9
                      // para exibir toda a cena sem cortar braços ou figuras.
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: LandingTokens.textoClaro
                                .withValues(alpha: 0.18),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x3D06140B),
                              blurRadius: 28,
                              offset: Offset(0, 14),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(
                                  color: const Color(0xFF153B24),
                                  child: LandingHeroConfig.blurSigma > 0
                                      ? ImageFiltered(
                                          imageFilter: ImageFilter.blur(
                                            sigmaX: LandingHeroConfig.blurSigma,
                                            sigmaY: LandingHeroConfig.blurSigma,
                                          ),
                                          child: _buildSlideshow(fotos),
                                        )
                                      : _buildSlideshow(fotos),
                                ),
                                // Filtro verde leve apenas para harmonizar a paleta
                                IgnorePointer(
                                  child: ColoredBox(
                                    color: LandingTokens.verdeEscuroHero
                                        .withValues(alpha: 0.12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Indicadores de slide + selo LGPD logo abaixo da vitrine
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _slideCtrl,
                            builder: (_, __) {
                              final ativo = _indiceSlideAtivo(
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
                                      width: i == ativo ? 26 : 12,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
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
                                size: 15,
                                color: LandingTokens.textoSuaveHero,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Só usamos fotos com autorização dos responsáveis',
                                  style: LandingTokens.body(
                                    fontSize: 12.5,
                                    color: LandingTokens.textoSuaveHero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  );

                  if (ladoALado) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 6, child: blocoTexto),
                        const SizedBox(width: 40),
                        Expanded(flex: 5, child: blocoIlustracao),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      blocoTexto,
                      const SizedBox(height: 28),
                      blocoIlustracao,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlideshow(List<String> fotos) {
    if (fotos.isEmpty) return const SizedBox.shrink();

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
                  final op = _opacidadeSlide(i, t, fotos.length);
                  if (op <= 0.005) return const SizedBox.shrink();
                  return Opacity(
                    opacity: op,
                    child: _buildImagemSlide(fotos[i]),
                  );
                },
              ),
          ],
        );
      },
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
        color: LandingTokens.textoClaro.withValues(alpha: 0.06),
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
