/// Textos e informações da página pública inicial, num lugar só.
///
/// Como preencher:
/// - Troque `null` pelo texto entre aspas, por exemplo:
///   `static const String? whatsapp = '(91) 90000-0000';`
/// - Tudo que estiver `null` ou com lista vazia fica ESCONDIDO no site.
///   Assim nada aparece com "a preencher" para os visitantes.
/// - As listas marcadas como "sugestão" só aparecem quando o interruptor
///   `mostrar...` correspondente for `true`. Revise o texto antes de ligar.
library;

/// Um horário fixo de treino de uma turma.
class HorarioTurma {
  const HorarioTurma({required this.turma, required this.idade, this.horario});

  final String turma;
  final String idade;

  /// Ex.: 'Sábados, 17h às 18h'. `null` esconde a linha.
  final String? horario;
}

/// Um monitor ou uma monitora da equipe.
class MonitorEquipe {
  const MonitorEquipe({required this.nome, this.turma, this.foto});

  final String nome;

  /// Ex.: 'Sub-7'.
  final String? turma;

  /// Caminho de uma imagem em `assets/images/`, ex.: 'assets/images/equipe/ana.jpg'.
  final String? foto;
}

/// Frase de uma família (sempre com autorização de quem falou).
class Depoimento {
  const Depoimento({required this.frase, required this.autor});

  final String frase;

  /// Ex.: 'Ana, mãe de atleta do Sub-7'.
  final String autor;
}

/// Pergunta e resposta da seção "Dúvidas frequentes".
class PerguntaFrequente {
  const PerguntaFrequente(this.pergunta, this.resposta);

  final String pergunta;

  /// `null` esconde a pergunta.
  final String? resposta;
}

/// Evento em destaque logo abaixo do topo (ex.: confraternização).
/// Some sozinho do site no dia seguinte à [data].
class EventoDestaque {
  const EventoDestaque({
    required this.titulo,
    required this.data,
    required this.dataTexto,
    required this.local,
    required this.descricao,
    this.itens = const [],
    this.horario,
    this.imagem,
  });

  final String titulo;

  /// Dia do evento (usado para esconder a seção depois que passar).
  final DateTime data;

  /// Ex.: 'Domingo, 20 de dezembro'.
  final String dataTexto;

  /// Ex.: '16h às 19h'. `null` esconde.
  final String? horario;
  final String local;
  final String descricao;
  final List<String> itens;

  /// Caminho de uma imagem em `assets/images/eventos/`.
  final String? imagem;

  /// Visível até o fim do dia do evento.
  bool visivelEm(DateTime agora) =>
      agora.isBefore(DateTime(data.year, data.month, data.day + 1));
}

class LandingConteudo {
  LandingConteudo._();

  // --------------------------------------------------- Evento em destaque
  /// Troque o conteúdo por `null` para não mostrar nenhum evento.
  static EventoDestaque? get evento => EventoDestaque(
    titulo: 'Confraternização de fim de ano',
    data: DateTime(2026, 12, 20),
    dataTexto: 'Domingo, 20 de dezembro',
    horario: null,
    local: 'Churrasqueira ao lado da quadra, Condomínio Flor do Ananin',
    descricao: 'Um momento de recreação para fechar o ano com a criançada e as '
        'famílias. O lanche é coletivo: cada família traz algo para dividir.',
    itens: const [
      'Torneio festivo sem eliminação',
      'Entrega de certificados',
      'Lanche coletivo: cada família contribui com alguma coisa',
    ],
    imagem: 'assets/images/eventos/confraternizacao-2026.jpg',
  );

  // ---------------------------------------------------------------- Local
  static const String local = 'Quadra Flor do Ananin';
  static const String endereco =
      'Condomínio Flor do Ananin, Ananindeua, PA';

  /// Ex.: 'Entrada pela portaria principal, quadra ao lado do salão.'
  static const String? comoChegar = null;

  // ------------------------------------------------------------- Números
  /// Ex.: 'Sábados'. Aparece na faixa de números abaixo do topo.
  static const String? diasDeTreino = null;

  /// Ex.: '45'. Aparece na faixa de números abaixo do topo.
  static const String? criancasParticipando = null;

  // --------------------------------------------------------------- Sobre
  static const String sobreTexto =
      'O Futebol da Criançada é a escolinha das crianças do Condomínio Flor '
      'do Ananin. A ideia é simples: jogar bola perto de casa, fazer amigos e '
      'se divertir. Ninguém ganha dinheiro com o projeto; as famílias dividem '
      'só o custo do uniforme e do material.';

  /// Desde quando existe e como começou, em 2 ou 3 frases.
  static const String? historia = null;

  // -------------------------------------------------------------- Treinos
  static const List<HorarioTurma> horarios = [
    HorarioTurma(turma: 'Sub-7', idade: 'até 7 anos', horario: null),
    HorarioTurma(turma: 'Sub-11', idade: '8 a 11 anos', horario: null),
    HorarioTurma(turma: 'Sub-14', idade: '12 a 14 anos', horario: null),
  ];

  /// O que acontece quando chove.
  static const String? emCasoDeChuva = null;

  // ------------------------------------------------------ Dia de treino
  /// Ligue quando revisar a lista "O que levar".
  static const bool mostrarOQueLevar = false;

  /// Sugestão para revisar.
  static const List<String> oQueLevar = [
    'Garrafinha de água com o nome da criança',
    'Roupa leve e tênis',
    'Boné e protetor solar, se o treino for ao sol',
    'Uniforme da escolinha, para quem já recebeu',
  ];

  /// Ligue quando revisar a lista "Nossos combinados".
  static const bool mostrarCombinados = false;

  /// Sugestão para revisar.
  static const List<String> combinados = [
    'Respeito com colegas, monitores e adversários',
    'Avise no grupo quando a criança não puder ir',
  ];

  // ------------------------------------------------------------ Inscrição
  /// Ex.: 'Crianças moradoras do Condomínio Flor do Ananin.'
  static const String? quemPodeParticipar = null;

  /// O que acontece depois da ficha. Ex.: 'A equipe confirma e adiciona
  /// você ao grupo da turma.' `null` esconde o 4º passo.
  static const String? depoisDaInscricao = null;

  // --------------------------------------------------------------- Rateio
  /// Ex.: 'R$ 60,00 por criança'.
  static const String? valorProximoPedido = null;

  /// Ex.: 'até 20/01'.
  static const String? prazoTamanho = null;

  /// Ex.: 'Pix para a tesouraria do grupo'.
  static const String? comoPagar = null;

  // -------------------------------------------------------------- Galeria
  /// Fotos em `assets/images/galeria/` (só com autorização dos responsáveis).
  /// Ex.: ['assets/images/galeria/treino1.jpg']. Lista vazia esconde a seção.
  /// Lembre de declarar a pasta no `pubspec.yaml`, em `flutter: assets:`.
  static const List<String> galeria = [];

  // --------------------------------------------------------------- Equipe
  /// Lista vazia esconde a seção.
  static const List<MonitorEquipe> monitores = [];

  /// Como um pai ou uma mãe pode se oferecer para ajudar.
  static const String? comoAjudar = null;

  // ---------------------------------------------------------- Depoimentos
  /// Lista vazia esconde a seção.
  static const List<Depoimento> depoimentos = [];

  // -------------------------------------------------------------- Contato
  /// Ex.: '(91) 90000-0000'. Mostra o botão "Chamar no WhatsApp".
  static const String? whatsapp = null;

  /// Ex.: '@futeboldacriancada'.
  static const String? instagram = null;
  static const String? email = null;

  // --------------------------------------------------- Dúvidas frequentes
  static const List<PerguntaFrequente> perguntas = [
    PerguntaFrequente(
      'Precisa pagar mensalidade?',
      'Não. A escolinha é sem mensalidade, sem venda e sem lucro. As famílias '
          'dividem só o custo do uniforme e do material.',
    ),
    PerguntaFrequente(
      'Quais idades podem participar?',
      'Crianças até 14 anos, em três turmas: Sub-7 (até 7 anos), Sub-11 '
          '(8 a 11) e Sub-14 (12 a 14).',
    ),
    PerguntaFrequente(
      'Como faço a inscrição?',
      'Crie sua conta na Área dos Responsáveis e preencha a ficha de '
          'inscrição e a autorização da criança.',
    ),
    PerguntaFrequente(
      'Quanto custa o uniforme?',
      'O custo é dividido igualmente entre os pais e o valor é confirmado '
          'antes de cada pedido.',
    ),
    PerguntaFrequente(
      'Vocês publicam fotos das crianças?',
      'Só usamos fotos com autorização dos responsáveis.',
    ),
    PerguntaFrequente('Quem não mora no condomínio pode participar?', null),
    PerguntaFrequente('Meu filho precisa já saber jogar?', null),
    PerguntaFrequente('O que acontece se chover?', emCasoDeChuva),
  ];

  // ------------------------------------------------- Regras de exibição
  static bool temTexto(String? valor) => valor != null && valor.trim().isNotEmpty;

  static List<HorarioTurma> get horariosPreenchidos =>
      horarios.where((h) => temTexto(h.horario)).toList();

  static List<PerguntaFrequente> get perguntasVisiveis =>
      perguntas.where((p) => temTexto(p.resposta)).toList();

  static bool get temContatoDireto =>
      temTexto(whatsapp) || temTexto(instagram) || temTexto(email);
}
