import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../arena_provider.dart';
import '../../arena_theme.dart';
import '../../models/faixa.dart';
import '../../models/modalidade.dart';
import '../../services/arena_analytics.dart';
import 'conteudo_modalidades.dart';
import 'jiu_jitsu_estilo.dart';
import 'secoes_publicas.dart';

/// Página pública de uma modalidade: /arena/jiu-jitsu ou /arena/funcional.
class ModalidadePublicaScreen extends StatefulWidget {
  const ModalidadePublicaScreen({
    super.key,
    required this.modalidade,
    required this.onAreaProfessor,
  });
  final Modalidade modalidade;
  final VoidCallback onAreaProfessor;

  @override
  State<ModalidadePublicaScreen> createState() =>
      _ModalidadePublicaScreenState();
}

class _ModalidadePublicaScreenState extends State<ModalidadePublicaScreen> {
  final _horarios = GlobalKey();
  final _formulario = GlobalKey();

  void _ir(GlobalKey k) {
    final ctx = k.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
  }

  final _turmas = GlobalKey();

  void _agendar() {
    ArenaAnalytics.evento(
        ArenaAnalytics.agendarAula, {'pagina': widget.modalidade.label});
    _ir(_formulario);
  }

  void _quero(String plano) {
    ArenaAnalytics.evento(ArenaAnalytics.plano,
        {'plano': plano, 'pagina': widget.modalidade.label});
    _ir(_formulario);
  }

  /// Responde a idade da turma Kids direto, quando o professor cadastrou a
  /// faixa etária no painel. Sem o dado, mantém o texto original.
  List<Pergunta> _comIdade(List<Pergunta> perguntas) {
    final kids = context
        .watch<ArenaProvider>()
        .turmas
        .where((t) =>
            t.ativa &&
            t.modalidade == Modalidade.jiuJitsu &&
            t.ehKids &&
            t.publico.trim().isNotEmpty)
        .map((t) => t.publico.trim())
        .toSet();
    if (kids.isEmpty) return perguntas;
    return [
      for (final p in perguntas)
        p.pergunta.startsWith('Com que idade')
            ? Pergunta(p.pergunta,
                'A turma Kids é para ${kids.join(' / ')}. Na dúvida, chame o professor pelo formulário.')
            : p,
    ];
  }

  /// Página de Jiu-Jitsu no visual "tatame escuro".
  List<Widget> _slivers(ConteudoModalidade c) {
    Widget s(Widget w) => SliverToBoxAdapter(child: w);
    return [
      s(HeroJJ(onAgendar: _agendar, onKids: () => _ir(_turmas))),
      s(BeneficiosJJ(
        itens: [
          for (final b in c.beneficios) ItemIcone(b.icone, b.titulo, b.texto),
        ],
        onAgendar: _agendar,
      )),
      s(ProfessorJJ(onContato: () => _ir(_formulario))),
      s(const ValoresJJ(itens: _valores)),
      s(KeyedSubtree(
          key: _turmas, child: const ProgramasJJ(programas: _programas))),
      s(const _Faixas()),
      s(KeyedSubtree(
          key: _horarios, child: HorariosSecao(modalidade: widget.modalidade))),
      s(ConviteJJ(onAgendar: _agendar)),
      s(const DepoimentosJJ()),
      s(PlanosSecao(modalidade: widget.modalidade, onQuero: _quero)),
      s(SecaoPublica(
        titulo: 'Sua primeira aula',
        subtitulo: 'O que levar e como se preparar.',
        child: PrimeiraAula(
          itens: c.primeiraAula,
          ilustracao: 'assets/images/arena/primeira-aula.svg',
        ),
      )),
      s(PerguntasSecao(_comIdade(c.perguntas))),
      s(KeyedSubtree(
        key: _formulario,
        child: FormularioExperimental(modalidadeInicial: widget.modalidade),
      )),
      s(_OutraModalidade(atual: widget.modalidade)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = ConteudoModalidade.de(widget.modalidade);
    final jiu = widget.modalidade == Modalidade.jiuJitsu;
    Widget s(Widget w) => SliverToBoxAdapter(child: w);
    if (jiu) {
      return Title(
        title:
            '${c.modalidade.label} — Prof. Fábio Peixoto | Arena Flor do Ananin',
        color: ArenaTheme.verde,
        child: PaginaPublica(
          atual: widget.modalidade,
          onAreaProfessor: widget.onAreaProfessor,
          slivers: _slivers(c),
        ),
      );
    }

    return Title(
      title:
          '${c.modalidade.label} — Prof. Fábio Peixoto | Arena Flor do Ananin',
      color: ArenaTheme.verde,
      child: PaginaPublica(
        atual: widget.modalidade,
        onAreaProfessor: widget.onAreaProfessor,
        slivers: [
          s(TopoModalidade(
            conteudo: c,
            onAgendar: _agendar,
            onHorarios: () => _ir(_horarios),
          )),
          s(SecaoPublica(
              titulo: c.beneficiosTitulo, child: GradeTopicos(c.beneficios))),
          if (jiu) ...[
            s(const _KidsAdulto()),
            s(const _Faixas()),
          ] else ...[
            s(const _RoteiroFuncional()),
          ],
          s(KeyedSubtree(
              key: _horarios,
              child: HorariosSecao(modalidade: widget.modalidade))),
          s(SecaoPublica(
            titulo: 'Sua primeira aula',
            subtitulo: 'O que levar e como se preparar.',
            child: PrimeiraAula(
              itens: c.primeiraAula,
              ilustracao: jiu
                  ? 'assets/images/arena/primeira-aula.svg'
                  : 'assets/images/arena/funcional-turma.svg',
            ),
          )),
          s(DepoimentosSecao(modalidade: widget.modalidade)),
          s(PlanosSecao(modalidade: widget.modalidade, onQuero: _quero)),
          s(const ProfessorSecao()),
          s(PerguntasSecao(c.perguntas)),
          s(KeyedSubtree(
            key: _formulario,
            child: FormularioExperimental(modalidadeInicial: widget.modalidade),
          )),
          s(_OutraModalidade(atual: widget.modalidade)),
        ],
      ),
    );
  }
}

const _valores = [
  ItemIcone(Icons.handshake_outlined, 'Respeito',
      'Cumprimentar o colega, ouvir o professor e cuidar de quem treina com você.'),
  ItemIcone(Icons.event_repeat, 'Disciplina',
      'Constância vence talento: um treino de cada vez, toda semana.'),
  ItemIcone(Icons.self_improvement, 'Autocontrole',
      'Manter a calma sob pressão e pensar antes de agir, dentro e fora do tatame.'),
  ItemIcone(Icons.trending_up, 'Persistência',
      'Errar, ajustar e tentar de novo. Cada grau é prova do caminho percorrido.'),
  ItemIcone(Icons.groups_outlined, 'Companheirismo',
      'Ninguém evolui sozinho: o colega de treino é parceiro, não adversário.'),
];

const _programas = [
  Programa(
    nome: 'Kids',
    icone: Icons.child_care,
    chamada: 'Aprender brincando, crescer com limites.',
    pontos: [
      'Jogos e brincadeiras que ensinam a técnica',
      'Foco, respeito e autocontrole',
      'Faixas infantis: cada conquista é comemorada',
      'Pais acompanham presença e graduação',
    ],
    filtroKids: true,
  ),
  Programa(
    nome: 'Adulto',
    icone: Icons.sports_martial_arts,
    chamada: 'Para quem está começando ou voltando a treinar.',
    pontos: [
      'Fundamentos explicados passo a passo',
      'Defesa pessoal com técnica e alavanca',
      'Condicionamento e alívio do estresse',
      'Treino no seu ritmo, sem competição obrigatória',
    ],
    filtroKids: false,
  ),
];

class _KidsAdulto extends StatelessWidget {
  const _KidsAdulto();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final largo = MediaQuery.sizeOf(context).width >= 900;
    List<String> turmas(bool kids) => p.turmas
        .where((t) =>
            t.ativa &&
            t.modalidade == Modalidade.jiuJitsu &&
            t.nome.toLowerCase().contains('kids') == kids)
        .map((t) => '${t.nome}: ${t.diasTexto}, ${t.horaInicio}')
        .toList();

    Widget cartao(String titulo, String ilustracao, List<String> pontos,
            List<String> grade) =>
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Ilustracao(ilustracao, raio: 0),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo,
                        style:
                            ArenaTheme.titulo(24, color: ArenaTheme.marinho)),
                    const SizedBox(height: 12),
                    for (final t in pontos)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle,
                                size: 18, color: ArenaTheme.dourado),
                            const SizedBox(width: 8),
                            Expanded(child: Text(t)),
                          ],
                        ),
                      ),
                    if (grade.isNotEmpty) ...[
                      const Divider(height: 24),
                      for (final g in grade)
                        Text(g,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );

    final kids = cartao(
      'Kids',
      'assets/images/arena/jiu-jitsu-kids.svg',
      const [
        'Aulas com brincadeiras e jogos que ensinam a técnica',
        'Respeito, foco e autocontrole — valores que vão para a escola e para casa',
        'Faixas infantis coloridas: cada conquista é comemorada',
        'Os pais acompanham presença e graduação',
      ],
      turmas(true),
    );
    final adulto = cartao(
      'Adulto',
      'assets/images/arena/jiu-jitsu.svg',
      const [
        'Para iniciantes e para quem já treinou e quer voltar',
        'Defesa pessoal com técnica e alavanca',
        'Condicionamento e alívio do estresse depois do trabalho',
        'Treino de chão no ritmo de cada um, sem competição obrigatória',
      ],
      turmas(false),
    );
    return SecaoPublica(
      titulo: 'Turmas Kids e Adulto',
      subtitulo: 'Horários separados, linguagem certa para cada idade.',
      fundo: Colors.white,
      child: largo
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: kids),
                const SizedBox(width: 16),
                Expanded(child: adulto),
              ],
            )
          : Column(children: [kids, const SizedBox(height: 16), adulto]),
    );
  }
}

class _Faixas extends StatelessWidget {
  const _Faixas();

  @override
  Widget build(BuildContext context) {
    final infantis = [Faixa.branca, ...Faixa.values.where((f) => f.infantil)];
    final adultas = Faixa.values.where((f) => !f.infantil).toList();

    Widget trilha(String titulo, String sub, List<Faixa> faixas) => Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: ArenaTheme.titulo(20)),
                Text(sub, style: const TextStyle(color: ArenaTheme.textoSec)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (final f in faixas)
                      SizedBox(
                        width: 104,
                        child: Column(
                          children: [
                            FaixaVisual(
                                faixa: f, graus: 0, largura: 96, altura: 16),
                            const SizedBox(height: 4),
                            Text(f.label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );

    return SecaoPublica(
      titulo: 'Como funciona a graduação',
      subtitulo:
          'Cada presença conta. Com tempo de treino e evolução, vêm os graus '
          '(listras brancas na ponta preta) e depois a próxima faixa.',
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var g = 0; g <= Faixa.maxGraus; g++)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaixaVisual(
                        faixa: Faixa.branca, graus: g, largura: 70, altura: 14),
                    const SizedBox(height: 4),
                    Text(
                        g == 0 ? 'sem grau' : '$g ${g == 1 ? 'grau' : 'graus'}',
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 24),
          trilha('Faixas infantis', 'de 4 a 15 anos', infantis),
          const SizedBox(height: 16),
          trilha('Faixas adultas', 'a partir de 16 anos', adultas),
        ],
      ),
    );
  }
}

class _RoteiroFuncional extends StatelessWidget {
  const _RoteiroFuncional();

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;
    final etapas = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            for (final (i, (tempo, titulo, texto))
                in ConteudoModalidade.roteiroFuncional.indexed)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: ArenaTheme.verde,
                        child: Text('${i + 1}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                      if (i < ConteudoModalidade.roteiroFuncional.length - 1)
                        Container(
                            width: 2, height: 46, color: ArenaTheme.verdeClaro),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$titulo · $tempo',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 16)),
                          Text(texto,
                              style:
                                  const TextStyle(color: ArenaTheme.textoSec)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
    const ilus = Ilustracao('assets/images/arena/funcional-turma.svg');
    return SecaoPublica(
      titulo: 'Como é uma aula',
      subtitulo:
          'Cerca de 55 minutos, em grupo, com o professor corrigindo de perto.',
      fundo: Colors.white,
      child: largo
          ? Row(
              children: [
                const Expanded(child: ilus),
                const SizedBox(width: 32),
                Expanded(child: etapas),
              ],
            )
          : Column(children: [ilus, const SizedBox(height: 16), etapas]),
    );
  }
}

class _OutraModalidade extends StatelessWidget {
  const _OutraModalidade({required this.atual});
  final Modalidade atual;

  @override
  Widget build(BuildContext context) {
    final outra = atual == Modalidade.jiuJitsu
        ? Modalidade.funcional
        : Modalidade.jiuJitsu;
    final c = ConteudoModalidade.de(outra);
    return Container(
      color: ArenaTheme.douradoClaro,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: LarguraMax(
        max: 820,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            Text('Que tal combinar com ${outra.label}?',
                style: ArenaTheme.titulo(20)),
            FilledButton.icon(
              onPressed: () => NavPublica.irParaModalidade(context, outra),
              icon: Icon(outra.icone),
              label: Text('Conhecer o ${outra.label}'),
            ),
            Text(c.chamadaCard,
                style: const TextStyle(color: ArenaTheme.textoSec)),
          ],
        ),
      ),
    );
  }
}
