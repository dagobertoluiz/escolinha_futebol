import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/turma.dart';
import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';
import '../widgets/proximo_treino_card.dart';

/// Página pública da escolinha — porta de entrada na Web antes do login.
///
/// Mostra o propósito colaborativo do projeto, as turmas, o próximo treino real
/// (sincronizado do Supabase, inclusive cronômetro ao vivo), como funciona o
/// rateio de uniformes/materiais e os botões de acesso para Responsáveis e Equipe.
class LandingPublicaScreen extends StatelessWidget {
  const LandingPublicaScreen({
    super.key,
    required this.onEntrar,
    required this.onEntrarComoResponsavel,
  });

  final VoidCallback onEntrar;
  final VoidCallback onEntrarComoResponsavel;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final treino = provider.proximoTreino;
    final mesAtual = provider.cronogramaDoMes(DateTime.now().month);

    return FieldBackground(
      style: FieldStyle.jogoSuave,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: AppTheme.verdeEscuro,
          foregroundColor: Colors.white,
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/app_icon.jpg',
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Futebol da Criançada',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: onEntrar,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Entrar'),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero
              Container(
                padding: const EdgeInsets.fromLTRB(20, 36, 20, 32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.verdeEscuro.withValues(alpha: 0.94),
                      AppTheme.verdePrincipal.withValues(alpha: 0.92),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.sports_soccer,
                          size: 52,
                          color: AppTheme.amarelo,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Futebol da Criançada',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Text(
                          'Condomínio Flor do Ananin',
                          style: TextStyle(
                            color: Color(0xFFD9EBC4),
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Escolinha de futebol infantil feita para a diversão das crianças — sem mensalidade, sem venda e sem lucro.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _ChipHero(
                              icone: Icons.favorite_outline,
                              texto: 'Diversão em primeiro lugar',
                            ),
                            _ChipHero(
                              icone: Icons.groups_outlined,
                              texto: '100% colaborativa',
                            ),
                            _ChipHero(
                              icone: Icons.checkroom_outlined,
                              texto: 'Uniforme no rateio',
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            FilledButton.icon(
                              onPressed: onEntrarComoResponsavel,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.amarelo,
                                foregroundColor: AppTheme.amareloTexto,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                              ),
                              icon: const Icon(Icons.family_restroom),
                              label: const Text(
                                'Área dos Responsáveis',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: onEntrar,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                              ),
                              icon: const Icon(Icons.login),
                              label: const Text(
                                'Entrar — Equipe',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Conteúdo sobre o campo animado
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // O que é a escolinha
                        const _SecaoTituloLanding(
                          icone: Icons.sports_soccer,
                          titulo: 'O que é a escolinha',
                        ),
                        const SizedBox(height: 10),
                        Card(
                          color: Colors.white.withValues(alpha: 0.96),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'A escolinha do Condomínio Flor do Ananin é um projeto colaborativo: os monitores organizam os treinos e as famílias participam juntas.',
                                  style: TextStyle(height: 1.5),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tema de ${mesAtual.nomeMes}: ${mesAtual.temaGerador}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.verdeEscuro,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  mesAtual.focoEducativo,
                                  style: const TextStyle(
                                    color: AppTheme.textoSec,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Turmas
                        const _SecaoTituloLanding(
                          icone: Icons.groups_outlined,
                          titulo: 'Turmas',
                        ),
                        const SizedBox(height: 10),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final ladoALado = constraints.maxWidth >= 640;
                            final cards = Turma.values
                                .map((turma) => _TurmaCard(turma: turma))
                                .toList();
                            if (!ladoALado) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var i = 0; i < cards.length; i++) ...[
                                    if (i > 0) const SizedBox(height: 10),
                                    cards[i],
                                  ],
                                ],
                              );
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < cards.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 12),
                                  Expanded(child: cards[i]),
                                ],
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // Próximo treino (ao vivo do Supabase!)
                        const _SecaoTituloLanding(
                          icone: Icons.event_available,
                          titulo: 'Próximo treino',
                        ),
                        const SizedBox(height: 10),
                        ProximoTreinoCard(
                          treino: treino,
                          modoMonitor: false,
                        ),
                        const SizedBox(height: 24),

                        // Como funciona o rateio
                        const _SecaoTituloLanding(
                          icone: Icons.handshake_outlined,
                          titulo: 'Como funciona o rateio',
                        ),
                        const SizedBox(height: 10),
                        Card(
                          color: Colors.white.withValues(alpha: 0.96),
                          child: const Padding(
                            padding: EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _LinhaRateio(
                                  texto:
                                      'Uniformes e todo o material são comprados em grupo pelo custo.',
                                ),
                                _LinhaRateio(
                                  texto:
                                      'O custo total é dividido igualmente entre os pais — valor a confirmar antes de cada pedido.',
                                ),
                                _LinhaRateio(
                                  texto:
                                      'Cada responsável informa o tamanho da camisa na ficha do atleta.',
                                ),
                                _LinhaRateio(
                                  texto:
                                      'Não há venda, mensalidade ou lucro: o foco é a diversão das crianças.',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Chamada final
                        Card(
                          color: AppTheme.verdePrincipal,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Quer inscrever seu filho ou sua filha?',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Crie sua conta de responsável e preencha a ficha de inscrição e autorização.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  onPressed: onEntrarComoResponsavel,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.amarelo,
                                    foregroundColor: AppTheme.amareloTexto,
                                  ),
                                  icon: const Icon(
                                    Icons.assignment_outlined,
                                  ),
                                  label: const Text(
                                    'Criar conta de responsável',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Futebol da Criançada • Flor do Ananin — feito com carinho para a criançada',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textoSec,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipHero extends StatelessWidget {
  const _ChipHero({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            texto,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecaoTituloLanding extends StatelessWidget {
  const _SecaoTituloLanding({required this.icone, required this.titulo});

  final IconData icone;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icone, color: AppTheme.verdeEscuro),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            titulo,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppTheme.verdeEscuro,
            ),
          ),
        ),
      ],
    );
  }
}

class _TurmaCard extends StatelessWidget {
  const _TurmaCard({required this.turma});

  final Turma turma;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withValues(alpha: 0.96),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: turma.cor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.sports_soccer,
                    color: turma.cor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    turma.label,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              turma.faixaEtaria,
              style: const TextStyle(
                color: AppTheme.textoSec,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Inscrições abertas pela Área dos Responsáveis',
              style: TextStyle(fontSize: 12.5, color: AppTheme.verdeEscuro),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinhaRateio extends StatelessWidget {
  const _LinhaRateio({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 19,
            color: AppTheme.verdePrincipal,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(texto, style: const TextStyle(height: 1.4)),
          ),
        ],
      ),
    );
  }
}
