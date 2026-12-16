import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../arena_provider.dart';
import '../../arena_theme.dart';
import '../../models/turma_arena.dart';
import '../../models/modalidade.dart';
import 'secoes_publicas.dart';

/// Visual "tatame escuro" da página de Jiu-Jitsu: fundo quase preto,
/// dourado de destaque e títulos condensados em caixa alta.
class EstiloJJ {
  static const preto = Color(0xFF0A120C);
  static const grafite = Color(0xFF151D17);
  static const ouro = ArenaTheme.dourado;
  static const textoClaro = Color(0xFFD9DED9);

  static TextStyle display(double size, {Color color = Colors.white}) =>
      GoogleFonts.oswald(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.05,
        letterSpacing: 0.5,
      );

  static TextStyle contorno(double size, {Color color = Colors.white}) =>
      GoogleFonts.oswald(
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.05,
        letterSpacing: 0.5,
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size > 40 ? 1.6 : 1.2
          ..color = color,
      );

  static double escala(BuildContext context, double pc, double celular) =>
      MediaQuery.sizeOf(context).width >= 900 ? pc : celular;
}

/// Título em duas linhas: a primeira vazada (só contorno), a segunda cheia.
class TituloDuplo extends StatelessWidget {
  const TituloDuplo({
    super.key,
    required this.contorno,
    required this.destaque,
    this.alinhar = TextAlign.start,
    this.claro = false,
    this.tamanho,
    this.nivel = 2,
  });

  /// Nível do título para leitores de tela e buscadores (1 = h1, 2 = h2).
  final int nivel;
  final String contorno;
  final String destaque;
  final TextAlign alinhar;

  /// true quando o fundo é claro (contorno escuro).
  final bool claro;
  final double? tamanho;

  @override
  Widget build(BuildContext context) {
    final t = tamanho ?? EstiloJJ.escala(context, 56, 36);
    final cross = switch (alinhar) {
      TextAlign.center => CrossAxisAlignment.center,
      TextAlign.end => CrossAxisAlignment.end,
      _ => CrossAxisAlignment.start,
    };
    return Semantics(
      headingLevel: nivel,
      label: '$contorno $destaque',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: cross,
        children: [
          Text(contorno.toUpperCase(),
              textAlign: alinhar,
              style: EstiloJJ.contorno(t,
                  color: claro ? EstiloJJ.preto : Colors.white)),
          Text(destaque.toUpperCase(),
              textAlign: alinhar,
              style: EstiloJJ.display(t, color: EstiloJJ.ouro)),
        ],
      ),
    );
  }
}

/// Botão retangular em caixa alta (cheio dourado ou só borda).
class BotaoJJ extends StatelessWidget {
  const BotaoJJ(this.texto,
      {super.key, required this.onTap, this.cheio = true});
  final String texto;
  final VoidCallback onTap;
  final bool cheio;

  @override
  Widget build(BuildContext context) {
    final estilo = GoogleFonts.oswald(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.6,
    );
    const forma = RoundedRectangleBorder(borderRadius: BorderRadius.zero);
    const pad = EdgeInsets.symmetric(horizontal: 26, vertical: 18);
    return cheio
        ? FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: EstiloJJ.ouro,
              foregroundColor: EstiloJJ.preto,
              shape: forma,
              padding: pad,
              textStyle: estilo,
            ),
            child: Text(texto.toUpperCase()),
          )
        : OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white, width: 1.4),
              shape: forma,
              padding: pad,
              textStyle: estilo,
            ),
            child: Text(texto.toUpperCase()),
          );
  }
}

/// Faixa de seção com fundo, respiro e largura máxima.
class BlocoJJ extends StatelessWidget {
  const BlocoJJ(
      {super.key, required this.cor, required this.child, this.vertical});
  final Color cor;
  final Widget child;
  final double? vertical;

  @override
  Widget build(BuildContext context) {
    final v = vertical ?? EstiloJJ.escala(context, 68, 44);
    return Container(
      color: cor,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: v),
      child: LarguraMax(max: 1200, child: child),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Topo
// ---------------------------------------------------------------------------

class HeroJJ extends StatelessWidget {
  const HeroJJ({super.key, required this.onAgendar, required this.onKids});
  final VoidCallback onAgendar;
  final VoidCallback onKids;

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;
    final texto = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset('assets/images/arena/fabinho-team.svg',
            height: largo ? 110 : 84, semanticsLabel: 'Fabinho Team Jiu-Jitsu'),
        const SizedBox(height: 18),
        Text('JIU-JITSU · KIDS E ADULTO',
            style: GoogleFonts.oswald(
                color: EstiloJJ.ouro,
                letterSpacing: 3,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 14),
        TituloDuplo(
          contorno: 'Mais forte, mais calmo,',
          destaque: 'mais confiante.',
          tamanho: EstiloJJ.escala(context, 72, 42),
          nivel: 1,
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: const Text(
            'Jiu-Jitsu para crianças e adultos na arena coberta do condomínio. '
            'Defesa pessoal, disciplina e condicionamento, do primeiro treino à faixa preta.',
            style: TextStyle(
                color: EstiloJJ.textoClaro, fontSize: 17, height: 1.5),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            BotaoJJ('Agendar aula experimental', onTap: onAgendar),
            BotaoJJ('Turma Kids', onTap: onKids, cheio: false),
          ],
        ),
      ],
    );

    final alto = MediaQuery.sizeOf(context).height;
    final altura = largo ? (alto - 64).clamp(560.0, 780.0) : 820.0;

    return CarrosselFundo(
      altura: altura,
      child: Padding(
        padding:
            EdgeInsets.fromLTRB(24, largo ? 40 : 32, 24, largo ? 120 : 150),
        child: LarguraMax(
          max: 1200,
          child: Align(
            alignment: largo ? Alignment.centerLeft : Alignment.bottomLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: texto,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. O que o Jiu-Jitsu faz por você
// ---------------------------------------------------------------------------

class ItemIcone {
  const ItemIcone(this.icone, this.titulo, this.texto);
  final IconData icone;
  final String titulo;
  final String texto;
}

class BeneficiosJJ extends StatelessWidget {
  const BeneficiosJJ({super.key, required this.itens, required this.onAgendar});
  final List<ItemIcone> itens;
  final VoidCallback onAgendar;

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    final largo = MediaQuery.sizeOf(context).width >= 900;
    return BlocoJJ(
      cor: EstiloJJ.grafite,
      child: Column(
        children: [
          Text('O que o Jiu-Jitsu faz por você'.toUpperCase(),
              textAlign: TextAlign.center,
              style: EstiloJJ.display(EstiloJJ.escala(context, 46, 32),
                  color: EstiloJJ.ouro)),
          const SizedBox(height: 48),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 32,
            runSpacing: 40,
            children: [
              for (final i in itens)
                SizedBox(
                  width: largo ? 250 : 320,
                  child: Column(
                    children: [
                      Icon(i.icone, size: 56, color: EstiloJJ.ouro),
                      const SizedBox(height: 16),
                      Text(i.titulo.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: EstiloJJ.display(22)),
                      const SizedBox(height: 8),
                      Text(i.texto,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: EstiloJJ.textoClaro,
                              height: 1.5,
                              fontSize: 15)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 48),
          if (cfg.whatsappProfessor.isNotEmpty) ...[
            TextButton.icon(
              onPressed: () => abrirWhatsAppProfessor(
                  cfg.whatsappProfessor, Modalidade.jiuJitsu,
                  origem: 'beneficios'),
              icon: const Icon(Icons.chat_outlined,
                  color: EstiloJJ.ouro, size: 28),
              label: Text(telefoneVisivel(cfg.whatsappProfessor),
                  style: const TextStyle(
                      color: EstiloJJ.ouro,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
          ],
          BotaoJJ('Agendar aula experimental', onTap: onAgendar),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Professor
// ---------------------------------------------------------------------------

class ProfessorJJ extends StatelessWidget {
  const ProfessorJJ({super.key, required this.onContato});
  final VoidCallback onContato;

  static const _pilares = [
    (
      'Disciplina',
      'Pontualidade, constância e foco do início ao fim do treino.'
    ),
    ('Respeito', 'Pelo professor, pelo colega e por quem está começando.'),
    (
      'Evolução',
      'Cada aluno acompanhado de perto, do primeiro dia à faixa preta.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    final largo = MediaQuery.sizeOf(context).width >= 900;
    final partes = cfg.nomeProfessor
        .replaceFirst(RegExp(r'^Prof\.?\s*', caseSensitive: false), '')
        .split(' ');
    final primeiro = partes.first;
    final resto = partes.skip(1).join(' ');

    // Retrato: o professor recortado à frente do emblema da equipe.
    final retrato = SizedBox(
      width: largo ? 480 : 340,
      height: largo ? 620 : 450,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Brilho vermelho atrás, como luz de palco (só dentro do círculo).
          Positioned(
            top: largo ? 10 : 6,
            child: Container(
              width: largo ? 440 : 310,
              height: largo ? 440 : 310,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFFD71920).withValues(alpha: 0.28),
                  const Color(0xFFD71920).withValues(alpha: 0),
                ]),
              ),
            ),
          ),
          // Emblema grande e discreto ao fundo.
          Positioned(
            top: largo ? 10 : 6,
            child: Opacity(
              opacity: 0.16,
              child: SvgPicture.asset('assets/images/arena/fabinho-team.svg',
                  width: largo ? 440 : 310),
            ),
          ),
          // Anel dourado fino.
          Positioned(
            top: largo ? 10 : 6,
            child: Container(
              width: largo ? 440 : 310,
              height: largo ? 440 : 310,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: EstiloJJ.ouro.withValues(alpha: 0.55), width: 1.5),
              ),
            ),
          ),
          Image.asset(
            'assets/images/arena/prof_fabio_recorte.webp',
            height: largo ? 600 : 436,
            fit: BoxFit.contain,
            semanticLabel: cfg.nomeProfessor,
          ),
        ],
      ),
    );

    final alinhar = largo ? TextAlign.start : TextAlign.center;
    final cross = largo ? CrossAxisAlignment.start : CrossAxisAlignment.center;

    final texto = Column(
      crossAxisAlignment: cross,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 36, height: 2, color: EstiloJJ.ouro),
            const SizedBox(width: 12),
            Text('O PROFESSOR',
                style: GoogleFonts.oswald(
                    color: EstiloJJ.ouro,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 16),
        TituloDuplo(
          contorno: primeiro,
          destaque: resto.isEmpty ? primeiro : resto,
          alinhar: alinhar,
          tamanho: EstiloJJ.escala(context, 84, 52),
        ),
        const SizedBox(height: 14),
        Text('FAIXA PRETA · FABINHO TEAM JIU-JITSU',
            textAlign: alinhar,
            style: GoogleFonts.oswald(
                color: Colors.white70,
                letterSpacing: 2.5,
                fontSize: 15,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 26),
        Text(
          cfg.bioProfessor,
          textAlign: alinhar,
          style: const TextStyle(
              color: EstiloJJ.textoClaro, fontSize: 17, height: 1.65),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: largo ? WrapAlignment.start : WrapAlignment.center,
          children: [
            for (final (titulo, frase) in _pilares)
              _Pilar(titulo: titulo, frase: frase, largura: largo ? 200 : 300),
          ],
        ),
        const SizedBox(height: 36),
        BotaoJJ('Fale com o professor', onTap: onContato),
      ],
    );

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [EstiloJJ.preto, Color(0xFF050906)],
        ),
      ),
      child: Stack(
        children: [
          // "OSS" gigante ao fundo: o cumprimento de respeito do tatame.
          Positioned(
            right: largo ? -20 : -10,
            top: largo ? 10 : 0,
            child: IgnorePointer(
              child: Text('OSS',
                  style: EstiloJJ.contorno(largo ? 320 : 160,
                      color: Colors.white.withValues(alpha: 0.06))),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: 24, vertical: EstiloJJ.escala(context, 72, 48)),
            child: LarguraMax(
              max: 1200,
              child: largo
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        retrato,
                        const SizedBox(width: 64),
                        Expanded(child: texto),
                      ],
                    )
                  : Column(
                      children: [retrato, const SizedBox(height: 32), texto]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pilar extends StatelessWidget {
  const _Pilar(
      {required this.titulo, required this.frase, required this.largura});
  final String titulo;
  final String frase;
  final double largura;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largura,
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: EstiloJJ.ouro, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo.toUpperCase(), style: EstiloJJ.display(20)),
          const SizedBox(height: 6),
          Text(frase,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Valores (fundo claro, cartões escuros)
// ---------------------------------------------------------------------------

class ValoresJJ extends StatelessWidget {
  const ValoresJJ({super.key, required this.itens});
  final List<ItemIcone> itens;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final colunas = w >= 1100 ? 5 : (w >= 700 ? 3 : 1);
    return BlocoJJ(
      cor: Colors.white,
      child: LayoutBuilder(builder: (context, c) {
        final largura = (c.maxWidth - (colunas - 1) * 20) / colunas;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mais que técnica'.toUpperCase(),
                style: EstiloJJ.display(EstiloJJ.escala(context, 56, 36),
                    color: EstiloJJ.preto)),
            Text('Os valores do tatame'.toUpperCase(),
                style: EstiloJJ.display(EstiloJJ.escala(context, 56, 36),
                    color: EstiloJJ.ouro)),
            const SizedBox(height: 16),
            const Text(
              'O que se aprende no treino vai junto para casa, para a escola e para o trabalho.',
              style: TextStyle(fontSize: 17, height: 1.5),
            ),
            const SizedBox(height: 36),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                for (final i in itens)
                  Container(
                    width: largura,
                    constraints:
                        BoxConstraints(minHeight: colunas == 1 ? 0 : 300),
                    padding: const EdgeInsets.all(26),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [ArenaTheme.verde, EstiloJJ.preto],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(i.icone, color: EstiloJJ.ouro, size: 40),
                        SizedBox(height: colunas == 1 ? 16 : 70),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(i.titulo.toUpperCase(),
                              style: EstiloJJ.display(24)),
                        ),
                        const SizedBox(height: 8),
                        Text(i.texto,
                            style: const TextStyle(
                                color: EstiloJJ.textoClaro,
                                height: 1.5,
                                fontSize: 15)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Turmas por fase
// ---------------------------------------------------------------------------

class Programa {
  const Programa({
    required this.nome,
    required this.icone,
    required this.chamada,
    required this.pontos,
    this.filtroKids,
  });
  final String nome;
  final IconData icone;
  final String chamada;
  final List<String> pontos;

  /// true = turmas com "kids" no nome; false = as demais; null = não lista turmas.
  final bool? filtroKids;
}

class ProgramasJJ extends StatelessWidget {
  const ProgramasJJ({super.key, required this.programas});
  final List<Programa> programas;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final largo = MediaQuery.sizeOf(context).width >= 900;

    Iterable<TurmaArena> turmasDe(bool? kids) => kids == null
        ? const []
        : p.turmas.where((t) =>
            t.ativa && t.modalidade == Modalidade.jiuJitsu && t.ehKids == kids);

    List<String> horarios(bool? kids) =>
        turmasDe(kids).map((t) => '${t.diasTexto} · ${t.horaInicio}').toList();

    /// Faixa etária como o professor cadastrou na turma (ex.: "4 a 12 anos").
    String? idade(bool? kids) {
      for (final t in turmasDe(kids)) {
        if (t.publico.trim().isNotEmpty) return t.publico.trim();
      }
      return null;
    }

    return BlocoJJ(
      cor: EstiloJJ.grafite,
      child: Column(
        children: [
          Text('Uma turma para cada fase'.toUpperCase(),
              textAlign: TextAlign.center,
              style: EstiloJJ.display(EstiloJJ.escala(context, 52, 34),
                  color: EstiloJJ.ouro)),
          const SizedBox(height: 12),
          const Text(
            'Cada um evolui no seu tempo: corpo, cabeça e valores, etapa por etapa.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 17),
          ),
          const SizedBox(height: 52),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 40,
            runSpacing: 56,
            children: [
              for (final prog in programas)
                SizedBox(
                  width: largo ? 340 : 340,
                  child: Column(
                    children: [
                      Text(prog.nome.toUpperCase(),
                          style: EstiloJJ.display(26)),
                      if (idade(prog.filtroKids) case final faixa?)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(faixa.toUpperCase(),
                              style: GoogleFonts.oswald(
                                  color: EstiloJJ.ouro,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w600)),
                        ),
                      const SizedBox(height: 18),
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: Icon(prog.icone, size: 78, color: EstiloJJ.ouro),
                      ),
                      const SizedBox(height: 22),
                      Text(prog.chamada.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: EstiloJJ.display(20)),
                      const SizedBox(height: 12),
                      for (final t in prog.pontos)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('– $t',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: EstiloJJ.textoClaro, height: 1.45)),
                        ),
                      for (final h in horarios(prog.filtroKids))
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              border: Border.all(color: EstiloJJ.ouro),
                            ),
                            child: Text(h,
                                style: const TextStyle(
                                    color: EstiloJJ.ouro,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. Convite
// ---------------------------------------------------------------------------

class ConviteJJ extends StatelessWidget {
  const ConviteJJ({super.key, required this.onAgendar});
  final VoidCallback onAgendar;

  @override
  Widget build(BuildContext context) {
    final t = EstiloJJ.escala(context, 58, 34);
    return BlocoJJ(
      cor: EstiloJJ.preto,
      vertical: EstiloJJ.escala(context, 88, 56),
      child: Column(
        children: [
          Text('A primeira aula é por nossa conta.'.toUpperCase(),
              textAlign: TextAlign.center, style: EstiloJJ.display(t)),
          Text('Venha conhecer o tatame!'.toUpperCase(),
              textAlign: TextAlign.center,
              style: EstiloJJ.display(t, color: EstiloJJ.ouro)),
          const SizedBox(height: 28),
          BotaoJJ('Quero agendar', onTap: onAgendar),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 7. Depoimentos (só aparece com depoimentos publicados pelo professor)
// ---------------------------------------------------------------------------

class DepoimentosJJ extends StatelessWidget {
  const DepoimentosJJ({super.key});

  @override
  Widget build(BuildContext context) {
    final lista =
        context.watch<ArenaProvider>().depoimentosDoSite(Modalidade.jiuJitsu);
    if (lista.isEmpty) return const SizedBox.shrink();
    final largo = MediaQuery.sizeOf(context).width >= 900;
    final titulo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DEPOIMENTOS',
            style: GoogleFonts.oswald(color: Colors.white, letterSpacing: 2)),
        const SizedBox(height: 8),
        const TituloDuplo(contorno: 'Quem treina,', destaque: 'recomenda.'),
        const SizedBox(height: 12),
        const Text('Palavras de alunos e famílias da arena.',
            style: TextStyle(color: EstiloJJ.textoClaro, fontSize: 16)),
      ],
    );
    final cartoes = Column(
      children: [
        for (final d in lista.take(4))
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(28),
            color: EstiloJJ.preto,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Align(
                  alignment: Alignment.topRight,
                  child:
                      Icon(Icons.format_quote, color: Colors.white, size: 48),
                ),
                Text(d.texto,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, height: 1.55)),
                const SizedBox(height: 14),
                Text(d.nome.toUpperCase(),
                    style: EstiloJJ.display(18, color: EstiloJJ.ouro)),
                if (d.descricao.isNotEmpty)
                  Text(d.descricao,
                      style: const TextStyle(color: EstiloJJ.textoClaro)),
              ],
            ),
          ),
      ],
    );
    return BlocoJJ(
      cor: EstiloJJ.grafite,
      child: largo
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: titulo),
                const SizedBox(width: 40),
                Expanded(child: cartoes),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [titulo, const SizedBox(height: 28), cartoes],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Carrossel do topo: imagens de ponta a ponta passando sozinhas, texto por cima.
// Para usar fotos reais, coloque os arquivos em assets/images/arena/ e troque
// o caminho de cada cena abaixo (aceita .jpg, .png, .webp ou .svg).
// ---------------------------------------------------------------------------

class CenaTopo {
  const CenaTopo(this.asset, this.nome, this.descricao,
      {this.foco = Alignment.center});
  final String asset;
  final String nome;
  final String descricao;

  /// Parte da imagem que deve ficar sempre visível ao cortar.
  final Alignment foco;
}

const cenasTopo = [
  CenaTopo('assets/images/arena/topo/raspagem.jpg', 'Raspagem',
      'De baixo, os pés tiram o adversário do chão.',
      foco: Alignment(0, -0.1)),
  CenaTopo('assets/images/arena/topo/guarda-fechada.jpg', 'Guarda fechada',
      'Controle com as pernas, mesmo de costas.',
      foco: Alignment(0, 0.3)),
  CenaTopo('assets/images/arena/topo/passagem-de-guarda.jpg',
      'Passagem de guarda', 'Vencer as pernas para chegar ao controle.',
      foco: Alignment(0, 0.2)),
  CenaTopo('assets/images/arena/topo/controle-lateral.jpg', 'Controle lateral',
      'Peso, pressão e posição antes de atacar.',
      foco: Alignment(0, 0.4)),
  CenaTopo('assets/images/arena/topo/cem-quilos.jpg', 'Cem quilos',
      'Peito com peito: imobilização por cima.',
      foco: Alignment(0, 0.3)),
  CenaTopo(
      'assets/images/arena/topo/pegada-nas-costas.jpg',
      'Pegada nas costas',
      'Ganchos e pegada: a posição mais forte do Jiu-Jitsu.',
      foco: Alignment(0, 0.2)),
];

class CarrosselFundo extends StatefulWidget {
  const CarrosselFundo({
    super.key,
    required this.child,
    required this.altura,
    this.cenas = cenasTopo,
    this.intervalo = const Duration(seconds: 50),
  });
  final Widget child;
  final double altura;
  final List<CenaTopo> cenas;
  final Duration intervalo;

  @override
  State<CarrosselFundo> createState() => _CarrosselFundoState();
}

class _CarrosselFundoState extends State<CarrosselFundo>
    with SingleTickerProviderStateMixin {
  int _atual = 0;
  late final AnimationController _tempo =
      AnimationController(vsync: this, duration: widget.intervalo)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _ir(_atual + 1);
        })
        ..forward();

  int get _total => widget.cenas.length;

  /// Vai para a imagem [i] e recomeça a contagem. O tempo nunca para:
  /// só muda antes da hora quando alguém clica nas setas ou nas barrinhas.
  void _ir(int i) {
    setState(() => _atual = i % _total);
    _tempo.forward(from: 0);
  }

  @override
  void dispose() {
    _tempo.dispose();
    super.dispose();
  }

  Widget _imagem(CenaTopo c) => c.asset.endsWith('.svg')
      ? SvgPicture.asset(c.asset, fit: BoxFit.cover, alignment: c.foco)
      : Image.asset(c.asset,
          fit: BoxFit.cover, alignment: c.foco, gaplessPlayback: true);

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;
    final semAnimacao = MediaQuery.of(context).disableAnimations;
    final cena = widget.cenas[_atual];

    final fundo = AnimatedBuilder(
      animation: _tempo,
      builder: (context, _) => Stack(
        fit: StackFit.expand,
        children: [
          for (final (i, c) in widget.cenas.indexed)
            AnimatedOpacity(
              opacity: i == _atual ? 1 : 0,
              duration: const Duration(milliseconds: 2500),
              curve: Curves.easeInOut,
              child: Transform.scale(
                // Zoom lento na imagem ativa (efeito "Ken Burns").
                scale: (i == _atual && !semAnimacao)
                    ? 1.0 + 0.05 * _tempo.value
                    : 1.0,
                child: _imagem(c),
              ),
            ),
        ],
      ),
    );

    // Escurece à esquerda (onde fica o texto) e embaixo (legenda).
    final veu = IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: largo ? Alignment.centerLeft : Alignment.topCenter,
                end: largo ? Alignment.centerRight : Alignment.bottomCenter,
                colors: largo
                    ? const [
                        Color(0xFF0A120C),
                        Color(0xFF0A120C),
                        Color(0x990A120C),
                        Color(0x000A120C),
                      ]
                    : const [
                        Color(0x000A120C),
                        Color(0xB30A120C),
                        Color(0xF20A120C)
                      ],
                stops: largo
                    ? const [0, 0.30, 0.48, 0.70]
                    : const [0.25, 0.48, 0.66],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xE60A120C)],
                stops: [0.65, 1],
              ),
            ),
          ),
        ],
      ),
    );

    Widget seta(IconData icone, int destino, String dica) =>
        IconButton.outlined(
          tooltip: dica,
          style: IconButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white54),
          ),
          onPressed: () => _ir(destino),
          icon: Icon(icone),
        );

    final progresso = AnimatedBuilder(
      animation: _tempo,
      builder: (context, _) => Row(
        children: [
          for (var i = 0; i < _total; i++) ...[
            Expanded(
              child: Semantics(
                button: true,
                label: 'Ver ${widget.cenas[i].nome}',
                onTap: () => _ir(i),
                // A barrinha de 3 px não vira um alvo de toque separado; o
                // botão inteiro tem 25 px de altura (mínimo do WCAG: 24 px).
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => _ir(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      value: i < _atual ? 1 : (i == _atual ? _tempo.value : 0),
                      color: EstiloJJ.ouro,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ),
              ),
            ),
            if (i < _total - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );

    final legenda = AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      layoutBuilder: (atual, anteriores) => Stack(
        alignment: Alignment.bottomLeft,
        children: [...anteriores, if (atual != null) atual],
      ),
      child: Column(
        key: ValueKey(_atual),
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('POSIÇÃO ${_atual + 1}/$_total',
              style: GoogleFonts.oswald(
                  color: EstiloJJ.ouro,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                  fontSize: 12)),
          Text(cena.nome.toUpperCase(),
              style: EstiloJJ.display(largo ? 26 : 20)),
          Text(cena.descricao,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: EstiloJJ.textoClaro, fontSize: 13)),
        ],
      ),
    );

    final rodape = Positioned(
      left: 24,
      right: 24,
      bottom: 20,
      child: LarguraMax(
        max: 1200,
        child: Align(
          alignment: largo ? Alignment.bottomRight : Alignment.bottomLeft,
          child: SizedBox(
            width: largo ? 440 : double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: legenda),
                    seta(Icons.chevron_left, _atual - 1 + _total, 'Anterior'),
                    const SizedBox(width: 8),
                    seta(Icons.chevron_right, _atual + 1, 'Próxima'),
                  ],
                ),
                progresso,
              ],
            ),
          ),
        ),
      ),
    );

    return SizedBox(
      height: widget.altura,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: EstiloJJ.preto),
          Positioned.fill(
            // No PC a foto começa à direita do texto e se funde ao fundo.
            left: largo ? MediaQuery.sizeOf(context).width * 0.30 : 0,
            child: ClipRect(child: fundo),
          ),
          veu,
          widget.child,
          rodape,
        ],
      ),
    );
  }
}
