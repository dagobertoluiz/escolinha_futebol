import 'package:flutter/material.dart';

import '../../models/turma.dart';
import 'landing_tokens.dart';

/// Seção "Turmas" da página inicial (Sub-7, Sub-11, Sub-14)
/// com os selos coloridos exatos do layout e clique direto para inscrição.
class LandingTurmasSection extends StatelessWidget {
  const LandingTurmasSection({
    super.key,
    required this.onSelecionarTurma,
  });

  final VoidCallback onSelecionarTurma;

  (Color bg, Color fg) _coresBadge(Turma turma) {
    return switch (turma) {
      Turma.sub7 => (const Color(0xFFDCFCE7), const Color(0xFF14532D)),
      Turma.sub11 => (const Color(0xFFDBEAFE), const Color(0xFF1E3A8A)),
      Turma.sub14 => (const Color(0xFFFFEDD5), const Color(0xFF7C2D12)),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Espaçamento superior dedicado dentro da âncora da seção para que o
      // título "Turmas" apareça inteiro ao rolar e ao clicar no link do topo.
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Turmas',
            style: LandingTokens.display(
              fontSize: 36,
              height: 1.2,
              letterSpacing: -0.7,
              color: LandingTokens.textoEscuro,
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final ladoALado = constraints.maxWidth >= 720;
              final cards = Turma.values.map((turma) {
                final (bg, fg) = _coresBadge(turma);
                return _TurmaLandingCard(
                  turma: turma,
                  badgeBg: bg,
                  badgeFg: fg,
                  onTap: onSelecionarTurma,
                );
              }).toList();

              if (!ladoALado) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16),
                      cards[i],
                    ],
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 18),
                    Expanded(child: cards[i]),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TurmaLandingCard extends StatelessWidget {
  const _TurmaLandingCard({
    required this.turma,
    required this.badgeBg,
    required this.badgeFg,
    required this.onTap,
  });

  final Turma turma;
  final Color badgeBg;
  final Color badgeFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.84),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  turma.faixaEtaria,
                  style: LandingTokens.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: badgeFg,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                turma.label,
                style: LandingTokens.display(
                  fontSize: 40,
                  height: 1.0,
                  color: LandingTokens.textoEscuro,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Inscrições abertas pela Área dos Responsáveis',
                style: LandingTokens.body(
                  fontSize: 14,
                  color: LandingTokens.textoCardSec,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
