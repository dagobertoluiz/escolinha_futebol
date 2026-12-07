import '../models/plano_dinamicas.dart';

/// Treinos prontos que já vêm no app (aba Dinâmicas de Treino).
/// Sub-7: 4 treinos | Sub-11: 4 treinos. Cada um pensado para o treino de
/// sábado (17:00–19:00), com água e pausas incluídas.
///
/// Os ids começam com "modelo_": se o monitor editar um deles, a versão
/// editada é salva com o mesmo id e passa a valer no lugar do modelo.
final List<PlanoDinamicas> treinosModelo = [
  // ===================================================================
  // SUB-7 (até 7 anos) — brincadeira, muito toque na bola, regras simples
  // ===================================================================
  PlanoDinamicas(
    id: 'modelo_sub7_1',
    titulo: 'Sub-7 • Treino 1 — Cada Um com Sua Bola',
    publicoFoco: 'Sub-7 (até 7 anos) | Foco: condução e intimidade com a bola',
    avaliacaoIntro: 'No fim do treino, veja se a maioria das crianças:',
    sinaisAprendizado: const [
      'leva a bola com o pé sem pegar com a mão;',
      'consegue parar a bola quando o monitor apita;',
      'levanta a cabeça de vez em quando para não bater no colega.',
    ],
    avaliacaoConclusao:
        'Se a bola "obedece" um pouco mais que no começo, o treino funcionou.',
    dinamicas: const [
      DinamicaTreino(
        nome: 'Siga o Monitor',
        objetivo: 'aquecer e acostumar com a bola no pé.',
        comoFazer:
            'cada criança com uma bola. O monitor vai na frente e todos imitam: andar levando a bola, correr devagar, pisar na bola, sentar na bola, dar a volta nela.',
        tempo: '10 minutos.',
        material: '1 bola por criança (ou 1 para cada 2).',
        paraObservar: 'alguém está com medo da bola? Chame para perto.',
      ),
      DinamicaTreino(
        nome: 'Semáforo',
        objetivo: 'conduzir e parar a bola com controle.',
        comoFazer:
            'todos conduzem pela quadra. Verde = conduz andando; amarelo = conduz bem devagar; vermelho = pisa na bola e para. O monitor fala as cores (ou mostra cones coloridos).',
        tempo: '10 minutos.',
        material: '1 bola por criança, 3 cones coloridos.',
        paraObservar: 'eles param a bola com a sola do pé?',
      ),
      DinamicaTreino(
        nome: 'Pega-Rabo com Bola',
        objetivo: 'conduzir olhando para frente, brincando.',
        comoFazer:
            'cada criança prende um colete na cintura ("rabo") e conduz a bola. Tenta pegar o rabo dos colegas sem largar a própria bola. Quem perde o rabo pega de volta e continua — ninguém sai.',
        tempo: '10 minutos.',
        material: '1 bola e 1 colete por criança.',
        paraObservar: 'eles começam a olhar para os colegas e não só para a bola?',
      ),
      DinamicaTreino(
        nome: 'Jogo dos Mini-Gols',
        objetivo: 'usar a condução no jogo.',
        comoFazer:
            'jogo 3x3 ou 4x4 com 4 golzinhos de cone (2 de cada lado). Vale gol conduzindo a bola por dentro do golzinho. Sem goleiro.',
        tempo: '20 minutos (com pausa para água no meio).',
        material: '8 cones, 1 bola por jogo, coletes.',
        paraObservar: 'todas as crianças tocam na bola?',
      ),
    ],
    pautaTitulo: 'Pauta do treino (2 horas, Sub-7)',
    pauta: const [
      ItemPauta(parte: 'Chegada e roda', dinamica: 'Combinados do dia', tempo: '10 min'),
      ItemPauta(parte: 'Aquecimento', dinamica: 'Siga o Monitor', tempo: '10 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Semáforo', tempo: '10 min'),
      ItemPauta(parte: 'Água', dinamica: '—', tempo: '5 min'),
      ItemPauta(parte: 'Brincadeira', dinamica: 'Pega-Rabo com Bola', tempo: '10 min'),
      ItemPauta(parte: 'Jogo', dinamica: 'Jogo dos Mini-Gols', tempo: '20 min'),
      ItemPauta(parte: 'Lanche e água', dinamica: '—', tempo: '15 min'),
      ItemPauta(parte: 'Jogo livre', dinamica: 'Jogo livre com 2 bolas', tempo: '25 min'),
      ItemPauta(parte: 'Fechamento', dinamica: 'Roda: do que mais gostou?', tempo: '5 min'),
    ],
    regrasOuro: _regrasSub7,
    atualizadoEm: DateTime(2026, 12, 7),
  ),
  PlanoDinamicas(
    id: 'modelo_sub7_2',
    titulo: 'Sub-7 • Treino 2 — Hora do Chute',
    publicoFoco: 'Sub-7 (até 7 anos) | Foco: chute e comemoração do gol',
    avaliacaoIntro: 'No fim do treino, veja se a maioria das crianças:',
    sinaisAprendizado: const [
      'chuta com o peito do pé ou a parte de dentro, e não só de bico;',
      'olha para o gol antes de chutar;',
      'comemora o gol do colega.',
    ],
    avaliacaoConclusao: 'Errar o chute faz parte: vale a tentativa.',
    dinamicas: const [
      DinamicaTreino(
        nome: 'Derruba Cone',
        objetivo: 'mirar e chutar com a parte certa do pé.',
        comoFazer:
            'cones em pé numa linha. As crianças, a uns 4 passos, chutam para derrubar. Cada cone derrubado, a criança mesma levanta e volta para a fila.',
        tempo: '10 minutos.',
        material: '6 a 10 cones, 4 bolas.',
        paraObservar: 'o pé de apoio fica do lado da bola?',
      ),
      DinamicaTreino(
        nome: 'Conduz e Chuta',
        objetivo: 'juntar condução + chute ao gol.',
        comoFazer:
            'em fila, a criança conduz até um cone e chuta no gol. Pega a própria bola e volta pela lateral. Troca o goleiro a cada 5 chutes (o monitor pode ser o primeiro).',
        tempo: '15 minutos.',
        material: '1 gol, 2 cones, 1 bola por criança da fila.',
        paraObservar: 'eles param ou diminuem antes de chutar?',
      ),
      DinamicaTreino(
        nome: 'Comemoração Criativa',
        objetivo: 'celebrar e valorizar o gol de todo mundo.',
        comoFazer:
            'em jogo 4x4, cada gol tem que ser comemorado com uma comemoração inventada pelo time (aviãozinho, abraço coletivo, dancinha). O time escolhe antes do jogo.',
        tempo: '20 minutos.',
        material: '2 gols pequenos, 1 bola, coletes.',
        paraObservar: 'o time comemora junto ou só quem fez o gol?',
      ),
    ],
    pautaTitulo: 'Pauta do treino (2 horas, Sub-7)',
    pauta: const [
      ItemPauta(parte: 'Chegada e roda', dinamica: 'Combinados do dia', tempo: '10 min'),
      ItemPauta(parte: 'Aquecimento', dinamica: 'Semáforo (revisão)', tempo: '10 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Derruba Cone', tempo: '10 min'),
      ItemPauta(parte: 'Água', dinamica: '—', tempo: '5 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Conduz e Chuta', tempo: '15 min'),
      ItemPauta(parte: 'Jogo', dinamica: 'Comemoração Criativa', tempo: '20 min'),
      ItemPauta(parte: 'Lanche e água', dinamica: '—', tempo: '15 min'),
      ItemPauta(parte: 'Jogo livre', dinamica: 'Jogo livre', tempo: '25 min'),
      ItemPauta(parte: 'Fechamento', dinamica: 'Roda: qual gol foi mais bonito?', tempo: '10 min'),
    ],
    regrasOuro: _regrasSub7,
    atualizadoEm: DateTime(2026, 12, 7),
  ),
  PlanoDinamicas(
    id: 'modelo_sub7_3',
    titulo: 'Sub-7 • Treino 3 — Passa para o Amigo',
    publicoFoco: 'Sub-7 (até 7 anos) | Foco: primeiro passe e jogar junto',
    avaliacaoIntro: 'No fim do treino, veja se a maioria das crianças:',
    sinaisAprendizado: const [
      'passa a bola com a parte de dentro do pé;',
      'chama o colega pelo nome antes de passar;',
      'passa pelo menos uma vez no jogo, sem ser mandada.',
    ],
    avaliacaoConclusao:
        'Nessa idade é normal todos correrem atrás da bola: o passe aparece aos poucos.',
    dinamicas: const [
      DinamicaTreino(
        nome: 'Passe do Nome',
        objetivo: 'olhar e chamar o colega antes do passe.',
        comoFazer:
            'em roda de 5 ou 6. Quem está com a bola fala o nome de um colega e passa para ele. Depois de todos receberem, tenta fazer mais rápido.',
        tempo: '10 minutos.',
        material: '1 bola por roda.',
        paraObservar: 'eles param a bola antes de passar?',
      ),
      DinamicaTreino(
        nome: 'Túnel dos Cones',
        objetivo: 'precisão no passe curto.',
        comoFazer:
            'em duplas, frente a frente, com 2 cones no meio formando um "túnel". Passa a bola pelo túnel para o colega. Acertou 5 vezes? Dá um passo para trás.',
        tempo: '10 minutos.',
        material: '2 cones e 1 bola por dupla.',
        paraObservar: 'usam a parte de dentro do pé?',
      ),
      DinamicaTreino(
        nome: 'Gol Só Depois de 1 Passe',
        objetivo: 'usar o passe no jogo.',
        comoFazer:
            'jogo 4x4: o gol só vale se o time tiver dado pelo menos 1 passe antes. Se fizer sem passe, ninguém é punido: a bola volta e o jogo segue.',
        tempo: '20 minutos.',
        material: '2 gols pequenos, 1 bola, coletes.',
        paraObservar: 'eles começam a procurar o colega?',
      ),
    ],
    pautaTitulo: 'Pauta do treino (2 horas, Sub-7)',
    pauta: const [
      ItemPauta(parte: 'Chegada e roda', dinamica: 'Combinados do dia', tempo: '10 min'),
      ItemPauta(parte: 'Aquecimento', dinamica: 'Pega-Rabo com Bola', tempo: '10 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Passe do Nome', tempo: '10 min'),
      ItemPauta(parte: 'Água', dinamica: '—', tempo: '5 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Túnel dos Cones', tempo: '10 min'),
      ItemPauta(parte: 'Jogo', dinamica: 'Gol Só Depois de 1 Passe', tempo: '20 min'),
      ItemPauta(parte: 'Lanche e água', dinamica: '—', tempo: '15 min'),
      ItemPauta(parte: 'Jogo livre', dinamica: 'Jogo livre', tempo: '30 min'),
      ItemPauta(parte: 'Fechamento', dinamica: 'Roda: quem te deu um passe hoje?', tempo: '10 min'),
    ],
    regrasOuro: _regrasSub7,
    atualizadoEm: DateTime(2026, 12, 7),
  ),
  PlanoDinamicas(
    id: 'modelo_sub7_4',
    titulo: 'Sub-7 • Treino 4 — Festival de Brincadeiras',
    publicoFoco: 'Sub-7 (até 7 anos) | Foco: revisar tudo brincando (fim do mês)',
    avaliacaoIntro: 'Use este treino para comparar com o Treino 1. Veja se:',
    sinaisAprendizado: const [
      'conduzem a bola com mais controle;',
      'chutam ao gol com mais confiança;',
      'aparece pelo menos um passe por jogo;',
      'ninguém chora ou desiste quando erra.',
    ],
    avaliacaoConclusao:
        'Anote quem ainda tem medo da bola para dar mais atenção no próximo mês.',
    dinamicas: const [
      DinamicaTreino(
        nome: 'Estações (circuito)',
        objetivo: 'revisar condução, chute e passe.',
        comoFazer:
            '3 estações com 1 monitor em cada: (1) zigue-zague nos cones, (2) Derruba Cone, (3) Túnel dos Cones. Grupos trocam de estação a cada 7 minutos.',
        tempo: '21 minutos.',
        material: '12 cones, 6 bolas.',
        paraObservar: 'qual estação está mais difícil para o grupo?',
      ),
      DinamicaTreino(
        nome: 'Bola no Balde (Caça ao Tesouro)',
        objetivo: 'condução com objetivo e trabalho em time.',
        comoFazer:
            'bolas espalhadas no meio da quadra. Dois times buscam as bolas conduzindo e levam até a sua "casa" (quadrado de cones). Quando acabar, conta junto e recomeça.',
        tempo: '10 minutos.',
        material: 'todas as bolas, 8 cones.',
        paraObservar: 'eles conduzem ou pegam a bola com a mão?',
      ),
      DinamicaTreino(
        nome: 'Jogo Pais & Filhos (opcional)',
        objetivo: 'integrar as famílias.',
        comoFazer:
            'se houver pais presentes, jogo de 10 minutos em que os adultos só podem tocar com o pé ruim e não podem fazer gol.',
        tempo: '10 minutos.',
        material: '1 bola, 2 gols.',
        paraObservar: 'clima de festa, sem disputa.',
      ),
    ],
    pautaTitulo: 'Pauta do treino (2 horas, Sub-7)',
    pauta: const [
      ItemPauta(parte: 'Chegada e roda', dinamica: 'Combinados do dia', tempo: '10 min'),
      ItemPauta(parte: 'Aquecimento', dinamica: 'Siga o Monitor', tempo: '10 min'),
      ItemPauta(parte: 'Circuito', dinamica: 'Estações (circuito)', tempo: '21 min'),
      ItemPauta(parte: 'Água', dinamica: '—', tempo: '5 min'),
      ItemPauta(parte: 'Brincadeira', dinamica: 'Bola no Balde (Caça ao Tesouro)', tempo: '10 min'),
      ItemPauta(parte: 'Lanche e água', dinamica: '—', tempo: '15 min'),
      ItemPauta(parte: 'Jogo', dinamica: 'Jogo dos Mini-Gols', tempo: '20 min'),
      ItemPauta(parte: 'Integração', dinamica: 'Jogo Pais & Filhos (opcional)', tempo: '10 min'),
      ItemPauta(parte: 'Fechamento', dinamica: 'Roda + aplauso para todos', tempo: '10 min'),
    ],
    regrasOuro: _regrasSub7,
    atualizadoEm: DateTime(2026, 12, 7),
  ),

  // ===================================================================
  // SUB-11 (8 a 11 anos) — técnica + decisão no jogo + trabalho em equipe
  // ===================================================================
  PlanoDinamicas(
    id: 'modelo_sub11_1',
    titulo: 'Sub-11 • Treino 1 — Passou, Se Mexeu',
    publicoFoco: 'Sub-11 (8 a 11 anos) | Foco: passe e movimentação',
    avaliacaoIntro: 'No jogo do fim do treino, veja se eles:',
    sinaisAprendizado: const [
      'passam com 1 ou 2 toques, sem prender a bola;',
      'saem do lugar depois de passar;',
      'pedem a bola falando ou com o braço.',
    ],
    avaliacaoConclusao: 'Se o time troca mais passes que no começo, o treino funcionou.',
    dinamicas: const [
      DinamicaTreino(
        nome: 'Quadrado do Passe',
        objetivo: 'passe e recepção orientada.',
        comoFazer:
            'quadrado de 4 cones (8 passos de lado), 1 criança em cada cone e 1 sobrando. Passa e corre para o cone para onde passou. Depois: só 2 toques; depois: 1 toque.',
        tempo: '15 minutos.',
        material: '4 cones e 1 bola por grupo de 5.',
        paraObservar: 'recebem a bola já virando para o próximo colega?',
      ),
      DinamicaTreino(
        nome: 'Bobinho 4x1',
        objetivo: 'passar sob pressão e se oferecer para receber.',
        comoFazer:
            '4 tocam a bola dentro de um quadrado e 1 tenta roubar. Quem errou o passe vira o bobinho. 10 passes seguidos = ponto para o grupo.',
        tempo: '15 minutos.',
        material: '4 cones e 1 bola por grupo.',
        paraObservar: 'eles abrem espaço para receber ou se escondem atrás do bobinho?',
      ),
      DinamicaTreino(
        nome: 'Gol Só Vale com 3 Passes',
        objetivo: 'levar o passe para o jogo.',
        comoFazer:
            'jogo 5x5: o gol só vale se o time fizer 3 passes antes de chutar. Gol depois de 5 passes vale 2.',
        tempo: '20 minutos.',
        material: '2 gols, 1 bola, coletes.',
        paraObservar: 'o time conta os passes junto?',
      ),
    ],
    pautaTitulo: 'Pauta do treino (2 horas, Sub-11)',
    pauta: const [
      ItemPauta(parte: 'Chegada e roda', dinamica: 'Objetivo do dia', tempo: '5 min'),
      ItemPauta(parte: 'Aquecimento', dinamica: 'Pega-pega com bola + alongamento ativo', tempo: '10 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Quadrado do Passe', tempo: '15 min'),
      ItemPauta(parte: 'Água', dinamica: '—', tempo: '5 min'),
      ItemPauta(parte: 'Jogo reduzido', dinamica: 'Bobinho 4x1', tempo: '15 min'),
      ItemPauta(parte: 'Jogo', dinamica: 'Gol Só Vale com 3 Passes', tempo: '20 min'),
      ItemPauta(parte: 'Lanche e água', dinamica: '—', tempo: '15 min'),
      ItemPauta(parte: 'Jogo livre', dinamica: 'Jogo livre (só lembrar: passou, se mexeu)', tempo: '25 min'),
      ItemPauta(parte: 'Fechamento', dinamica: 'Roda: qual foi a melhor jogada do time?', tempo: '10 min'),
    ],
    regrasOuro: _regrasSub11,
    atualizadoEm: DateTime(2026, 12, 7),
  ),
  PlanoDinamicas(
    id: 'modelo_sub11_2',
    titulo: 'Sub-11 • Treino 2 — Drible e Coragem no 1x1',
    publicoFoco: 'Sub-11 (8 a 11 anos) | Foco: drible, finta e proteção da bola',
    avaliacaoIntro: 'No jogo do fim do treino, veja se eles:',
    sinaisAprendizado: const [
      'tentam o drible quando têm espaço na frente;',
      'protegem a bola com o corpo quando o marcador chega;',
      'sabem a hora de driblar e a hora de passar.',
    ],
    avaliacaoConclusao:
        'Elogie a tentativa de drible, mesmo quando perde a bola.',
    dinamicas: const [
      DinamicaTreino(
        nome: 'Espelho com Bola',
        objetivo: 'aprender 2 fintas simples (corpo e sola).',
        comoFazer:
            'o monitor mostra a finta de corpo e a puxada de sola. Em duplas, um faz e o outro imita. Troca a cada minuto.',
        tempo: '10 minutos.',
        material: '1 bola por criança.',
        paraObservar: 'fazem a finta devagar e bem feita antes de acelerar?',
      ),
      DinamicaTreino(
        nome: '1x1 para a Linha',
        objetivo: 'driblar o marcador e conduzir até a linha.',
        comoFazer:
            'duas filas frente a frente. O monitor passa para o atacante, e o defensor sai da outra fila. Ponto se o atacante parar a bola em cima da linha do fundo. Depois trocam de fila.',
        tempo: '15 minutos.',
        material: '4 cones, 4 bolas.',
        paraObservar: 'o atacante vai para cima ou recua?',
      ),
      DinamicaTreino(
        nome: 'Proteja o Tesouro',
        objetivo: 'proteger a bola com o corpo.',
        comoFazer:
            'dentro de um quadrado, cada um com bola, tenta chutar a bola dos outros para fora sem perder a sua. Quem perde faz uma tarefa rápida fora (5 embaixadinhas ou 5 toques na sola) e volta.',
        tempo: '10 minutos.',
        material: '1 bola por criança, 4 cones.',
        paraObservar: 'colocam o corpo entre o adversário e a bola?',
      ),
      DinamicaTreino(
        nome: 'Jogo do Drible Vale Ponto',
        objetivo: 'usar o drible no jogo.',
        comoFazer:
            'jogo 4x4: gol vale 1 ponto e drible limpo (passar pelo marcador com a bola) também vale 1 ponto. O monitor conta em voz alta.',
        tempo: '20 minutos.',
        material: '2 gols, 1 bola, coletes.',
        paraObservar: 'eles driblam e depois passam, ou só driblam?',
      ),
    ],
    pautaTitulo: 'Pauta do treino (2 horas, Sub-11)',
    pauta: const [
      ItemPauta(parte: 'Chegada e roda', dinamica: 'Objetivo do dia', tempo: '5 min'),
      ItemPauta(parte: 'Aquecimento', dinamica: 'Condução livre + alongamento ativo', tempo: '10 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Espelho com Bola', tempo: '10 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Proteja o Tesouro', tempo: '10 min'),
      ItemPauta(parte: 'Água', dinamica: '—', tempo: '5 min'),
      ItemPauta(parte: 'Duelo', dinamica: '1x1 para a Linha', tempo: '15 min'),
      ItemPauta(parte: 'Lanche e água', dinamica: '—', tempo: '15 min'),
      ItemPauta(parte: 'Jogo', dinamica: 'Jogo do Drible Vale Ponto', tempo: '20 min'),
      ItemPauta(parte: 'Jogo livre', dinamica: 'Jogo livre', tempo: '20 min'),
      ItemPauta(parte: 'Fechamento', dinamica: 'Roda: quem teve coragem hoje?', tempo: '10 min'),
    ],
    regrasOuro: _regrasSub11,
    atualizadoEm: DateTime(2026, 12, 7),
  ),
  PlanoDinamicas(
    id: 'modelo_sub11_3',
    titulo: 'Sub-11 • Treino 3 — Finalização',
    publicoFoco: 'Sub-11 (8 a 11 anos) | Foco: chute colocado e decisão na frente do gol',
    avaliacaoIntro: 'No jogo do fim do treino, veja se eles:',
    sinaisAprendizado: const [
      'olham o goleiro antes de chutar;',
      'chutam no canto em vez de chutar no meio com força;',
      'aproveitam o rebote em vez de ficar parados.',
    ],
    avaliacaoConclusao: 'Conte quantos chutes foram no gol (não só os gols).',
    dinamicas: const [
      DinamicaTreino(
        nome: 'Tiro ao Alvo nos Cantos',
        objetivo: 'chute colocado com a parte de dentro do pé.',
        comoFazer:
            'coloque 2 cones dentro do gol, perto das traves. Chute de fora da área: acertar entre o cone e a trave vale 2, no gol vale 1.',
        tempo: '15 minutos.',
        material: '2 cones, 1 gol, 6 bolas.',
        paraObservar: 'o corpo está por cima da bola na hora do chute?',
      ),
      DinamicaTreino(
        nome: 'Tabela e Chute',
        objetivo: 'combinar passe e finalização.',
        comoFazer:
            'a criança passa para o monitor (ou colega) parado perto da área, recebe de volta e chuta de primeira ou com 1 domínio. Depois troca de função.',
        tempo: '15 minutos.',
        material: '1 gol, 6 bolas, 2 cones.',
        paraObservar: 'eles atacam a bola ou esperam ela chegar?',
      ),
      DinamicaTreino(
        nome: '2x1 na Frente do Gol',
        objetivo: 'decidir entre chutar e passar.',
        comoFazer:
            '2 atacantes contra 1 defensor + goleiro. Se o defensor fechar o chute, passa para o colega livre. Gol de passe vale 2.',
        tempo: '15 minutos.',
        material: '1 gol, 4 bolas, coletes.',
        paraObservar: 'quem está com a bola olha para o colega livre?',
      ),
    ],
    pautaTitulo: 'Pauta do treino (2 horas, Sub-11)',
    pauta: const [
      ItemPauta(parte: 'Chegada e roda', dinamica: 'Objetivo do dia', tempo: '5 min'),
      ItemPauta(parte: 'Aquecimento', dinamica: 'Quadrado do Passe (revisão)', tempo: '10 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Tiro ao Alvo nos Cantos', tempo: '15 min'),
      ItemPauta(parte: 'Água', dinamica: '—', tempo: '5 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Tabela e Chute', tempo: '15 min'),
      ItemPauta(parte: 'Jogo reduzido', dinamica: '2x1 na Frente do Gol', tempo: '15 min'),
      ItemPauta(parte: 'Lanche e água', dinamica: '—', tempo: '15 min'),
      ItemPauta(parte: 'Jogo', dinamica: 'Jogo livre: gol de fora da área vale 2', tempo: '30 min'),
      ItemPauta(parte: 'Fechamento', dinamica: 'Roda: qual foi o gol mais bonito?', tempo: '10 min'),
    ],
    regrasOuro: _regrasSub11,
    atualizadoEm: DateTime(2026, 12, 7),
  ),
  PlanoDinamicas(
    id: 'modelo_sub11_4',
    titulo: 'Sub-11 • Treino 4 — Todo Mundo Defende, Todo Mundo Ataca',
    publicoFoco: 'Sub-11 (8 a 11 anos) | Foco: marcação, recuperar a bola e contra-ataque',
    avaliacaoIntro: 'No jogo do fim do treino, veja se eles:',
    sinaisAprendizado: const [
      'voltam para ajudar quando o time perde a bola;',
      'marcam de lado, sem dar carrinho nem empurrar;',
      'saem rápido no contra-ataque quando recuperam a bola.',
    ],
    avaliacaoConclusao:
        'Elogie quem recuperou a bola tanto quanto quem fez o gol.',
    dinamicas: const [
      DinamicaTreino(
        nome: 'Sombra',
        objetivo: 'posição de marcação (de lado, joelhos dobrados).',
        comoFazer:
            'em duplas: um conduz devagar e o outro acompanha de lado, sem roubar a bola, só "fazendo sombra". Troca a cada minuto. Depois, o marcador pode tentar roubar.',
        tempo: '10 minutos.',
        material: '1 bola por dupla.',
        paraObservar: 'o marcador fica de lado ou de frente e parado?',
      ),
      DinamicaTreino(
        nome: '3x2 com Volta',
        objetivo: 'defender em menor número e fazer a transição.',
        comoFazer:
            '3 atacam contra 2 defensores. Se os defensores roubarem, atacam um golzinho de cone do outro lado (contra-ataque). Depois trocam as funções.',
        tempo: '15 minutos.',
        material: '1 gol, 2 cones, 4 bolas, coletes.',
        paraObservar: 'os defensores conversam entre si?',
      ),
      DinamicaTreino(
        nome: 'Roubou, Vale Dobrado',
        objetivo: 'valorizar a recuperação da bola no jogo.',
        comoFazer:
            'jogo 5x5: gol feito até 10 segundos depois de roubar a bola vale 2. O monitor conta em voz alta.',
        tempo: '20 minutos.',
        material: '2 gols, 1 bola, coletes.',
        paraObservar: 'todo o time volta para marcar ou só os de trás?',
      ),
      DinamicaTreino(
        nome: 'Guardiões da Quadra',
        objetivo: 'responsabilidade e espírito de equipe.',
        comoFazer:
            'no fim, cada criança é responsável por recolher um tipo de material (cones, bolas, coletes) e o time escolhe um "guardião do dia", quem mais ajudou o colega.',
        tempo: '5 minutos.',
        material: 'todo o material do treino.',
        paraObservar: 'eles ajudam sem precisar mandar?',
      ),
    ],
    pautaTitulo: 'Pauta do treino (2 horas, Sub-11)',
    pauta: const [
      ItemPauta(parte: 'Chegada e roda', dinamica: 'Objetivo do dia', tempo: '5 min'),
      ItemPauta(parte: 'Aquecimento', dinamica: 'Bobinho 4x1', tempo: '10 min'),
      ItemPauta(parte: 'Técnica', dinamica: 'Sombra', tempo: '10 min'),
      ItemPauta(parte: 'Água', dinamica: '—', tempo: '5 min'),
      ItemPauta(parte: 'Jogo reduzido', dinamica: '3x2 com Volta', tempo: '15 min'),
      ItemPauta(parte: 'Jogo', dinamica: 'Roubou, Vale Dobrado', tempo: '20 min'),
      ItemPauta(parte: 'Lanche e água', dinamica: '—', tempo: '15 min'),
      ItemPauta(parte: 'Jogo livre', dinamica: 'Jogo livre', tempo: '25 min'),
      ItemPauta(parte: 'Fechamento', dinamica: 'Guardiões da Quadra', tempo: '15 min'),
    ],
    regrasOuro: _regrasSub11,
    atualizadoEm: DateTime(2026, 12, 7),
  ),
];

const List<String> _regrasSub7 = [
  'Uma bola para cada criança sempre que der: quanto mais toques, melhor.',
  'Explicação curta (1 minuto) e mostrar fazendo, não só falando.',
  'Ninguém fica de fora e ninguém é eliminado.',
  'Água a cada 15–20 minutos, e sempre que alguém pedir.',
  'Elogie o esforço, não só o acerto.',
];

const List<String> _regrasSub11 = [
  'Ninguém fica de fora: todos jogam o mesmo tempo.',
  'Sem gritar o erro do colega: quem erra tenta de novo.',
  'Faça perguntas em vez de dar só ordens ("onde estava o colega livre?").',
  'Água a cada 20 minutos e pausa quando alguém pedir.',
  'O gol é do time; a roubada de bola também.',
];
