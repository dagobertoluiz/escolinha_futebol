import 'package:flutter/material.dart';

import '../../services/whatsapp_service.dart';
import 'landing_conteudo.dart';
import 'landing_tokens.dart';

// Seções informativas da página pública. Todos os textos vêm de
// `LandingConteudo`; o que não foi preenchido lá fica escondido.
// Os cartões têm fundo branco quase opaco para manter a leitura sobre o
// campo animado (FieldBackground), que continua visível entre as seções.

/// Título padrão das seções: sobrelinha + título + subtítulo opcional.
class LandingTituloSecao extends StatelessWidget {
  const LandingTituloSecao({
    super.key,
    required this.sobrelinha,
    required this.titulo,
    this.subtitulo,
  });

  final String sobrelinha;
  final String titulo;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 680;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sobrelinha.toUpperCase(),
            style: LandingTokens.body(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: LandingTokens.eyebrowVerde,
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              titulo,
              style: LandingTokens.display(
                fontSize: isMobile ? 30 : 36,
                height: 1.2,
                letterSpacing: -0.7,
                color: LandingTokens.textoEscuro,
              ),
            ),
          ),
          if (subtitulo != null) ...[
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Text(
                subtitulo!,
                style: LandingTokens.body(
                  fontSize: 16,
                  height: 1.5,
                  color: LandingTokens.textoCardSec,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Cartão branco usado nas seções informativas.
class LandingCartao extends StatelessWidget {
  const LandingCartao({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.cor,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: cor ?? Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD6E6DA)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1410261A),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Grade responsiva simples: 1 coluna no celular, até [maxColunas] no PC.
class _Grade extends StatelessWidget {
  const _Grade({
    required this.children,
    this.maxColunas = 4,
    this.larguraMinima = 240,
  });

  final List<Widget> children;
  final int maxColunas;
  final double larguraMinima;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final w = constraints.maxWidth;
        var cols = (w / larguraMinima).floor().clamp(1, maxColunas);
        if (cols > children.length) cols = children.length;
        final largura = (w - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final c in children) SizedBox(width: largura, child: c),
          ],
        );
      },
    );
  }
}

class _ItemLista extends StatelessWidget {
  const _ItemLista(this.texto, {this.icone = Icons.check_circle});

  final String texto;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: LandingTokens.numeroRateio),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: LandingTokens.body(
                fontSize: 15,
                height: 1.45,
                color: LandingTokens.textoEscuro,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Linha "Rótulo: valor" usada em contato, rateio e treinos.
class _LinhaInfo extends StatelessWidget {
  const _LinhaInfo({required this.rotulo, required this.valor, this.icone});

  final String rotulo;
  final String valor;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 20, color: LandingTokens.eyebrowVerde),
            const SizedBox(width: 10),
          ],
          Expanded(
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
                      height: 1.45,
                      color: LandingTokens.textoEscuro,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================================
// Faixa de números logo abaixo do topo
// ======================================================================

class LandingNumerosStrip extends StatelessWidget {
  const LandingNumerosStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final itens = <(String, String)>[
      ('3 turmas', 'De até 7 anos a 14 anos'),
      ('R\$ 0', 'Sem mensalidade, sem venda, sem lucro'),
      if (LandingConteudo.temTexto(LandingConteudo.diasDeTreino))
        (LandingConteudo.diasDeTreino!, 'Dias de treino'),
      if (LandingConteudo.temTexto(LandingConteudo.criancasParticipando))
        (LandingConteudo.criancasParticipando!, 'Crianças participando'),
    ];
    return _Grade(
      larguraMinima: 220,
      children: [
        for (final (numero, legenda) in itens)
          LandingCartao(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  numero,
                  style: LandingTokens.display(
                    fontSize: 28,
                    height: 1.1,
                    color: LandingTokens.textoEscuro,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  legenda,
                  style: LandingTokens.body(
                    fontSize: 14,
                    color: LandingTokens.textoCardSec,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ======================================================================
// Sobre e valores
// ======================================================================

class LandingSobreSection extends StatelessWidget {
  const LandingSobreSection({super.key});

  static const _valores = [
    (
      Icons.sports_soccer,
      'Diversão em primeiro lugar',
      'O foco é a criança brincar, aprender e gostar de estar ali.',
    ),
    (
      Icons.groups,
      '100% colaborativa',
      'Monitores organizam os treinos e as famílias participam juntas.',
    ),
    (
      Icons.volunteer_activism,
      'Sem mensalidade e sem lucro',
      'Uniforme e material são comprados em grupo, pelo preço de custo.',
    ),
    (
      Icons.verified_user,
      'Imagem protegida',
      'Só usamos fotos com autorização dos responsáveis.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LandingTituloSecao(
          sobrelinha: 'Sobre o projeto',
          titulo: 'Futebol perto de casa, feito pelas famílias',
        ),
        LandingCartao(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LandingConteudo.sobreTexto,
                style: LandingTokens.body(
                  fontSize: 17,
                  height: 1.6,
                  color: LandingTokens.textoEscuro,
                ),
              ),
              if (LandingConteudo.temTexto(LandingConteudo.historia)) ...[
                const SizedBox(height: 12),
                Text(
                  LandingConteudo.historia!,
                  style: LandingTokens.body(
                    fontSize: 17,
                    height: 1.6,
                    color: LandingTokens.textoEscuro,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Grade(
          children: [
            for (final (icone, titulo, texto) in _valores)
              LandingCartao(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: LandingTokens.verdeLimao,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icone,
                        color: LandingTokens.verdeEscuroHero,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      titulo,
                      style: LandingTokens.display(
                        fontSize: 19,
                        height: 1.2,
                        color: LandingTokens.textoEscuro,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      texto,
                      style: LandingTokens.body(
                        fontSize: 14.5,
                        height: 1.5,
                        color: LandingTokens.textoCardSec,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ======================================================================
// Agenda fixa dos treinos (aparece quando houver horário preenchido)
// ======================================================================

class LandingAgendaSection extends StatelessWidget {
  const LandingAgendaSection({super.key});

  static bool get visivel =>
      LandingConteudo.horariosPreenchidos.isNotEmpty ||
      LandingConteudo.temTexto(LandingConteudo.emCasoDeChuva);

  @override
  Widget build(BuildContext context) {
    final horarios = LandingConteudo.horariosPreenchidos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LandingTituloSecao(
          sobrelinha: 'Treinos',
          titulo: 'Quando e onde a bola rola',
          subtitulo: 'O próximo treino aparece acima e é atualizado sempre. '
              'Aqui fica a agenda fixa de cada turma.',
        ),
        LandingCartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < horarios.length; i++) ...[
                if (i > 0) const Divider(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      horarios[i].turma,
                      style: LandingTokens.display(
                        fontSize: 20,
                        color: LandingTokens.textoEscuro,
                      ),
                    ),
                    Text(
                      horarios[i].idade,
                      style: LandingTokens.body(
                        fontSize: 14,
                        color: LandingTokens.textoCardSec,
                      ),
                    ),
                    Text(
                      horarios[i].horario!,
                      style: LandingTokens.body(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: LandingTokens.textoEscuro,
                      ),
                    ),
                  ],
                ),
              ],
              if (horarios.isNotEmpty) const SizedBox(height: 14),
              const _LinhaInfo(
                icone: Icons.place,
                rotulo: 'Local',
                valor: LandingConteudo.local,
              ),
              if (LandingConteudo.temTexto(LandingConteudo.emCasoDeChuva))
                _LinhaInfo(
                  icone: Icons.umbrella,
                  rotulo: 'Em caso de chuva',
                  valor: LandingConteudo.emCasoDeChuva!,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ======================================================================
// Dia de treino: o que levar e combinados (liga pelo LandingConteudo)
// ======================================================================

class LandingDiaDeTreinoSection extends StatelessWidget {
  const LandingDiaDeTreinoSection({super.key});

  static bool get visivel =>
      LandingConteudo.mostrarOQueLevar || LandingConteudo.mostrarCombinados;

  @override
  Widget build(BuildContext context) {
    Widget bloco(String titulo, List<String> itens, IconData icone) {
      return LandingCartao(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: LandingTokens.display(
                fontSize: 22,
                color: LandingTokens.textoEscuro,
              ),
            ),
            const SizedBox(height: 10),
            for (final item in itens) _ItemLista(item, icone: icone),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LandingTituloSecao(
          sobrelinha: 'Dia de treino',
          titulo: 'Para todo mundo se divertir',
        ),
        _Grade(
          maxColunas: 2,
          larguraMinima: 320,
          children: [
            if (LandingConteudo.mostrarOQueLevar)
              bloco('O que levar', LandingConteudo.oQueLevar,
                  Icons.backpack_outlined),
            if (LandingConteudo.mostrarCombinados)
              bloco('Nossos combinados', LandingConteudo.combinados,
                  Icons.handshake_outlined),
          ],
        ),
      ],
    );
  }
}

// ======================================================================
// Inscrição: passos + botão (substitui a antiga chamada final)
// ======================================================================

class LandingInscricaoSection extends StatelessWidget {
  const LandingInscricaoSection({
    super.key,
    required this.onCriarContaResponsavel,
  });

  final VoidCallback onCriarContaResponsavel;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 680;
    final passos = [
      'Crie sua conta de responsável na Área dos Responsáveis.',
      'Preencha a ficha de inscrição e a autorização da criança.',
      'Informe o tamanho da camisa na ficha do atleta.',
      if (LandingConteudo.temTexto(LandingConteudo.depoisDaInscricao))
        LandingConteudo.depoisDaInscricao!,
    ];

    return Container(
      padding: EdgeInsets.all(isMobile ? 24 : 40),
      decoration: BoxDecoration(
        color: LandingTokens.verdeEscuroHero,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'INSCRIÇÃO',
            style: LandingTokens.body(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: LandingTokens.verdeLimao,
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              'Quer inscrever seu filho ou sua filha?',
              style: LandingTokens.display(
                fontSize: isMobile ? 28 : 34,
                height: 1.1,
                color: LandingTokens.textoClaro,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            LandingConteudo.temTexto(LandingConteudo.quemPodeParticipar)
                ? 'É rápido e feito pelo celular. Quem pode participar: '
                    '${LandingConteudo.quemPodeParticipar}'
                : 'É rápido e feito pelo celular.',
            style: LandingTokens.body(
              fontSize: 16,
              height: 1.5,
              color: LandingTokens.textoSuaveHero,
            ),
          ),
          const SizedBox(height: 22),
          _Grade(
            larguraMinima: 220,
            children: [
              for (var i = 0; i < passos.length; i++)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: LandingTokens.verdeLimao,
                        child: Text(
                          '${i + 1}',
                          style: LandingTokens.display(
                            fontSize: 16,
                            color: LandingTokens.verdeEscuroHero,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        passos[i],
                        style: LandingTokens.body(
                          fontSize: 15,
                          height: 1.45,
                          color: LandingTokens.textoClaro,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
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
                Flexible(
                  child: Text(
                    'Criar conta de responsável',
                    style: LandingTokens.body(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: LandingTokens.verdeEscuroHero,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================================
// Galeria (só com fotos autorizadas)
// ======================================================================

class LandingGaleriaSection extends StatelessWidget {
  const LandingGaleriaSection({super.key});

  static bool get visivel => LandingConteudo.galeria.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LandingTituloSecao(
          sobrelinha: 'Galeria',
          titulo: 'Momentos da criançada',
          subtitulo: 'Só usamos fotos com autorização dos responsáveis.',
        ),
        _Grade(
          larguraMinima: 220,
          children: [
            for (final foto in LandingConteudo.galeria)
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.asset(
                    foto,
                    fit: BoxFit.cover,
                    semanticLabel: 'Foto de treino do Futebol da Criançada',
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ======================================================================
// Equipe
// ======================================================================

class LandingEquipeSection extends StatelessWidget {
  const LandingEquipeSection({super.key});

  static bool get visivel =>
      LandingConteudo.monitores.isNotEmpty ||
      LandingConteudo.temTexto(LandingConteudo.comoAjudar);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LandingTituloSecao(
          sobrelinha: 'Quem organiza',
          titulo: 'Monitores e famílias',
        ),
        if (LandingConteudo.monitores.isNotEmpty)
          _Grade(
            larguraMinima: 220,
            children: [
              for (final m in LandingConteudo.monitores)
                LandingCartao(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: LandingTokens.verdeLimao,
                        backgroundImage:
                            m.foto != null ? AssetImage(m.foto!) : null,
                        child: m.foto == null
                            ? Text(
                                m.nome.characters.first.toUpperCase(),
                                style: LandingTokens.display(
                                  fontSize: 22,
                                  color: LandingTokens.verdeEscuroHero,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.nome,
                              style: LandingTokens.display(
                                fontSize: 18,
                                color: LandingTokens.textoEscuro,
                              ),
                            ),
                            if (LandingConteudo.temTexto(m.turma))
                              Text(
                                'Turma ${m.turma}',
                                style: LandingTokens.body(
                                  fontSize: 14,
                                  color: LandingTokens.textoCardSec,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        if (LandingConteudo.temTexto(LandingConteudo.comoAjudar)) ...[
          if (LandingConteudo.monitores.isNotEmpty) const SizedBox(height: 16),
          LandingCartao(
            cor: LandingTokens.amareloBotao,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quer ajudar nos treinos?',
                  style: LandingTokens.display(
                    fontSize: 22,
                    color: LandingTokens.amareloTexto,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  LandingConteudo.comoAjudar!,
                  style: LandingTokens.body(
                    fontSize: 15.5,
                    height: 1.5,
                    color: LandingTokens.amareloTexto,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ======================================================================
// Depoimentos
// ======================================================================

class LandingDepoimentosSection extends StatelessWidget {
  const LandingDepoimentosSection({super.key});

  static bool get visivel => LandingConteudo.depoimentos.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LandingTituloSecao(
          sobrelinha: 'Depoimentos',
          titulo: 'O que as famílias dizem',
        ),
        _Grade(
          maxColunas: 3,
          larguraMinima: 300,
          children: [
            for (final d in LandingConteudo.depoimentos)
              LandingCartao(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.format_quote,
                      color: LandingTokens.numeroRateio,
                      size: 30,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      d.frase,
                      style: LandingTokens.body(
                        fontSize: 16,
                        height: 1.55,
                        color: LandingTokens.textoEscuro,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      d.autor,
                      style: LandingTokens.body(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: LandingTokens.textoCardSec,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ======================================================================
// Dúvidas frequentes
// ======================================================================

class LandingFaqSection extends StatelessWidget {
  const LandingFaqSection({super.key});

  @override
  Widget build(BuildContext context) {
    final perguntas = LandingConteudo.perguntasVisiveis;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LandingTituloSecao(
          sobrelinha: 'Dúvidas frequentes',
          titulo: 'Perguntas que os pais mais fazem',
        ),
        LandingCartao(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: Column(
              children: [
                for (var i = 0; i < perguntas.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                  ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    iconColor: LandingTokens.numeroRateio,
                    collapsedIconColor: LandingTokens.textoCardSec,
                    title: Text(
                      perguntas[i].pergunta,
                      style: LandingTokens.body(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: LandingTokens.textoEscuro,
                      ),
                    ),
                    children: [
                      Text(
                        perguntas[i].resposta!,
                        style: LandingTokens.body(
                          fontSize: 15,
                          height: 1.55,
                          color: LandingTokens.textoCardSec,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ======================================================================
// Contato e local
// ======================================================================

class LandingContatoSection extends StatelessWidget {
  const LandingContatoSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LandingTituloSecao(
          sobrelinha: 'Contato e local',
          titulo: 'Onde a gente se encontra',
        ),
        LandingCartao(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _LinhaInfo(
                icone: Icons.place,
                rotulo: 'Onde',
                valor:
                    '${LandingConteudo.local}, ${LandingConteudo.endereco}',
              ),
              if (LandingConteudo.temTexto(LandingConteudo.comoChegar))
                _LinhaInfo(
                  icone: Icons.directions_walk,
                  rotulo: 'Como chegar',
                  valor: LandingConteudo.comoChegar!,
                ),
              if (LandingConteudo.temTexto(LandingConteudo.whatsapp))
                _LinhaInfo(
                  icone: Icons.chat,
                  rotulo: 'WhatsApp',
                  valor: LandingConteudo.whatsapp!,
                ),
              if (LandingConteudo.temTexto(LandingConteudo.instagram))
                _LinhaInfo(
                  icone: Icons.camera_alt_outlined,
                  rotulo: 'Instagram',
                  valor: LandingConteudo.instagram!,
                ),
              if (LandingConteudo.temTexto(LandingConteudo.email))
                _LinhaInfo(
                  icone: Icons.mail_outline,
                  rotulo: 'E-mail',
                  valor: LandingConteudo.email!,
                ),
              if (!LandingConteudo.temContatoDireto)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Já é da escolinha? Os avisos chegam pelo grupo da sua turma.',
                    style: LandingTokens.body(
                      fontSize: 14.5,
                      color: LandingTokens.textoCardSec,
                    ),
                  ),
                ),
              if (LandingConteudo.temTexto(LandingConteudo.whatsapp)) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => WhatsAppService.abrirConversa(
                    telefone: LandingConteudo.whatsapp!,
                    mensagem:
                        'Olá! Vim pelo site do Futebol da Criançada e tenho uma dúvida.',
                  ),
                  icon: const Icon(Icons.chat),
                  label: const Text('Chamar no WhatsApp'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF187232),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ======================================================================
// Rodapé
// ======================================================================

class LandingRodape extends StatelessWidget {
  const LandingRodape({
    super.key,
    required this.onAreaResponsaveis,
    required this.onEntrarEquipe,
  });

  final VoidCallback onAreaResponsaveis;
  final VoidCallback onEntrarEquipe;

  @override
  Widget build(BuildContext context) {
    return LandingCartao(
      cor: LandingTokens.verdeEscuroHero,
      padding: const EdgeInsets.all(28),
      child: Wrap(
        spacing: 24,
        runSpacing: 16,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Futebol da Criançada',
                style: LandingTokens.display(
                  fontSize: 20,
                  color: LandingTokens.textoClaro,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                LandingConteudo.endereco,
                style: LandingTokens.body(
                  fontSize: 14,
                  color: LandingTokens.textoSuaveHero,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Feito com carinho para a criançada. '
                'Só usamos fotos com autorização dos responsáveis.',
                style: LandingTokens.body(
                  fontSize: 13,
                  color: LandingTokens.textoSuaveHero,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: onAreaResponsaveis,
                style: TextButton.styleFrom(
                  foregroundColor: LandingTokens.verdeLimao,
                ),
                child: const Text('Área dos Responsáveis'),
              ),
              TextButton(
                onPressed: onEntrarEquipe,
                style: TextButton.styleFrom(
                  foregroundColor: LandingTokens.textoClaro,
                ),
                child: const Text('Entrar — Equipe'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================================================================
// Evento em destaque (some sozinho depois da data)
// ======================================================================

class LandingEventoSection extends StatelessWidget {
  const LandingEventoSection({super.key, required this.evento});

  final EventoDestaque evento;

  static EventoDestaque? eventoVisivel(DateTime agora) {
    final e = LandingConteudo.evento;
    return e != null && e.visivelEm(agora) ? e : null;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 680;

    final texto = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: LandingTokens.amareloBotao,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'PRÓXIMO EVENTO',
            style: LandingTokens.body(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: LandingTokens.amareloTexto,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            evento.titulo,
            style: LandingTokens.display(
              fontSize: isMobile ? 28 : 36,
              height: 1.1,
              color: LandingTokens.textoClaro,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _LinhaEvento(
          icone: Icons.event,
          texto: evento.horario == null
              ? evento.dataTexto
              : '${evento.dataTexto} · ${evento.horario}',
        ),
        _LinhaEvento(icone: Icons.place, texto: evento.local),
        const SizedBox(height: 12),
        Text(
          evento.descricao,
          style: LandingTokens.body(
            fontSize: 16,
            height: 1.55,
            color: LandingTokens.textoSuaveHero,
          ),
        ),
        if (evento.itens.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final item in evento.itens)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.celebration,
                    size: 20,
                    color: LandingTokens.verdeLimao,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: LandingTokens.body(
                        fontSize: 15,
                        height: 1.45,
                        color: LandingTokens.textoClaro,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );

    final imagem = evento.imagem == null
        ? null
        : ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              evento.imagem!,
              fit: BoxFit.cover,
              semanticLabel: 'Cartaz da ${evento.titulo}',
            ),
          );

    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 32),
      decoration: BoxDecoration(
        color: LandingTokens.verdeEscuroHero,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: LandingTokens.amareloBotao, width: 2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (imagem == null) return texto;
          if (constraints.maxWidth < 760) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                texto,
                const SizedBox(height: 20),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: imagem,
                  ),
                ),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 6, child: texto),
              const SizedBox(width: 32),
              Expanded(flex: 4, child: imagem),
            ],
          );
        },
      ),
    );
  }
}

class _LinhaEvento extends StatelessWidget {
  const _LinhaEvento({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: LandingTokens.amareloBotao),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: LandingTokens.body(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: LandingTokens.textoClaro,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
