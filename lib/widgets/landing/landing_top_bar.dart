import 'package:flutter/material.dart';

import 'landing_tokens.dart';

/// Cabeçalho fixo no topo da página pública inicial.
///
/// Mantém visíveis o ícone oficial, o nome "Futebol da Criançada",
/// os atalhos de seção (Turmas, Próximo treino, Rateio) e o botão
/// "Entrar — Equipe" durante toda a rolagem, sem cobrir o conteúdo.
class LandingTopBar extends StatelessWidget {
  const LandingTopBar({
    super.key,
    required this.onIrTopo,
    required this.onIrTurmas,
    required this.onIrProximoTreino,
    required this.onIrRateio,
    required this.onEntrar,
    this.elevado = false,
  });

  final VoidCallback onIrTopo;
  final VoidCallback onIrTurmas;
  final VoidCallback onIrProximoTreino;
  final VoidCallback onIrRateio;
  final VoidCallback onEntrar;
  final bool elevado;

  @override
  Widget build(BuildContext context) {
    final largura = MediaQuery.sizeOf(context).width;
    final compacto = largura < 760;
    final padH = compacto ? 16.0 : 32.0;

    return Material(
      color: LandingTokens.verdeEscuroHero,
      elevation: 0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: LandingTokens.verdeEscuroHero,
          border: Border(
            bottom: BorderSide(
              color: LandingTokens.textoClaro.withValues(
                alpha: elevado ? 0.18 : 0.08,
              ),
            ),
          ),
          boxShadow: elevado
              ? const [
                  BoxShadow(
                    color: Color(0x3307170C),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: padH,
                  vertical: compacto ? 10 : 12,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: InkWell(
                              onTap: onIrTopo,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.asset(
                                        'assets/images/app_icon.jpg',
                                        width: compacto ? 32 : 36,
                                        height: compacto ? 32 : 36,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        'Futebol da Criançada',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: LandingTokens.display(
                                          fontSize: compacto ? 16 : 18,
                                          fontWeight: FontWeight.w700,
                                          color: LandingTokens.textoClaro,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (!compacto) ...[
                          _TopBarLink(
                            label: 'Turmas',
                            onTap: onIrTurmas,
                          ),
                          _TopBarLink(
                            label: 'Próximo treino',
                            onTap: onIrProximoTreino,
                          ),
                          _TopBarLink(
                            label: 'Rateio',
                            onTap: onIrRateio,
                          ),
                          const SizedBox(width: 8),
                        ],
                        OutlinedButton(
                          onPressed: onEntrar,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: LandingTokens.textoClaro,
                            side: BorderSide(
                              color: LandingTokens.textoClaro
                                  .withValues(alpha: 0.38),
                            ),
                            shape: const StadiumBorder(),
                            padding: EdgeInsets.symmetric(
                              horizontal: compacto ? 14 : 18,
                              vertical: compacto ? 10 : 12,
                            ),
                            minimumSize: const Size(0, 38),
                          ),
                          child: Text(
                            'Entrar — Equipe',
                            style: LandingTokens.body(
                              fontSize: compacto ? 13 : 14.5,
                              fontWeight: FontWeight.w500,
                              color: LandingTokens.textoClaro,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (compacto) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        alignment: WrapAlignment.start,
                        children: [
                          _TopBarLink(
                            label: 'Turmas',
                            onTap: onIrTurmas,
                            compacto: true,
                          ),
                          _TopBarLink(
                            label: 'Próximo treino',
                            onTap: onIrProximoTreino,
                            compacto: true,
                          ),
                          _TopBarLink(
                            label: 'Rateio',
                            onTap: onIrRateio,
                            compacto: true,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBarLink extends StatelessWidget {
  const _TopBarLink({
    required this.label,
    required this.onTap,
    this.compacto = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: LandingTokens.textoSuaveHero,
        padding: EdgeInsets.symmetric(
          horizontal: compacto ? 10 : 14,
          vertical: compacto ? 6 : 12,
        ),
        minimumSize: const Size(0, 34),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: LandingTokens.body(
          fontSize: compacto ? 13.5 : 15,
          fontWeight: FontWeight.w500,
          color: LandingTokens.textoSuaveHero,
        ),
      ),
    );
  }
}
