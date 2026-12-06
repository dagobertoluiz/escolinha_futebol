import 'package:flutter/material.dart';

import 'landing_tokens.dart';

/// Chamada final "Criar conta de responsável" + rodapé.
class LandingCtaSection extends StatelessWidget {
  const LandingCtaSection({
    super.key,
    required this.onCriarContaResponsavel,
  });

  final VoidCallback onCriarContaResponsavel;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 680;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(isMobile ? 26 : 40),
          decoration: BoxDecoration(
            color: LandingTokens.verdeEscuroHero,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Wrap(
            spacing: 24,
            runSpacing: 20,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quer inscrever seu filho ou sua filha?',
                      style: LandingTokens.display(
                        fontSize: isMobile ? 28 : 34,
                        height: 1.1,
                        color: LandingTokens.textoClaro,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Crie sua conta de responsável e preencha a ficha de inscrição e autorização.',
                      style: LandingTokens.body(
                        fontSize: 16,
                        color: LandingTokens.textoSuaveHero,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: onCriarContaResponsavel,
                style: FilledButton.styleFrom(
                  backgroundColor: LandingTokens.verdeLimao,
                  foregroundColor: LandingTokens.verdeEscuroHero,
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Criar conta de responsável',
                      style: LandingTokens.body(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: LandingTokens.verdeEscuroHero,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Futebol da Criançada • Flor do Ananin — feito com carinho para a criançada',
          textAlign: TextAlign.center,
          style: LandingTokens.body(
            fontSize: 14,
            color: LandingTokens.textoRodape,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
