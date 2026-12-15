import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/whatsapp_service.dart';
import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/modalidade.dart';
import '../models/turma_arena.dart';
import '../services/arena_regras.dart';

/// Página pública: o "cartão de visitas" do Prof. Fábio no site.
/// Ordem das seções = funil: conhecer → ver horários/preços → pedir aula.
class LandingArenaScreen extends StatefulWidget {
  const LandingArenaScreen({super.key, required this.onAreaProfessor});
  final VoidCallback onAreaProfessor;

  @override
  State<LandingArenaScreen> createState() => _LandingArenaScreenState();
}

class _LandingArenaScreenState extends State<LandingArenaScreen> {
  final _scroll = ScrollController();
  final _chaveHorarios = GlobalKey();
  final _chaveFormulario = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _irPara(GlobalKey k) {
    final ctx = k.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final largo = MediaQuery.sizeOf(context).width >= 860;

    return Scaffold(
      backgroundColor: ArenaTheme.fundo,
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: ArenaTheme.verdeNoite,
            titleSpacing: 16,
            title: Row(
              children: [
                const Icon(Icons.sports_martial_arts, color: ArenaTheme.dourado),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    largo ? '${p.config.nomeProfessor} · Jiu-Jitsu & Funcional' : 'Prof. Fábio',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              if (largo)
                TextButton(
                  onPressed: () => _irPara(_chaveHorarios),
                  child: const Text('Horários', style: TextStyle(color: Colors.white)),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ArenaTheme.dourado,
                    side: const BorderSide(color: ArenaTheme.dourado),
                  ),
                  onPressed: widget.onAreaProfessor,
                  icon: const Icon(Icons.lock_outline, size: 16),
                  label: const Text('Área do Professor'),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _Hero(
              largo: largo,
              onAgendar: () => _irPara(_chaveFormulario),
              onHorarios: () => _irPara(_chaveHorarios),
            ),
          ),
          SliverToBoxAdapter(child: _Modalidades(largo: largo)),
          SliverToBoxAdapter(
            child: KeyedSubtree(key: _chaveHorarios, child: const _Horarios()),
          ),
          const SliverToBoxAdapter(child: _Planos()),
          const SliverToBoxAdapter(child: _Diferenciais()),
          SliverToBoxAdapter(
            child: KeyedSubtree(
              key: _chaveFormulario,
              child: const _FormularioExperimental(),
            ),
          ),
          const SliverToBoxAdapter(child: _Rodape()),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.largo,
    required this.onAgendar,
    required this.onHorarios,
  });
  final bool largo;
  final VoidCallback onAgendar;
  final VoidCallback onHorarios;

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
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
        Text(
          cfg.nomeProfessor.toUpperCase(),
          textAlign: largo ? TextAlign.start : TextAlign.center,
          style: ArenaTheme.titulo(largo ? 52 : 34, color: ArenaTheme.dourado),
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
          style: const TextStyle(color: Color(0xFFD5E3D2), fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: largo ? WrapAlignment.start : WrapAlignment.center,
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
        ),
      ],
    );

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ArenaTheme.verdeNoite, Color(0xFF173F22), ArenaTheme.marinho],
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: largo ? 72 : 40),
      child: LarguraMax(
        child: largo
            ? Row(
                children: [
                  Expanded(child: texto),
                  const SizedBox(width: 48),
                  foto,
                ],
              )
            : Column(children: [foto, const SizedBox(height: 24), texto]),
      ),
    );
  }
}

class _Modalidades extends StatelessWidget {
  const _Modalidades({required this.largo});
  final bool largo;

  static const _textos = {
    Modalidade.jiuJitsu: [
      'Defesa pessoal, disciplina e respeito',
      'Turmas Kids e Adulto, com graduação por faixas',
      'Autoconfiança e controle emocional',
    ],
    Modalidade.funcional: [
      'Condicionamento, força e mobilidade',
      'Treinos adaptados a cada nível',
      'Aulas dinâmicas em grupo, sem aparelhos caros',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final m in Modalidade.values)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: m.cor,
                  child: Icon(m.icone, color: ArenaTheme.dourado, size: 30),
                ),
                const SizedBox(height: 16),
                Text(m.label, style: ArenaTheme.titulo(26, color: m.cor)),
                const SizedBox(height: 12),
                for (final t in _textos[m]!)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle, size: 18, color: ArenaTheme.dourado),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t, style: const TextStyle(fontSize: 15))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
    ];
    return _Secao(
      titulo: 'Duas modalidades, um só lugar',
      subtitulo: 'Escolha uma ou combine as duas.',
      child: largo
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 16),
                Expanded(child: cards[1]),
              ],
            )
          : Column(children: [cards[0], const SizedBox(height: 16), cards[1]]),
    );
  }
}

class _Horarios extends StatelessWidget {
  const _Horarios();

  @override
  Widget build(BuildContext context) {
    final turmas = context
        .watch<ArenaProvider>()
        .turmas
        .where((t) => t.ativa)
        .toList();
    return _Secao(
      titulo: 'Horários',
      subtitulo: 'Grade semanal na arena coberta do condomínio.',
      fundo: Colors.white,
      child: turmas.isEmpty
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
              Text(t.diasTexto, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(t.horarioTexto),
              if (t.publico.isNotEmpty)
                Text(t.publico, style: const TextStyle(color: ArenaTheme.textoSec)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Planos extends StatelessWidget {
  const _Planos();

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    String preco(double v) => v > 0 ? ArenaRegras.formatarMoeda(v) : 'Consulte';
    final planos = [
      ('Jiu-Jitsu', cfg.precoJiuJitsu, Icons.sports_martial_arts, false),
      ('Funcional', cfg.precoFuncional, Icons.fitness_center, false),
      ('Combo', cfg.precoCombo, Icons.workspace_premium, true),
    ];
    return _Secao(
      titulo: 'Planos',
      subtitulo: 'Mensalidade simples, sem taxa de matrícula escondida.',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.center,
        children: [
          for (final (nome, valor, icone, destaque) in planos)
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
                      Text(
                        nome,
                        style: ArenaTheme.titulo(
                          20,
                          color: destaque ? Colors.white : ArenaTheme.texto,
                        ),
                      ),
                      if (destaque)
                        const Text(
                          'Jiu-Jitsu + Funcional',
                          style: TextStyle(color: Colors.white70),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        preco(valor),
                        style: ArenaTheme.titulo(28, color: ArenaTheme.dourado),
                      ),
                      if (valor > 0)
                        Text(
                          'por mês',
                          style: TextStyle(
                            color: destaque ? Colors.white70 : ArenaTheme.textoSec,
                          ),
                        ),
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

class _Diferenciais extends StatelessWidget {
  const _Diferenciais();

  @override
  Widget build(BuildContext context) {
    const itens = [
      (Icons.roofing, 'Arena coberta', 'Treino garantido com sol ou chuva, dentro do condomínio.'),
      (Icons.groups, 'Turmas por idade', 'Kids e adultos em horários separados, com atenção a cada aluno.'),
      (Icons.verified, 'Acompanhamento', 'Presença, graduação e evolução registradas no sistema.'),
    ];
    return _Secao(
      titulo: 'Por que treinar aqui',
      fundo: Colors.white,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.center,
        children: [
          for (final (icone, titulo, texto) in itens)
            SizedBox(
              width: 300,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: ArenaTheme.douradoClaro,
                    child: Icon(icone, color: ArenaTheme.verde, size: 30),
                  ),
                  const SizedBox(height: 10),
                  Text(titulo, style: ArenaTheme.titulo(18)),
                  const SizedBox(height: 6),
                  Text(texto, textAlign: TextAlign.center),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FormularioExperimental extends StatefulWidget {
  const _FormularioExperimental();

  @override
  State<_FormularioExperimental> createState() => _FormularioExperimentalState();
}

class _FormularioExperimentalState extends State<_FormularioExperimental> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _whats = TextEditingController();
  final _obs = TextEditingController();
  Modalidade _modalidade = Modalidade.jiuJitsu;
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
      setState(() => _enviado = true);
    } catch (_) {
      setState(() => _erro =
          'Não conseguimos enviar agora. Tente de novo ou chame no WhatsApp.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    return _Secao(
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
                      const Icon(Icons.check_circle, size: 56, color: ArenaTheme.verde),
                      const SizedBox(height: 12),
                      Text('Pedido enviado!', style: ArenaTheme.titulo(22)),
                      const SizedBox(height: 6),
                      const Text(
                        'Em breve o professor entra em contato. Oss! 🥋',
                        textAlign: TextAlign.center,
                      ),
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
                                label: Text(m.label),
                              ),
                          ],
                          selected: {_modalidade},
                          onSelectionChanged: (s) =>
                              setState(() => _modalidade = s.first),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nome,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(labelText: 'Seu nome'),
                          validator: (v) =>
                              (v ?? '').trim().length < 2 ? 'Informe seu nome' : null,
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
                              (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10
                                  ? 'Informe um WhatsApp com DDD'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _obs,
                          decoration: const InputDecoration(
                            labelText: 'Para quem é? (opcional)',
                            hintText: 'Ex.: meu filho de 8 anos / para mim, iniciante',
                          ),
                        ),
                        if (_erro != null) ...[
                          const SizedBox(height: 12),
                          Text(_erro!, style: const TextStyle(color: ArenaTheme.vermelho)),
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _enviando ? null : _enviar,
                          child: Text(_enviando ? 'Enviando...' : 'Quero minha aula experimental'),
                        ),
                        if (cfg.whatsappProfessor.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => WhatsAppService.abrirConversa(
                              telefone: cfg.whatsappProfessor,
                              mensagem:
                                  'Olá, professor! Vi o site e quero saber mais sobre as aulas.',
                            ),
                            icon: const Icon(Icons.chat),
                            label: const Text('Prefiro chamar direto no WhatsApp'),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _Rodape extends StatelessWidget {
  const _Rodape();

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ArenaProvider>().config;
    return Container(
      color: ArenaTheme.verdeNoite,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: LarguraMax(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/images/app_icon.jpg', width: 40, height: 40),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.add, color: ArenaTheme.dourado),
                const SizedBox(width: 12),
                const CircleAvatar(
                  radius: 20,
                  backgroundImage: AssetImage('assets/images/arena/prof_fabio.jpg'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${cfg.nomeProfessor} · ${cfg.local}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.base.resolve('/'),
                    webOnlyWindowName: '_self',
                  ),
                  child: const Text(
                    'Conheça o Futebol da Criançada',
                    style: TextStyle(color: ArenaTheme.dourado),
                  ),
                ),
                if (cfg.instagram.isNotEmpty)
                  TextButton(
                    onPressed: () => launchUrl(
                      Uri.parse('https://instagram.com/${cfg.instagram}'),
                      mode: LaunchMode.externalApplication,
                    ),
                    child: Text(
                      '@${cfg.instagram}',
                      style: const TextStyle(color: ArenaTheme.dourado),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  const _Secao({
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
    return Container(
      color: fundo,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      child: LarguraMax(
        child: Column(
          children: [
            Text(titulo, textAlign: TextAlign.center, style: ArenaTheme.titulo(30)),
            if (subtitulo != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitulo!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: ArenaTheme.textoSec, fontSize: 16),
              ),
            ],
            const SizedBox(height: 28),
            child,
          ],
        ),
      ),
    );
  }
}
