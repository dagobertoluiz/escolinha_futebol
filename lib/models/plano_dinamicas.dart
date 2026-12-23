import 'dart:convert';

import '../marca.dart';

/// Uma dinâmica (atividade) do treino: o que fazer, por quanto tempo,
/// com qual material e o que o monitor deve observar.
class DinamicaTreino {
  final String nome;
  final String objetivo;
  final String comoFazer;
  final String tempo;
  final String material;
  final String paraObservar;

  const DinamicaTreino({
    required this.nome,
    this.objetivo = '',
    this.comoFazer = '',
    this.tempo = '',
    this.material = '',
    this.paraObservar = '',
  });

  Map<String, dynamic> toMap() => {
    'nome': nome,
    'objetivo': objetivo,
    'como_fazer': comoFazer,
    'tempo': tempo,
    'material': material,
    'para_observar': paraObservar,
  };

  factory DinamicaTreino.fromMap(Map<String, dynamic> map) => DinamicaTreino(
    nome: (map['nome'] as String?) ?? '',
    objetivo: (map['objetivo'] as String?) ?? '',
    comoFazer: (map['como_fazer'] as String?) ?? '',
    tempo: (map['tempo'] as String?) ?? '',
    material: (map['material'] as String?) ?? '',
    paraObservar: (map['para_observar'] as String?) ?? '',
  );
}

/// Uma linha da pauta do treino (Parte | Dinâmica | Tempo).
class ItemPauta {
  final String parte;
  final String dinamica;
  final String tempo;

  const ItemPauta({required this.parte, this.dinamica = '', this.tempo = ''});

  Map<String, dynamic> toMap() => {
    'parte': parte,
    'dinamica': dinamica,
    'tempo': tempo,
  };

  factory ItemPauta.fromMap(Map<String, dynamic> map) => ItemPauta(
    parte: (map['parte'] as String?) ?? '',
    dinamica: (map['dinamica'] as String?) ?? '',
    tempo: (map['tempo'] as String?) ?? '',
  );

  /// Converte "Parte | Dinâmica | Tempo" (uma por linha) em itens.
  static List<ItemPauta> deTexto(String texto) {
    return texto
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .map((l) {
          final partes = l.split('|').map((p) => p.trim()).toList();
          return ItemPauta(
            parte: partes.isNotEmpty ? partes[0] : '',
            dinamica: partes.length > 1 ? partes[1] : '',
            tempo: partes.length > 2 ? partes.sublist(2).join(' | ') : '',
          );
        })
        .toList();
  }

  static String paraTexto(List<ItemPauta> itens) =>
      itens.map((i) => '${i.parte} | ${i.dinamica} | ${i.tempo}').join('\n');
}

/// Ficha completa de "Dinâmicas de Treino": resumo do que foi feito,
/// como avaliar o aprendizado, dinâmicas dos próximos treinos, pauta e
/// regras de ouro.
class PlanoDinamicas {
  final String id;
  final String titulo;
  final String publicoFoco;
  final DateTime? dataTreino;
  final List<String> resumoFeito;
  final String avaliacaoIntro;
  final List<String> sinaisAprendizado;
  final String avaliacaoConclusao;
  final List<DinamicaTreino> dinamicas;
  final String pautaTitulo;
  final List<ItemPauta> pauta;
  final List<String> regrasOuro;
  final DateTime atualizadoEm;

  const PlanoDinamicas({
    required this.id,
    required this.titulo,
    this.publicoFoco = '',
    this.dataTreino,
    this.resumoFeito = const [],
    this.avaliacaoIntro = '',
    this.sinaisAprendizado = const [],
    this.avaliacaoConclusao = '',
    this.dinamicas = const [],
    this.pautaTitulo = '',
    this.pauta = const [],
    this.regrasOuro = const [],
    required this.atualizadoEm,
  });

  PlanoDinamicas copyWith({
    String? id,
    String? titulo,
    String? publicoFoco,
    DateTime? dataTreino,
    bool limparData = false,
    List<String>? resumoFeito,
    String? avaliacaoIntro,
    List<String>? sinaisAprendizado,
    String? avaliacaoConclusao,
    List<DinamicaTreino>? dinamicas,
    String? pautaTitulo,
    List<ItemPauta>? pauta,
    List<String>? regrasOuro,
    DateTime? atualizadoEm,
  }) {
    return PlanoDinamicas(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      publicoFoco: publicoFoco ?? this.publicoFoco,
      dataTreino: limparData ? null : (dataTreino ?? this.dataTreino),
      resumoFeito: resumoFeito ?? this.resumoFeito,
      avaliacaoIntro: avaliacaoIntro ?? this.avaliacaoIntro,
      sinaisAprendizado: sinaisAprendizado ?? this.sinaisAprendizado,
      avaliacaoConclusao: avaliacaoConclusao ?? this.avaliacaoConclusao,
      dinamicas: dinamicas ?? this.dinamicas,
      pautaTitulo: pautaTitulo ?? this.pautaTitulo,
      pauta: pauta ?? this.pauta,
      regrasOuro: regrasOuro ?? this.regrasOuro,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    );
  }

  /// Soma os minutos encontrados na coluna "Tempo" da pauta (ex.: "15 min").
  int get minutosPauta {
    var total = 0;
    for (final item in pauta) {
      final m = RegExp(r'(\d+)\s*min').firstMatch(item.tempo.toLowerCase());
      if (m != null) total += int.parse(m.group(1)!);
    }
    return total;
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'titulo': titulo,
    'publico_foco': publicoFoco,
    'data_treino': dataTreino?.toIso8601String(),
    'resumo_feito': resumoFeito,
    'avaliacao_intro': avaliacaoIntro,
    'sinais_aprendizado': sinaisAprendizado,
    'avaliacao_conclusao': avaliacaoConclusao,
    'dinamicas': dinamicas.map((d) => d.toMap()).toList(),
    'pauta_titulo': pautaTitulo,
    'pauta': pauta.map((p) => p.toMap()).toList(),
    'regras_ouro': regrasOuro,
    'atualizado_em': atualizadoEm.toIso8601String(),
  };

  static List<String> _lista(dynamic v) =>
      (v as List<dynamic>? ?? []).map((e) => '$e').toList();

  factory PlanoDinamicas.fromMap(Map<String, dynamic> map) => PlanoDinamicas(
    id: map['id'] as String,
    titulo: (map['titulo'] as String?) ?? '',
    publicoFoco: (map['publico_foco'] as String?) ?? '',
    dataTreino: DateTime.tryParse(map['data_treino'] as String? ?? ''),
    resumoFeito: _lista(map['resumo_feito']),
    avaliacaoIntro: (map['avaliacao_intro'] as String?) ?? '',
    sinaisAprendizado: _lista(map['sinais_aprendizado']),
    avaliacaoConclusao: (map['avaliacao_conclusao'] as String?) ?? '',
    dinamicas: (map['dinamicas'] as List<dynamic>? ?? [])
        .map((e) => DinamicaTreino.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList(),
    pautaTitulo: (map['pauta_titulo'] as String?) ?? '',
    pauta: (map['pauta'] as List<dynamic>? ?? [])
        .map((e) => ItemPauta.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList(),
    regrasOuro: _lista(map['regras_ouro']),
    atualizadoEm:
        DateTime.tryParse(map['atualizado_em'] as String? ?? '') ??
        DateTime.now(),
  );

  static String encodeLista(List<PlanoDinamicas> planos) =>
      jsonEncode(planos.map((p) => p.toMap()).toList());

  static List<PlanoDinamicas> decodeLista(String raw) =>
      (jsonDecode(raw) as List<dynamic>)
          .map(
            (e) => PlanoDinamicas.fromMap(Map<String, dynamic>.from(e as Map)),
          )
          .toList();

  /// Texto pronto para colar no WhatsApp do grupo dos monitores.
  String paraTextoCompartilhar() {
    final b = StringBuffer();
    b.writeln('*$titulo*');
    if (publicoFoco.isNotEmpty) b.writeln(publicoFoco);
    if (resumoFeito.isNotEmpty) {
      b.writeln('\n*O que foi feito hoje (resumo do treino)*');
      for (final r in resumoFeito) {
        b.writeln('• $r');
      }
    }
    if (avaliacaoIntro.isNotEmpty || sinaisAprendizado.isNotEmpty) {
      b.writeln('\n*Como saber se eles aprenderam*');
      if (avaliacaoIntro.isNotEmpty) b.writeln(avaliacaoIntro);
      for (final s in sinaisAprendizado) {
        b.writeln('• $s');
      }
      if (avaliacaoConclusao.isNotEmpty) b.writeln(avaliacaoConclusao);
    }
    if (dinamicas.isNotEmpty) {
      b.writeln('\n*Dinâmicas para os próximos treinos*');
      for (var i = 0; i < dinamicas.length; i++) {
        final d = dinamicas[i];
        b.writeln('\n*${i + 1}. ${d.nome}*');
        if (d.objetivo.isNotEmpty) b.writeln('Objetivo: ${d.objetivo}');
        if (d.comoFazer.isNotEmpty) b.writeln('Como fazer: ${d.comoFazer}');
        if (d.tempo.isNotEmpty) b.writeln('Tempo: ${d.tempo}');
        if (d.material.isNotEmpty) b.writeln('Material: ${d.material}');
        if (d.paraObservar.isNotEmpty) {
          b.writeln('Para observar: ${d.paraObservar}');
        }
      }
    }
    if (pauta.isNotEmpty) {
      b.writeln(
        '\n*${pautaTitulo.isEmpty ? 'Pauta do próximo treino' : pautaTitulo}*',
      );
      for (final p in pauta) {
        b.writeln('• ${p.parte} — ${p.dinamica} (${p.tempo})');
      }
    }
    if (regrasOuro.isNotEmpty) {
      b.writeln('\n*Regras de ouro*');
      for (final r in regrasOuro) {
        b.writeln('• $r');
      }
    }
    return b.toString().trim();
  }

  /// Ficha de exemplo (primeiro treino registrado da escolinha).
  factory PlanoDinamicas.exemplo() => PlanoDinamicas(
    id: 'din_exemplo_1',
    titulo: 'Dinâmicas de Treino — ${Marca.nome}',
    publicoFoco:
        'Crianças de 7 a 11 anos | Foco: diversão, passe e trabalho em equipe',
    resumoFeito: const [
      'Máximo 3 toques na bola e passar para um colega — aprender a soltar a bola rápido e olhar para o colega.',
      'Cones na quadra + parte física — condução, agilidade e movimento com a bola.',
      'Torneio livre, única regra: fazer gol — para ver se eles usaram, no jogo, o que treinaram antes.',
    ],
    avaliacaoIntro: 'Não é pelo placar. É vendo no jogo livre se eles:',
    sinaisAprendizado: const [
      'passam a bola sem segurar demais;',
      'olham para o colega antes de passar;',
      'se movimentam depois do passe, em vez de ficar parados;',
      'comemoram o gol do colega como se fosse deles.',
    ],
    avaliacaoConclusao:
        'Se isso aparecer no jogo livre, a dinâmica anterior funcionou.',
    dinamicas: const [
      DinamicaTreino(
        nome: 'Passe e Troca de Lugar',
        objetivo: 'passar rápido e se movimentar depois do passe.',
        comoFazer: 'em roda ou em duplas, no máximo 3 toques e passe. Quem passa, troca de lugar com quem recebeu. Ninguém fica parado.',
        tempo: '10 a 15 minutos.',
        material: '1 bola para cada grupo de 5 ou 6 crianças.',
        paraObservar: 'eles estão se mexendo depois de passar ou só assistem?',
      ),
      DinamicaTreino(
        nome: 'Gol Só Vale com 3 Passes Antes',
        objetivo: 'fazer eles usarem o passe no jogo, sem precisar mandar.',
        comoFazer: 'jogo normal, mas o gol só vale se o time tiver feito pelo menos 3 passes antes de chutar. Se fizer gol sem os 3 passes, não vale, mas ninguém é punido — a bola volta e o jogo continua.',
        tempo: '15 minutos.',
        material: '1 bola, coletes para separar os times.',
        paraObservar:
            'eles começam a pedir a bola e a contar os passes juntos?',
      ),
      DinamicaTreino(
        nome: 'Circuito dos Cones Malucos',
        objetivo: 'condução de bola, agilidade e parte física, brincando.',
        comoFazer: 'monte um circuito com cones: conduzir a bola em zigue-zague, parar a bola em cima de um cone, dar uma volta no cone e continuar, pular por cima de uma linha e chutar no gol no final. Cada criança faz o circuito e volta para a fila, sem cronômetro e sem disputa de quem é mais rápido.',
        tempo: '15 minutos.',
        material: '6 a 10 cones, 2 ou 3 bolas, 1 gol.',
        paraObservar:
            'eles conduzem a bola olhando para frente ou só olhando para o pé?',
      ),
      DinamicaTreino(
        nome: 'Dois Gols, Todo Mundo Ataca',
        objetivo: 'todo mundo participar do jogo, sem ninguém ficar só na defesa ou parado.',
        comoFazer: 'jogo em quadra com 2 gols pequenos de cada lado, ou 1 gol de cada lado e 2 bolas. Cada time ataca os 2 gols. Não tem goleiro fixo — o goleiro troca a cada gol ou a cada 2 minutos.',
        tempo: '15 minutos.',
        material: '2 bolas, 4 cones para marcar os gols, coletes.',
        paraObservar: 'todas as crianças tocam na bola ou sempre as mesmas dominam o jogo?',
      ),
      DinamicaTreino(
        nome: 'Treino do Aplauso',
        objetivo: 'fechar o treino celebrando o passe bonito, não só o gol.',
        comoFazer: 'nos últimos 5 minutos, todo passe que deixar um colega na cara do gol ganha aplauso de todo mundo, mesmo que a bola não entre. No final, cada criança fala um passe bonito que viu um colega fazer.',
        tempo: '5 minutos.',
        material: 'nenhum.',
        paraObservar:
            'eles passam a elogiar o colega em vez de só reclamar do erro?',
      ),
    ],
    pautaTitulo: 'Sugestão de pauta para o próximo treino (2 horas)',
    pauta: const [
      ItemPauta(
        parte: 'Aquecimento',
        dinamica: 'Passe e Troca de Lugar',
        tempo: '15 min',
      ),
      ItemPauta(
        parte: 'Parte física',
        dinamica: 'Circuito dos Cones Malucos',
        tempo: '15 min',
      ),
      ItemPauta(
        parte: 'Jogo',
        dinamica: 'Gol Só Vale com 3 Passes Antes',
        tempo: '20 min',
      ),
      ItemPauta(
        parte: 'Jogo livre',
        dinamica: 'Dois Gols, Todo Mundo Ataca',
        tempo: '20 min',
      ),
      ItemPauta(
        parte: 'Fechamento',
        dinamica: 'Treino do Aplauso',
        tempo: '10 min',
      ),
      ItemPauta(
        parte: 'Intervalo e água',
        dinamica: '—',
        tempo: 'resto do tempo',
      ),
    ],
    regrasOuro: const [
      'Ninguém fica de fora e ninguém é eliminado da brincadeira.',
      'Sem gritar erro: erro é parte do jogo, o colega ajuda.',
      'Todo mundo toca na bola várias vezes no treino.',
      'O gol é de todo o time, não de um só.',
      'Água sempre por perto e pausa quando alguém pedir.',
    ],
    atualizadoEm: DateTime(2026, 12, 7),
  );
}
