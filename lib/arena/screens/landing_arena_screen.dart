import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/modalidade.dart';
import '../services/arena_analytics.dart';
import 'publico/conteudo_modalidades.dart';
import 'publico/secoes_publicas.dart';

/// Página inicial pública: o "cartão de visitas" do Prof. Fábio.
/// Funciona como a recepção da academia: apresenta e mostra as duas portas
/// (Jiu-Jitsu e Funcional), cada uma com sua página.
class LandingArenaScreen extends StatefulWidget {
  const LandingArenaScreen({super.key, required this.onAreaProfessor});
  final VoidCallback onAreaProfessor;

  @override
  State<LandingArenaScreen> createState() => _LandingArenaScreenState();
}

class _LandingArenaScreenState extends State<LandingArenaScreen> {
  final _horarios = GlobalKey();
  final _formulario = GlobalKey();

  void _ir(GlobalKey k) {
    final ctx = k.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
  }

  void _agendar() {
    ArenaAnalytics.evento(ArenaAnalytics.agendarAula, {'pagina': 'Início'});
    _ir(_formulario);
  }

  void _quero(String plano) {
    ArenaAnalytics.evento(
        ArenaAnalytics.plano, {'plano': plano, 'pagina': 'Início'});
    _ir(_formulario);
  }

  @override
  Widget build(BuildContext context) {
    Widget s(Widget w) => SliverToBoxAdapter(child: w);
    return PaginaPublica(
      atual: null,
      onAreaProfessor: widget.onAreaProfessor,
      slivers: [
        s(_Hero(onAgendar: _agendar, onHorarios: () => _ir(_horarios))),
        s(const _Portas()),
        s(const _Arena()),
        s(KeyedSubtree(key: _horarios, child: const HorariosSecao())),
        s(PlanosSecao(onQuero: _quero)),
        s(const ProfessorSecao()),
        s(const DepoimentosSecao()),
        s(const PerguntasSecao(ConteudoModalidade.perguntasGerais)),
        s(KeyedSubtree(
            key: _formulario, child: const FormularioExperimental())),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onAgendar, required this.onHorarios});
  final VoidCallback onAgendar;
  final VoidCallback onHorarios;

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    final largo = MediaQuery.sizeOf(context).width >= 860;
    final foto = Container(
      padding: const EdgeInsets.all(5),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [ArenaTheme.dourado, Color(0xFFFFE1A1), ArenaTheme.dourado],
        ),
      ),
      child: CircleAvatar(
        radius: largo ? 120 : 84,
        backgroundImage: const AssetImage('assets/images/arena/prof_fabio.jpg'),
      ),
    );

    final texto = Column(
      crossAxisAlignment:
          largo ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: ArenaTheme.dourado),
            borderRadius: BorderRadius.circular(30),
            color: ArenaTheme.marinho.withValues(alpha: 0.6),
          ),
          child: const Text(
            'FUTEBOL DA CRIANÇADA · PARCERIA',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          headingLevel: 1,
          child: Text(
            cfg.nomeProfessor.toUpperCase(),
            textAlign: largo ? TextAlign.start : TextAlign.center,
            style:
                ArenaTheme.titulo(largo ? 52 : 34, color: ArenaTheme.dourado),
          ),
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'JIU-JITSU & FUNCIONAL'),
              TextSpan(
                text: '  ·  ${cfg.local.split('—').last.trim()}',
                style: const TextStyle(color: ArenaTheme.dourado),
              ),
            ],
          ),
          textAlign: largo ? TextAlign.start : TextAlign.center,
          style: ArenaTheme.titulo(largo ? 22 : 17, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text(
          cfg.sobre,
          textAlign: largo ? TextAlign.start : TextAlign.center,
          style: const TextStyle(
              color: Color(0xFFD5E3D2), fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 24),
        BotoesChamada(
            onAgendar: onAgendar, onHorarios: onHorarios, centralizar: !largo),
      ],
    );

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ArenaTheme.verdeNoite,
            Color(0xFF173F22),
            ArenaTheme.marinho
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: largo ? 72 : 40),
      child: LarguraMax(
        child: largo
            ? Row(children: [
                Expanded(child: texto),
                const SizedBox(width: 48),
                foto
              ])
            : Column(children: [foto, const SizedBox(height: 24), texto]),
      ),
    );
  }
}

/// As duas "portas": cada card leva à página da modalidade.
class _Portas extends StatelessWidget {
  const _Portas();

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 860;
    Widget porta(Modalidade m) {
      final c = ConteudoModalidade.de(m);
      return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => NavPublica.irParaModalidade(context, m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Ilustracao(c.ilustracao, raio: 0),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ModalidadeChip(m),
                    const SizedBox(height: 10),
                    Text(m.label, style: ArenaTheme.titulo(28, color: m.cor)),
                    const SizedBox(height: 6),
                    Text(c.chamadaCard, style: const TextStyle(fontSize: 15)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text('Conhecer o ${m.label}',
                            style: TextStyle(
                                color: m.cor, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 6),
                        Icon(Icons.arrow_forward, size: 18, color: m.cor),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SecaoPublica(
      titulo: 'Duas modalidades, um só lugar',
      subtitulo: 'Escolha uma ou combine as duas.',
      child: largo
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: porta(Modalidade.jiuJitsu)),
                const SizedBox(width: 16),
                Expanded(child: porta(Modalidade.funcional)),
              ],
            )
          : Column(children: [
              porta(Modalidade.jiuJitsu),
              const SizedBox(height: 16),
              porta(Modalidade.funcional),
            ]),
    );
  }
}

class _Arena extends StatelessWidget {
  const _Arena();

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;
    const itens = [
      (
        Icons.roofing,
        'Arena coberta',
        'Treino garantido com sol ou chuva, dentro do condomínio.'
      ),
      (
        Icons.groups,
        'Turmas por idade',
        'Kids e adultos em horários separados, com atenção a cada aluno.'
      ),
      (
        Icons.verified,
        'Acompanhamento',
        'Presença, graduação e evolução registradas no sistema.'
      ),
    ];
    final lista = Column(
      children: [
        for (final (icone, titulo, texto) in itens)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: ArenaTheme.douradoClaro,
                  child: Icon(icone, color: ArenaTheme.verde),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo, style: ArenaTheme.titulo(18)),
                      const SizedBox(height: 4),
                      Text(texto, style: const TextStyle(height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    const ilus = Ilustracao('assets/images/arena/arena.svg');
    return SecaoPublica(
      titulo: 'Por que treinar aqui',
      fundo: Colors.white,
      child: largo
          ? Row(
              children: [
                const Expanded(child: ilus),
                const SizedBox(width: 36),
                Expanded(child: lista),
              ],
            )
          : Column(children: [ilus, const SizedBox(height: 20), lista]),
    );
  }
}
