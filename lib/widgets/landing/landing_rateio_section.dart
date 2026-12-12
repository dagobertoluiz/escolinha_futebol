import 'package:flutter/material.dart';

import 'landing_conteudo.dart';
import 'landing_tokens.dart';

/// Seção "Como funciona o rateio" — 4 passos numerados (01 a 04).
class LandingRateioSection extends StatelessWidget {
  const LandingRateioSection({super.key});

  static const _passos = [
    (
      '01',
      'Uniformes e todo o material são comprados em grupo pelo custo.',
    ),
    (
      '02',
      'O custo total é dividido igualmente entre os pais — valor a confirmar antes de cada pedido.',
    ),
    (
      '03',
      'Cada responsável informa o tamanho da camisa na ficha do atleta.',
    ),
    (
      '04',
      'Não há venda, mensalidade ou lucro: o foco é a diversão das crianças.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Como funciona o rateio',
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
              final w = constraints.maxWidth;
              final cols = w >= 900 ? 4 : (w >= 540 ? 2 : 1);
              const gap = 18.0;

              if (cols == 1) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < _passos.length; i++) ...[
                      if (i > 0) const SizedBox(height: 14),
                      _PassoCard(numero: _passos[i].$1, texto: _passos[i].$2),
                    ],
                  ],
                );
              }

              if (cols == 2) {
                return Column(
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _PassoCard(
                              numero: _passos[0].$1,
                              texto: _passos[0].$2,
                            ),
                          ),
                          const SizedBox(width: gap),
                          Expanded(
                            child: _PassoCard(
                              numero: _passos[1].$1,
                              texto: _passos[1].$2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: gap),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _PassoCard(
                              numero: _passos[2].$1,
                              texto: _passos[2].$2,
                            ),
                          ),
                          const SizedBox(width: gap),
                          Expanded(
                            child: _PassoCard(
                              numero: _passos[3].$1,
                              texto: _passos[3].$2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < _passos.length; i++) ...[
                      if (i > 0) const SizedBox(width: gap),
                      Expanded(
                        child: _PassoCard(
                          numero: _passos[i].$1,
                          texto: _passos[i].$2,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          if (_detalhes.isNotEmpty) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD6E6DA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (rotulo, valor) in _detalhes)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '$rotulo: ',
                              style: LandingTokens.body(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: LandingTokens.textoEscuro,
                              ),
                            ),
                            TextSpan(
                              text: valor,
                              style: LandingTokens.body(
                                fontSize: 15,
                                color: LandingTokens.textoEscuro,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Valor, prazo e forma de pagamento, quando preenchidos em LandingConteudo.
  static List<(String, String)> get _detalhes => [
        if (LandingConteudo.temTexto(LandingConteudo.valorProximoPedido))
          ('Valor do próximo pedido', LandingConteudo.valorProximoPedido!),
        if (LandingConteudo.temTexto(LandingConteudo.prazoTamanho))
          ('Prazo para informar o tamanho', LandingConteudo.prazoTamanho!),
        if (LandingConteudo.temTexto(LandingConteudo.comoPagar))
          ('Como pagar a sua parte', LandingConteudo.comoPagar!),
      ];
}

class _PassoCard extends StatelessWidget {
  const _PassoCard({required this.numero, required this.texto});

  final String numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        // Fundo 100% opaco para impedir que jogadores/bolas do campo animado
        // ao fundo vazem sobre as bordas ou cubram os números 01 a 04.
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD6E6DA)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1410261A),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6E8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              numero,
              style: LandingTokens.display(
                fontSize: 24,
                height: 1.1,
                color: LandingTokens.numeroRateio,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            texto,
            style: LandingTokens.body(
              fontSize: 15,
              height: 1.5,
              color: LandingTokens.textoEscuro,
            ),
          ),
        ],
      ),
    );
  }
}
