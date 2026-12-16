import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../services/whatsapp_service.dart';
import '../../arena_provider.dart';
import '../../arena_theme.dart';
import '../../models/modalidade.dart';
import '../../models/turma_arena.dart';
import '../../services/arena_analytics.dart';
import '../../services/arena_regras.dart';
import 'conteudo_modalidades.dart';

/// Navegação entre as páginas públicas (Início, Jiu-Jitsu, Funcional).
class NavPublica {
  static const inicio = '/site';

  static void irParaInicio(BuildContext context) {
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst || r.settings.name == inicio);
  }

  static void irParaModalidade(BuildContext context, Modalidade m) {
    final rota = ConteudoModalidade.de(m).rota;
    final atual = ModalRoute.of(context)?.settings.name;
    if (atual == rota) return;
    if (atual == ConteudoModalidade.jiuJitsu.rota ||
        atual == ConteudoModalidade.funcional.rota) {
      Navigator.of(context).pushReplacementNamed(rota);
    } else {
      Navigator.of(context).pushNamed(rota);
    }
  }
}

/// Moldura comum: barra do topo com menu, botão flutuante do WhatsApp e rodapé.
/// Também rola a página pelo teclado (setas, Page Up/Down, Home/End e espaço).
class PaginaPublica extends StatefulWidget {
  const PaginaPublica({
    super.key,
    required this.atual,
    required this.slivers,
    required this.onAreaProfessor,
    this.controller,
  });

  /// null = página inicial.
  final Modalidade? atual;
  final List<Widget> slivers;
  final VoidCallback onAreaProfessor;
  final ScrollController? controller;

  @override
  State<PaginaPublica> createState() => _PaginaPublicaState();
}

class _PaginaPublicaState extends State<PaginaPublica> {
  ScrollController? _proprio;
  final _foco = FocusNode(debugLabel: 'pagina-publica');

  ScrollController get _rolagem =>
      widget.controller ?? (_proprio ??= ScrollController());

  @override
  void dispose() {
    _proprio?.dispose();
    _foco.dispose();
    super.dispose();
  }

  /// Rola a página; devolve true se a tecla foi usada.
  bool _rolar(KeyEvent e) {
    if (e is KeyUpEvent || !_rolagem.hasClients) return false;
    final pos = _rolagem.position;
    final tela = pos.viewportDimension;
    final k = e.logicalKey;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    double? delta;
    if (k == LogicalKeyboardKey.arrowDown) delta = 80;
    if (k == LogicalKeyboardKey.arrowUp) delta = -80;
    if (k == LogicalKeyboardKey.pageDown) delta = tela * 0.85;
    if (k == LogicalKeyboardKey.pageUp) delta = -tela * 0.85;
    if (k == LogicalKeyboardKey.space) {
      delta = shift ? -tela * 0.85 : tela * 0.85;
    }
    if (k == LogicalKeyboardKey.home) delta = -pos.pixels;
    if (k == LogicalKeyboardKey.end) delta = pos.maxScrollExtent - pos.pixels;
    if (delta == null) return false;
    final alvo =
        (pos.pixels + delta).clamp(pos.minScrollExtent, pos.maxScrollExtent);
    final segurando = e is KeyRepeatEvent;
    if (segurando || delta.abs() <= 80) {
      _rolagem.jumpTo(alvo);
    } else {
      _rolagem.animateTo(alvo,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
    return true;
  }

  /// Só rola se o foco não estiver num campo de texto (lá as setas movem o cursor).
  KeyEventResult _tecla(FocusNode _, KeyEvent e) {
    final focado = FocusManager.instance.primaryFocus?.context;
    final digitando = focado != null &&
        (focado.widget is EditableText ||
            focado.findAncestorWidgetOfExactType<EditableText>() != null);
    if (digitando) return KeyEventResult.ignored;
    return _rolar(e) ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    final largo = MediaQuery.sizeOf(context).width >= 900;
    final atual = widget.atual;
    final slivers = widget.slivers;
    final onAreaProfessor = widget.onAreaProfessor;

    void areaProfessor() {
      Navigator.of(context).popUntil((r) => r.isFirst);
      onAreaProfessor();
    }

    Widget link(String texto, bool ativo, VoidCallback onTap) => TextButton(
          onPressed: onTap,
          child: Text(
            texto,
            style: TextStyle(
              color: ativo ? ArenaTheme.dourado : Colors.white,
              fontWeight: ativo ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        );

    return Scaffold(
      backgroundColor: ArenaTheme.fundo,
      floatingActionButton: cfg.whatsappProfessor.isEmpty
          ? null
          : FloatingActionButton(
              tooltip: 'Falar com o professor no WhatsApp',
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              onPressed: () => abrirWhatsAppProfessor(
                  cfg.whatsappProfessor, atual,
                  origem: 'botao_flutuante'),
              child: const Icon(Icons.chat),
            ),
      body: Focus(
        focusNode: _foco,
        autofocus: true,
        onKeyEvent: _tecla,
        // Clicar em qualquer parte da página devolve o foco para a rolagem.
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) {
            final focado = FocusManager.instance.primaryFocus;
            if (focado == null || focado == FocusManager.instance.rootScope) {
              _foco.requestFocus();
            }
          },
          child: CustomScrollView(
            controller: _rolagem,
            slivers: [
              SliverAppBar(
                pinned: true,
                toolbarHeight:
                    atual == Modalidade.jiuJitsu ? 68 : kToolbarHeight,
                automaticallyImplyLeading: false,
                backgroundColor: ArenaTheme.marinho,
                surfaceTintColor: Colors.transparent,
                elevation: 6,
                scrolledUnderElevation: 6,
                shadowColor: Colors.black,
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(3),
                  child: ColoredBox(
                    color: ArenaTheme.dourado,
                    child: SizedBox(height: 3, width: double.infinity),
                  ),
                ),
                titleSpacing: 16,
                title: InkWell(
                  onTap: () => NavPublica.irParaInicio(context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (atual == Modalidade.jiuJitsu)
                        SvgPicture.asset('assets/images/arena/fabinho-team.svg',
                            height: 56,
                            semanticsLabel: 'Fabinho Team Jiu-Jitsu')
                      else
                        const Icon(Icons.sports_martial_arts,
                            color: ArenaTheme.dourado),
                      const SizedBox(width: 10),
                      if (atual == Modalidade.jiuJitsu)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(largo ? cfg.nomeProfessor : 'Prof. Fábio'),
                            const Text('FABINHO TEAM JIU-JITSU',
                                style: TextStyle(
                                    color: ArenaTheme.dourado,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.6)),
                          ],
                        )
                      else
                        Text(largo ? cfg.nomeProfessor : 'Prof. Fábio'),
                    ],
                  ),
                ),
                actions: [
                  if (largo) ...[
                    link('Início', atual == null,
                        () => NavPublica.irParaInicio(context)),
                    link(
                        'Jiu-Jitsu',
                        atual == Modalidade.jiuJitsu,
                        () => NavPublica.irParaModalidade(
                            context, Modalidade.jiuJitsu)),
                    link(
                        'Funcional',
                        atual == Modalidade.funcional,
                        () => NavPublica.irParaModalidade(
                            context, Modalidade.funcional)),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ArenaTheme.dourado,
                          side: const BorderSide(color: ArenaTheme.dourado),
                        ),
                        onPressed: areaProfessor,
                        icon: const Icon(Icons.lock_outline, size: 16),
                        label: const Text('Área do Professor'),
                      ),
                    ),
                  ] else
                    PopupMenuButton<String>(
                      tooltip: 'Menu',
                      icon: const Icon(Icons.menu, color: Colors.white),
                      onSelected: (v) {
                        switch (v) {
                          case 'inicio':
                            NavPublica.irParaInicio(context);
                          case 'jiu':
                            NavPublica.irParaModalidade(
                                context, Modalidade.jiuJitsu);
                          case 'func':
                            NavPublica.irParaModalidade(
                                context, Modalidade.funcional);
                          case 'prof':
                            areaProfessor();
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'inicio', child: Text('Início')),
                        PopupMenuItem(value: 'jiu', child: Text('Jiu-Jitsu')),
                        PopupMenuItem(value: 'func', child: Text('Funcional')),
                        PopupMenuDivider(),
                        PopupMenuItem(
                            value: 'prof', child: Text('Área do Professor')),
                      ],
                    ),
                ],
              ),
              ...slivers,
              SliverToBoxAdapter(child: RodapePublico(modalidade: atual)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bloco de seção com título centralizado.
/// Cinza dos textos pequenos das páginas públicas, mais escuro que
/// [ArenaTheme.textoSec] para ler bem sobre o fundo claro.
const corTextoSec = Color(0xFF3F4A43);

class SecaoPublica extends StatelessWidget {
  const SecaoPublica({
    super.key,
    required this.titulo,
    required this.child,
    this.subtitulo,
    this.fundo,
  });
  final String titulo;
  final String? subtitulo;
  final Widget child;
  final Color? fundo;

  @override
  Widget build(BuildContext context) {
    final estreito = MediaQuery.sizeOf(context).width < 600;
    return Container(
      color: fundo,
      padding:
          EdgeInsets.symmetric(horizontal: 20, vertical: estreito ? 28 : 40),
      child: LarguraMax(
        child: Column(
          children: [
            Semantics(
              headingLevel: 2,
              child: Text(titulo,
                  textAlign: TextAlign.center,
                  style: ArenaTheme.titulo(estreito ? 26 : 32)),
            ),
            if (subtitulo != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitulo!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: corTextoSec, fontSize: 16),
              ),
            ],
            const SizedBox(height: 22),
            child,
          ],
        ),
      ),
    );
  }
}

/// Ilustração com cantos arredondados.
class Ilustracao extends StatelessWidget {
  const Ilustracao(this.asset, {super.key, this.raio = 20});
  final String asset;
  final double raio;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(raio),
      child: AspectRatio(
        aspectRatio: 3 / 2,
        child: SvgPicture.asset(asset, fit: BoxFit.cover),
      ),
    );
  }
}

/// Topo das páginas de modalidade: texto + ilustração.
class TopoModalidade extends StatelessWidget {
  const TopoModalidade({
    super.key,
    required this.conteudo,
    required this.onAgendar,
    required this.onHorarios,
  });
  final ConteudoModalidade conteudo;
  final VoidCallback onAgendar;
  final VoidCallback onHorarios;

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;
    final texto = Column(
      crossAxisAlignment:
          largo ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          conteudo.etiqueta,
          style: const TextStyle(
            color: ArenaTheme.dourado,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          headingLevel: 1,
          child: Text(
            conteudo.titulo,
            textAlign: largo ? TextAlign.start : TextAlign.center,
            style: ArenaTheme.titulo(largo ? 46 : 32, color: Colors.white),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          conteudo.subtitulo,
          textAlign: largo ? TextAlign.start : TextAlign.center,
          style: const TextStyle(
              color: Color(0xFFD5E3D2), fontSize: 17, height: 1.5),
        ),
        const SizedBox(height: 24),
        BotoesChamada(
            onAgendar: onAgendar, onHorarios: onHorarios, centralizar: !largo),
      ],
    );
    final ilus = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Ilustracao(conteudo.ilustracao),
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
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: largo ? 64 : 36),
      child: LarguraMax(
        child: largo
            ? Row(
                children: [
                  Expanded(child: texto),
                  const SizedBox(width: 40),
                  Expanded(child: ilus),
                ],
              )
            : Column(children: [ilus, const SizedBox(height: 24), texto]),
      ),
    );
  }
}

class BotoesChamada extends StatelessWidget {
  const BotoesChamada({
    super.key,
    required this.onAgendar,
    required this.onHorarios,
    this.centralizar = false,
  });
  final VoidCallback onAgendar;
  final VoidCallback onHorarios;
  final bool centralizar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: centralizar ? WrapAlignment.center : WrapAlignment.start,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: ArenaTheme.dourado,
            foregroundColor: ArenaTheme.verdeNoite,
          ),
          onPressed: onAgendar,
          icon: const Icon(Icons.sports_martial_arts),
          label: const Text('Agendar aula experimental grátis'),
        ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white54),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
          onPressed: onHorarios,
          icon: const Icon(Icons.schedule),
          label: const Text('Ver horários'),
        ),
      ],
    );
  }
}

/// Grade de tópicos com ícone (benefícios, para quem é...).
class GradeTopicos extends StatelessWidget {
  const GradeTopicos(this.topicos, {super.key});
  final List<Topico> topicos;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: [
        for (final t in topicos)
          SizedBox(
            width: 250,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: ArenaTheme.douradoClaro,
                      child: Icon(t.icone, color: ArenaTheme.verde),
                    ),
                    const SizedBox(height: 12),
                    Text(t.titulo, style: ArenaTheme.titulo(18)),
                    const SizedBox(height: 6),
                    Text(t.texto, style: const TextStyle(height: 1.4)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Lista de checagem com ilustração ao lado ("Sua primeira aula").
class PrimeiraAula extends StatelessWidget {
  const PrimeiraAula(
      {super.key, required this.itens, required this.ilustracao});
  final List<String> itens;
  final String ilustracao;

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;
    final lista = Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final i in itens)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle,
                        color: ArenaTheme.verde, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(i,
                            style: const TextStyle(fontSize: 15, height: 1.4))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    final ilus = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Ilustracao(ilustracao),
    );
    return largo
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: ilus),
              const SizedBox(width: 32),
              Expanded(child: lista)
            ],
          )
        : Column(children: [ilus, const SizedBox(height: 16), lista]);
  }
}

/// Grade de horários (todas as turmas ou só de uma modalidade).
class HorariosSecao extends StatelessWidget {
  const HorariosSecao({super.key, this.modalidade});
  final Modalidade? modalidade;

  @override
  Widget build(BuildContext context) {
    final turmas = context
        .watch<ArenaProvider>()
        .turmas
        .where((t) =>
            t.ativa && (modalidade == null || t.modalidade == modalidade))
        .toList();
    return SecaoPublica(
      titulo:
          modalidade == null ? 'Horários' : 'Horários de ${modalidade!.label}',
      subtitulo: 'Grade semanal na arena coberta do condomínio.',
      fundo: Colors.white,
      child: modalidade == Modalidade.jiuJitsu
          ? Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (final t in turmas) _CartaoTurma(t),
                // Turma sem horário cadastrado no painel: avisa, sem inventar.
                if (!turmas.any((t) => t.ehKids))
                  const _TurmaAConfirmar('Jiu-Jitsu Kids'),
                if (!turmas.any((t) => !t.ehKids))
                  const _TurmaAConfirmar('Jiu-Jitsu Adulto'),
              ],
            )
          : turmas.isEmpty
              ? const Text(
                  'Grade em montagem — fale com o professor pelo formulário abaixo.',
                  textAlign: TextAlign.center,
                )
              : Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [for (final t in turmas) _CartaoTurma(t)],
                ),
    );
  }
}

class _CartaoTurma extends StatelessWidget {
  const _CartaoTurma(this.t);
  final TurmaArena t;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: Card(
        color: ArenaTheme.fundo,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ModalidadeChip(t.modalidade),
              const SizedBox(height: 10),
              Text(t.nome, style: ArenaTheme.titulo(18)),
              const SizedBox(height: 6),
              Text(t.diasTexto,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(t.duracaoMin == null
                  ? t.horarioTexto
                  : '${t.horarioTexto} (${t.duracaoMin} min)'),
              if (t.publico.isNotEmpty)
                Text(t.publico, style: const TextStyle(color: corTextoSec)),
              Text('Até ${t.vagas} alunos por turma',
                  style: const TextStyle(color: corTextoSec, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Turma sem horário no painel: cartão "a confirmar com o professor".
class _TurmaAConfirmar extends StatelessWidget {
  const _TurmaAConfirmar(this.nome);
  final String nome;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: Card(
        color: ArenaTheme.fundo,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ModalidadeChip(Modalidade.jiuJitsu),
              const SizedBox(height: 10),
              Text(nome, style: ArenaTheme.titulo(18)),
              const SizedBox(height: 6),
              const Text('Horários a confirmar com o professor.',
                  style: TextStyle(color: corTextoSec)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Planos e preços. Na página de uma modalidade, destaca o plano dela.
class PlanosSecao extends StatelessWidget {
  const PlanosSecao({super.key, this.modalidade, this.onQuero});
  final Modalidade? modalidade;

  /// Botão "Quero este plano" (recebe o nome do plano). null = sem botão.
  final void Function(String plano)? onQuero;

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    String preco(double v) => v > 0 ? ArenaRegras.formatarMoeda(v) : 'Consulte';
    final planos = [
      (
        'Jiu-Jitsu',
        'Turmas de Jiu-Jitsu',
        cfg.precoJiuJitsu,
        Icons.sports_martial_arts,
        modalidade == Modalidade.jiuJitsu
      ),
      (
        'Funcional',
        'Turmas de Funcional',
        cfg.precoFuncional,
        Icons.fitness_center,
        modalidade == Modalidade.funcional
      ),
      (
        'Combo',
        'Jiu-Jitsu + Funcional',
        cfg.precoCombo,
        Icons.workspace_premium,
        modalidade == null
      ),
    ];
    return SecaoPublica(
      titulo: 'Planos',
      subtitulo: 'Mensalidade simples. Quer as duas modalidades? Veja o Combo.',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.center,
        children: [
          for (final (nome, desc, valor, icone, destaque) in planos)
            SizedBox(
              width: 240,
              child: Card(
                color: destaque ? ArenaTheme.verdeNoite : Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(icone, size: 36, color: ArenaTheme.dourado),
                      const SizedBox(height: 8),
                      Text(nome,
                          style: ArenaTheme.titulo(20,
                              color:
                                  destaque ? Colors.white : ArenaTheme.texto)),
                      Text(desc,
                          style: TextStyle(
                              color: destaque ? Colors.white70 : corTextoSec)),
                      const SizedBox(height: 12),
                      Text(preco(valor),
                          style:
                              ArenaTheme.titulo(28, color: ArenaTheme.dourado)),
                      if (valor > 0)
                        Text('por mês',
                            style: TextStyle(
                                color:
                                    destaque ? Colors.white70 : corTextoSec)),
                      if (onQuero != null) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: destaque
                              ? FilledButton(
                                  style: FilledButton.styleFrom(
                                      backgroundColor: ArenaTheme.dourado,
                                      foregroundColor: ArenaTheme.verdeNoite),
                                  onPressed: () => onQuero!(nome),
                                  child: const Text('Quero este plano'),
                                )
                              : OutlinedButton(
                                  onPressed: () => onQuero!(nome),
                                  child: const Text('Quero este plano'),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          if (modalidade != null)
            SizedBox(
              width: 240,
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: ArenaTheme.dourado, width: 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.card_giftcard,
                          size: 36, color: ArenaTheme.dourado),
                      const SizedBox(height: 8),
                      Text('Aula experimental', style: ArenaTheme.titulo(20)),
                      const Text('Sem compromisso',
                          style: TextStyle(color: corTextoSec)),
                      const SizedBox(height: 12),
                      Text('Grátis',
                          style:
                              ArenaTheme.titulo(28, color: ArenaTheme.dourado)),
                      const Text(
                          'Venha de roupa de treino e traga água. '
                          'Veja abaixo como se preparar.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: corTextoSec, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Quem é o professor": foto + texto editável em Configurações.
class ProfessorSecao extends StatelessWidget {
  const ProfessorSecao({super.key});

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    final largo = MediaQuery.sizeOf(context).width >= 760;
    final foto = Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
          shape: BoxShape.circle, color: ArenaTheme.dourado),
      child: const CircleAvatar(
        radius: 90,
        backgroundImage: AssetImage('assets/images/arena/prof_fabio.jpg'),
      ),
    );
    final texto = Column(
      crossAxisAlignment:
          largo ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(cfg.nomeProfessor,
            style: ArenaTheme.titulo(26, color: Colors.white)),
        const SizedBox(height: 4),
        const Text('Jiu-Jitsu & Funcional',
            style: TextStyle(
                color: ArenaTheme.dourado, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        Text(
          cfg.bioProfessor,
          textAlign: largo ? TextAlign.start : TextAlign.center,
          style: const TextStyle(
              color: Color(0xFFD5E3D2), fontSize: 16, height: 1.6),
        ),
      ],
    );
    return Container(
      color: ArenaTheme.marinho,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: LarguraMax(
        max: 900,
        child: Column(
          children: [
            Text('Quem é o professor',
                style: ArenaTheme.titulo(30, color: Colors.white)),
            const SizedBox(height: 28),
            largo
                ? Row(children: [
                    foto,
                    const SizedBox(width: 36),
                    Expanded(child: texto)
                  ])
                : Column(children: [foto, const SizedBox(height: 20), texto]),
          ],
        ),
      ),
    );
  }
}

/// Depoimentos publicados. Sem nenhum publicado, a seção não aparece.
class DepoimentosSecao extends StatelessWidget {
  const DepoimentosSecao({super.key, this.modalidade});
  final Modalidade? modalidade;

  @override
  Widget build(BuildContext context) {
    final lista = context.watch<ArenaProvider>().depoimentosDoSite(modalidade);
    if (lista.isEmpty) return const SizedBox.shrink();
    return SecaoPublica(
      titulo: 'Quem treina, recomenda',
      fundo: Colors.white,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.center,
        children: [
          for (final d in lista.take(6))
            SizedBox(
              width: 330,
              child: Card(
                color: ArenaTheme.fundo,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.format_quote,
                          color: ArenaTheme.dourado, size: 32),
                      Text(d.texto,
                          style: const TextStyle(fontSize: 15, height: 1.5)),
                      const SizedBox(height: 12),
                      Text(d.nome,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (d.descricao.isNotEmpty)
                        Text(d.descricao,
                            style: const TextStyle(
                                color: ArenaTheme.textoSec, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Perguntas frequentes (sanfona).
class PerguntasSecao extends StatelessWidget {
  const PerguntasSecao(this.perguntas, {super.key});
  final List<Pergunta> perguntas;

  @override
  Widget build(BuildContext context) {
    return SecaoPublica(
      titulo: 'Perguntas frequentes',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final p in perguntas)
                ExpansionTile(
                  title: Text(p.pergunta,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.resposta, style: const TextStyle(height: 1.5))
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Formulário de aula experimental (vira "Interessado" no painel).
class FormularioExperimental extends StatefulWidget {
  const FormularioExperimental(
      {super.key, this.modalidadeInicial = Modalidade.jiuJitsu});
  final Modalidade modalidadeInicial;

  @override
  State<FormularioExperimental> createState() => _FormularioExperimentalState();
}

class _FormularioExperimentalState extends State<FormularioExperimental> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _whats = TextEditingController();
  final _obs = TextEditingController();
  late Modalidade _modalidade = widget.modalidadeInicial;
  bool _enviando = false;
  bool _enviado = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _whats.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _enviando = true;
      _erro = null;
    });
    try {
      await context.read<ArenaProvider>().registrarInteressado(
            nome: _nome.text,
            whatsapp: _whats.text,
            modalidade: _modalidade,
            idadeOuObs: _obs.text,
          );
      ArenaAnalytics.evento(
          ArenaAnalytics.formularioEnviado, {'modalidade': _modalidade.label});
      if (mounted) setState(() => _enviado = true);
    } catch (_) {
      if (mounted) {
        setState(() => _erro =
            'Não conseguimos enviar agora. Tente de novo ou chame no WhatsApp.');
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SecaoPublica(
      titulo: 'Aula experimental grátis',
      subtitulo: 'Deixe seu contato e o professor responde pelo WhatsApp.',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _enviado
                ? Column(
                    children: [
                      const Icon(Icons.check_circle,
                          size: 56, color: ArenaTheme.verde),
                      const SizedBox(height: 12),
                      Text('Pedido enviado!', style: ArenaTheme.titulo(22)),
                      const SizedBox(height: 6),
                      const Text(
                          'Em breve o professor entra em contato. Oss! 🥋',
                          textAlign: TextAlign.center),
                    ],
                  )
                : Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SegmentedButton<Modalidade>(
                          segments: [
                            for (final m in Modalidade.values)
                              ButtonSegment(
                                  value: m,
                                  icon: Icon(m.icone),
                                  label: Text(m.label)),
                          ],
                          selected: {_modalidade},
                          onSelectionChanged: (s) =>
                              setState(() => _modalidade = s.first),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nome,
                          textCapitalization: TextCapitalization.words,
                          decoration:
                              const InputDecoration(labelText: 'Seu nome'),
                          validator: (v) => (v ?? '').trim().length < 2
                              ? 'Informe seu nome'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _whats,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'WhatsApp',
                            hintText: '(91) 9 0000-0000',
                          ),
                          validator: (v) =>
                              (v ?? '').replaceAll(RegExp(r'\D'), '').length <
                                      10
                                  ? 'Informe um WhatsApp com DDD'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _obs,
                          decoration: const InputDecoration(
                            labelText: 'Para quem é? (opcional)',
                            hintText:
                                'Ex.: meu filho de 8 anos / para mim, iniciante',
                          ),
                        ),
                        if (_erro != null) ...[
                          const SizedBox(height: 12),
                          Text(_erro!,
                              style:
                                  const TextStyle(color: ArenaTheme.vermelho)),
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _enviando ? null : _enviar,
                          child: Text(_enviando
                              ? 'Enviando...'
                              : 'Quero minha aula experimental'),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class RodapePublico extends StatelessWidget {
  const RodapePublico({super.key, this.modalidade});
  final Modalidade? modalidade;

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    return Container(
      color: ArenaTheme.verdeNoite,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 88),
      child: LarguraMax(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/images/app_icon.jpg',
                      width: 40, height: 40),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.add, color: ArenaTheme.dourado),
                const SizedBox(width: 12),
                const CircleAvatar(
                  radius: 20,
                  backgroundImage:
                      AssetImage('assets/images/arena/prof_fabio.jpg'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(cfg.nomeProfessor,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(cfg.localCompleto,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 14),
            ContatoBotoes(local: cfg.localCompleto, modalidade: modalidade),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => launchUrl(Uri.base.resolve('/'),
                      webOnlyWindowName: '_self'),
                  child: const Text('Conheça o Futebol da Criançada',
                      style: TextStyle(color: ArenaTheme.dourado)),
                ),
                if (cfg.instagram.isNotEmpty)
                  TextButton(
                    onPressed: () => launchUrl(
                      Uri.parse('https://instagram.com/${cfg.instagram}'),
                      mode: LaunchMode.externalApplication,
                    ),
                    child: Text('@${cfg.instagram}',
                        style: const TextStyle(color: ArenaTheme.dourado)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Abre o WhatsApp do professor com a mensagem pronta e registra o clique.
Future<void> abrirWhatsAppProfessor(String telefone, Modalidade? modalidade,
    {required String origem}) {
  ArenaAnalytics.evento(ArenaAnalytics.whatsapp, {
    'origem': origem,
    'pagina': modalidade?.label ?? 'Início',
  });
  final assunto = modalidade == null
      ? 'as aulas de Jiu-Jitsu e Funcional'
      : 'a aula experimental de ${modalidade.label}';
  return WhatsAppService.abrirConversa(
    telefone: telefone,
    mensagem: 'Olá, prof. Fábio! Quero saber sobre $assunto.',
  ).then((_) {});
}

/// Formata o número para exibir: (91) 9 8888-7777.
String telefoneVisivel(String bruto) {
  var d = bruto.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('55') && d.length >= 12) d = d.substring(2);
  if (d.length == 11) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 3)} '
        '${d.substring(3, 7)}-${d.substring(7)}';
  }
  if (d.length == 10) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
  }
  return bruto;
}

/// Botões de contato direto: WhatsApp e Ligar (só com o número cadastrado em
/// Configurações) e o mapa da arena no Google Maps.
class ContatoBotoes extends StatelessWidget {
  const ContatoBotoes({super.key, required this.local, this.modalidade});
  final String local;
  final Modalidade? modalidade;

  static Uri mapa(String local) => Uri.https('www.google.com', '/maps/search/',
      {'api': '1', 'query': local.replaceAll('Arena coberta — ', '')});

  @override
  Widget build(BuildContext context) {
    final fone = context.watch<ArenaProvider>().config.whatsappProfessor.trim();
    const borda = BorderSide(color: ArenaTheme.dourado);
    final estiloBorda =
        OutlinedButton.styleFrom(foregroundColor: Colors.white, side: borda);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        if (fone.isNotEmpty) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: Colors.white),
            onPressed: () =>
                abrirWhatsAppProfessor(fone, modalidade, origem: 'rodape'),
            icon: const Icon(Icons.chat),
            label: const Text('Falar no WhatsApp'),
          ),
          OutlinedButton.icon(
            style: estiloBorda,
            onPressed: () {
              ArenaAnalytics.evento(ArenaAnalytics.ligar);
              WhatsAppService.ligarTelefone(fone);
            },
            icon: const Icon(Icons.call),
            label: Text('Ligar · ${telefoneVisivel(fone)}'),
          ),
        ],
        OutlinedButton.icon(
          style: estiloBorda,
          onPressed: () {
            ArenaAnalytics.evento(ArenaAnalytics.mapa);
            launchUrl(mapa(local), mode: LaunchMode.externalApplication);
          },
          icon: const Icon(Icons.place),
          label: const Text('Ver no Google Maps'),
        ),
      ],
    );
  }
}
