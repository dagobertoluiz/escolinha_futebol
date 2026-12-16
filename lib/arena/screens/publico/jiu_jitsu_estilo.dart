import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../services/whatsapp_service.dart';
import '../../arena_provider.dart';
import '../../arena_theme.dart';
import '../../models/modalidade.dart';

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
  });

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
    return Column(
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
    final v = vertical ?? EstiloJJ.escala(context, 88, 56);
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

    const figura = CarrosselLutas();

    return Container(
      color: EstiloJJ.preto,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: largo ? 72 : 40),
      child: LarguraMax(
        max: 1200,
        child: largo
            ? Row(
                children: [
                  Expanded(flex: 10, child: texto),
                  const SizedBox(width: 48),
                  const Expanded(flex: 11, child: figura),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  figura,
                  const SizedBox(height: 32),
                  texto,
                ],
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
              onPressed: () => WhatsAppService.abrirConversa(
                telefone: cfg.whatsappProfessor,
                mensagem:
                    'Olá, professor! Vi o site e quero saber mais sobre o Jiu-Jitsu.',
              ),
              icon: const Icon(Icons.chat_outlined,
                  color: EstiloJJ.ouro, size: 28),
              label: Text(cfg.whatsappProfessor,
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

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    final largo = MediaQuery.sizeOf(context).width >= 900;

    final foto = SizedBox(
      width: largo ? 400 : 320,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bloco dourado atrás da foto.
          Positioned(
            left: 18,
            top: -18,
            right: -18,
            bottom: 60,
            child: Container(color: EstiloJJ.ouro.withValues(alpha: 0.85)),
          ),
          Column(
            children: [
              AspectRatio(
                aspectRatio: 4 / 5,
                child: Image.asset(
                  'assets/images/arena/prof_fabio.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              Container(
                width: double.infinity,
                color: EstiloJJ.ouro,
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                child: Column(
                  children: [
                    Text(cfg.nomeProfessor.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: EstiloJJ.display(26, color: EstiloJJ.preto)),
                    Text('JIU-JITSU & FUNCIONAL',
                        style: GoogleFonts.oswald(
                            color: EstiloJJ.preto,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final texto = Column(
      crossAxisAlignment:
          largo ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        TituloDuplo(
          contorno: 'Quem está no tatame',
          destaque: 'com você',
          alinhar: largo ? TextAlign.start : TextAlign.center,
        ),
        const SizedBox(height: 20),
        Text(
          cfg.bioProfessor,
          textAlign: largo ? TextAlign.start : TextAlign.center,
          style: const TextStyle(
              color: EstiloJJ.textoClaro, fontSize: 17, height: 1.6),
        ),
        const SizedBox(height: 28),
        BotaoJJ('Fale com o professor', onTap: onContato),
      ],
    );

    return BlocoJJ(
      cor: EstiloJJ.preto,
      child: largo
          ? Row(children: [
              foto,
              const SizedBox(width: 72),
              Expanded(child: texto)
            ])
          : Column(children: [foto, const SizedBox(height: 40), texto]),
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

    List<String> horarios(bool? kids) => kids == null
        ? const []
        : p.turmas
            .where((t) =>
                t.ativa &&
                t.modalidade == Modalidade.jiuJitsu &&
                t.nome.toLowerCase().contains('kids') == kids)
            .map((t) => '${t.diasTexto} · ${t.horaInicio}')
            .toList();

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
      vertical: EstiloJJ.escala(context, 120, 72),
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
// Carrossel do topo: 6 cenas de luta passando sozinhas
// ---------------------------------------------------------------------------

class _Cena {
  const _Cena(this.asset, this.nome, this.descricao);
  final String asset;
  final String nome;
  final String descricao;
}

const _cenas = [
  _Cena('luta-queda', 'Queda', 'Levar a luta para o chão com técnica.'),
  _Cena('luta-guarda', 'Guarda fechada',
      'Controlar o adversário mesmo de costas.'),
  _Cena('luta-passagem', 'Passagem de guarda',
      'Vencer as pernas e chegar ao controle.'),
  _Cena('luta-montada', 'Montada', 'Posição dominante: equilíbrio e pressão.'),
  _Cena('luta-raspagem', 'Raspagem', 'Inverter a posição usando alavanca.'),
  _Cena('luta-kids', 'Turma Kids', 'Pegada, respeito e diversão no tatame.'),
];

class CarrosselLutas extends StatefulWidget {
  const CarrosselLutas(
      {super.key, this.intervalo = const Duration(seconds: 4)});
  final Duration intervalo;

  @override
  State<CarrosselLutas> createState() => _CarrosselLutasState();
}

class _CarrosselLutasState extends State<CarrosselLutas>
    with SingleTickerProviderStateMixin {
  int _atual = 0;
  bool _pausado = false;
  late final AnimationController _tempo =
      AnimationController(vsync: this, duration: widget.intervalo)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _ir(_atual + 1);
        })
        ..forward();

  void _ir(int i) {
    setState(() => _atual = i % _cenas.length);
    _tempo.forward(from: 0);
    if (_pausado) _tempo.stop();
  }

  void _pausar(bool p) {
    _pausado = p;
    p ? _tempo.stop() : _tempo.forward();
  }

  @override
  void dispose() {
    _tempo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final semAnimacao = MediaQuery.of(context).disableAnimations;
    final cena = _cenas[_atual];

    final slides = AnimatedBuilder(
      animation: _tempo,
      builder: (context, _) => Stack(
        fit: StackFit.expand,
        children: [
          for (final (i, c) in _cenas.indexed)
            AnimatedOpacity(
              opacity: i == _atual ? 1 : 0,
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOut,
              child: Transform.scale(
                // "Zoom lento" (efeito Ken Burns) na cena ativa.
                scale: (i == _atual && !semAnimacao)
                    ? 1.0 + 0.08 * _tempo.value
                    : 1.0,
                child: SvgPicture.asset('assets/images/arena/${c.asset}.svg',
                    fit: BoxFit.cover),
              ),
            ),
        ],
      ),
    );

    final legenda = Container(
      width: double.infinity,
      color: EstiloJJ.grafite,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        layoutBuilder: (atual, anteriores) => Stack(
          alignment: Alignment.topLeft,
          children: [...anteriores, if (atual != null) atual],
        ),
        child: Column(
          key: ValueKey(_atual),
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('TÉCNICA ${_atual + 1}/${_cenas.length}',
                style: GoogleFonts.oswald(
                    color: EstiloJJ.ouro,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            Text(cena.nome.toUpperCase(),
                style: EstiloJJ.display(EstiloJJ.escala(context, 32, 24))),
            Text(cena.descricao,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(color: EstiloJJ.textoClaro, fontSize: 14)),
          ],
        ),
      ),
    );

    Widget seta(IconData icone, int destino, Alignment lado, String dica) =>
        Align(
          alignment: lado,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: IconButton.filled(
              tooltip: dica,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0x99000000),
                foregroundColor: Colors.white,
              ),
              onPressed: () => _ir(destino),
              icon: Icon(icone),
            ),
          ),
        );

    // Barrinhas de progresso: a ativa enche no tempo da troca.
    final progresso = AnimatedBuilder(
      animation: _tempo,
      builder: (context, _) => Row(
        children: [
          for (var i = 0; i < _cenas.length; i++) ...[
            Expanded(
              child: Semantics(
                button: true,
                label: 'Ver ${_cenas[i].nome}',
                child: InkWell(
                  onTap: () => _ir(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        minHeight: 4,
                        value:
                            i < _atual ? 1 : (i == _atual ? _tempo.value : 0),
                        color: EstiloJJ.ouro,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (i < _cenas.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );

    return MouseRegion(
      onEnter: (_) => _pausar(true),
      onExit: (_) => _pausar(false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Bloco dourado deslocado: destaca a área.
              const Positioned(
                left: 16,
                top: -16,
                right: -16,
                bottom: 16,
                child: ColoredBox(color: EstiloJJ.ouro),
              ),
              Container(
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black54,
                        blurRadius: 30,
                        offset: Offset(0, 12))
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AspectRatio(
                      aspectRatio: 3 / 2,
                      child: ClipRect(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            slides,
                            seta(Icons.chevron_left, _atual - 1 + _cenas.length,
                                Alignment.centerLeft, 'Anterior'),
                            seta(Icons.chevron_right, _atual + 1,
                                Alignment.centerRight, 'Próxima'),
                          ],
                        ),
                      ),
                    ),
                    legenda,
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          progresso,
        ],
      ),
    );
  }
}
