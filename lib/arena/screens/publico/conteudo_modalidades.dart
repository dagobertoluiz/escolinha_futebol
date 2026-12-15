import 'package:flutter/material.dart';

import '../../models/modalidade.dart';

/// Textos das páginas públicas de cada modalidade.
/// Para mudar um texto do site, edite aqui (é só texto, não mexe em lógica).
class Topico {
  const Topico(this.icone, this.titulo, this.texto);
  final IconData icone;
  final String titulo;
  final String texto;
}

class Pergunta {
  const Pergunta(this.pergunta, this.resposta);
  final String pergunta;
  final String resposta;
}

class ConteudoModalidade {
  const ConteudoModalidade({
    required this.modalidade,
    required this.rota,
    required this.etiqueta,
    required this.titulo,
    required this.subtitulo,
    required this.ilustracao,
    required this.chamadaCard,
    required this.beneficiosTitulo,
    required this.beneficios,
    required this.primeiraAula,
    required this.perguntas,
  });

  final Modalidade modalidade;
  final String rota;
  final String etiqueta;
  final String titulo;
  final String subtitulo;
  final String ilustracao;
  final String chamadaCard;
  final String beneficiosTitulo;
  final List<Topico> beneficios;
  final List<String> primeiraAula;
  final List<Pergunta> perguntas;

  static ConteudoModalidade de(Modalidade m) =>
      m == Modalidade.jiuJitsu ? jiuJitsu : funcional;

  static const jiuJitsu = ConteudoModalidade(
    modalidade: Modalidade.jiuJitsu,
    rota: '/jiu-jitsu',
    etiqueta: 'JIU-JITSU · KIDS E ADULTO',
    titulo: 'Jiu-Jitsu dentro do condomínio',
    subtitulo:
        'Defesa pessoal, disciplina e confiança, com turmas separadas para '
        'crianças e adultos e graduação acompanhada aula a aula.',
    ilustracao: 'assets/images/arena/jiu-jitsu.svg',
    chamadaCard: 'Defesa pessoal, disciplina e graduação por faixas.',
    beneficiosTitulo: 'O que o Jiu-Jitsu desenvolve',
    beneficios: [
      Topico(Icons.shield_outlined, 'Defesa pessoal',
          'Técnicas para sair de situações de risco usando alavanca, não força.'),
      Topico(Icons.handshake_outlined, 'Disciplina e respeito',
          'Cumprimentar, ouvir o professor e cuidar do colega de treino.'),
      Topico(Icons.psychology_outlined, 'Confiança e foco',
          'Resolver problemas sob pressão, com calma — no tatame e fora dele.'),
      Topico(Icons.favorite_border, 'Condicionamento',
          'Força, resistência e flexibilidade sem perceber que está malhando.'),
    ],
    primeiraAula: [
      'Venha com roupa de treino confortável, sem zíper nem botões.',
      'Traga uma garrafa de água.',
      'Unhas das mãos e dos pés cortadas (para não machucar o colega).',
      'Chegue 10 minutos antes para conhecer o professor e o espaço.',
      'O kimono não é exigido na aula experimental — combine com o professor depois.',
    ],
    perguntas: [
      Pergunta('Preciso ter experiência?',
          'Não. A maioria começa do zero. As turmas são preparadas para iniciantes e o professor adapta cada exercício.'),
      Pergunta('Com que idade a criança pode começar?',
          'Veja as turmas Kids na grade de horários abaixo — a idade de cada turma está indicada. Na dúvida, chame o professor.'),
      Pergunta('Jiu-Jitsu é perigoso?',
          'O treino é controlado: o colega sinaliza quando quer parar (“bater”) e o professor acompanha de perto. Segurança vem antes de tudo.'),
      Pergunta('Como funciona a graduação?',
          'Cada presença é registrada no sistema. Com tempo de treino e evolução técnica, o aluno recebe graus (listras) e depois a próxima faixa.'),
      Pergunta('Preciso morar no condomínio?',
          'As aulas acontecem na arena do condomínio. Para visitantes, fale com o professor sobre as regras de acesso.'),
    ],
  );

  static const funcional = ConteudoModalidade(
    modalidade: Modalidade.funcional,
    rota: '/funcional',
    etiqueta: 'TREINAMENTO FUNCIONAL',
    titulo: 'Funcional na arena do condomínio',
    subtitulo:
        'Treinos dinâmicos de força, condicionamento e mobilidade, adaptados ao '
        'seu nível — do iniciante a quem já treina.',
    ilustracao: 'assets/images/arena/funcional.svg',
    chamadaCard: 'Força, condicionamento e mobilidade no seu ritmo.',
    beneficiosTitulo: 'Para quem é o Funcional',
    beneficios: [
      Topico(Icons.directions_walk, 'Quem está começando',
          'Exercícios com o peso do corpo, aprendendo o movimento antes da carga.'),
      Topico(Icons.local_fire_department_outlined, 'Quem quer emagrecer',
          'Circuitos que aceleram o coração e gastam energia em pouco tempo.'),
      Topico(Icons.fitness_center, 'Quem quer força',
          'Exercícios com pesos e com o próprio corpo para ganhar força útil no dia a dia.'),
      Topico(Icons.accessibility_new, 'Quem quer mobilidade',
          'Menos dor nas costas e mais disposição para as tarefas da rotina.'),
    ],
    primeiraAula: [
      'Use roupa de treino e tênis confortável.',
      'Traga água e uma toalha pequena.',
      'Avise o professor sobre lesões, dores ou problemas de saúde.',
      'Chegue 10 minutos antes para uma conversa rápida sobre seu objetivo.',
    ],
    perguntas: [
      Pergunta('Nunca treinei. Vou conseguir acompanhar?',
          'Sim. Cada exercício tem versão mais fácil e mais difícil; você faz no seu ritmo.'),
      Pergunta('Qual a diferença para a academia?',
          'É em grupo, com o professor corrigindo de perto e treino diferente a cada aula. Ninguém fica sozinho em um aparelho.'),
      Pergunta('Quantas vezes por semana devo treinar?',
          'Para começar, 2 a 3 vezes por semana já trazem resultado. Veja os horários abaixo.'),
      Pergunta('Tenho alguma lesão. Posso fazer?',
          'Conte ao professor antes da aula. Em casos de problema de saúde, traga a liberação do seu médico.'),
    ],
  );

  /// Roteiro de uma aula de Funcional (aparece na página do Funcional).
  static const roteiroFuncional = [
    ('10 min', 'Aquecimento e mobilidade', 'Prepara articulações e eleva os batimentos.'),
    ('30 min', 'Circuito principal', 'Estações de força e condicionamento, com tempo e pausa.'),
    ('10 min', 'Core e finalização', 'Abdômen, lombar e um desafio curto para fechar.'),
    ('5 min', 'Alongamento', 'Volta à calma e conversa rápida sobre a próxima aula.'),
  ];

  /// Perguntas da página inicial (vale para as duas modalidades).
  static const perguntasGerais = [
    Pergunta('A aula experimental é mesmo gratuita?',
        'Sim. Deixe seu contato no formulário e o professor combina o melhor dia com você.'),
    Pergunta('Posso fazer as duas modalidades?',
        'Pode. O plano Combo junta Jiu-Jitsu e Funcional com valor especial.'),
    Pergunta('E se chover?',
        'A arena é coberta: a aula acontece com sol ou chuva.'),
    Pergunta('Como pago a mensalidade?',
        'Por Pix, dinheiro ou cartão. O professor envia o lembrete pelo WhatsApp perto do vencimento.'),
  ];
}
