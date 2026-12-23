import '../marca.dart';
import '../models/cronograma_mes.dart';

const List<CronogramaMes> kCronogramaAnualPadrao = [
  CronogramaMes(
    mes: 1,
    nomeMes: 'Janeiro',
    temaGerador: 'Férias e Integração',
    focoEducativo:
        'Dar boas-vindas às crianças (inclusive visitantes/primos) e quebrar o gelo.',
    dinamicaTitulo: 'Times Mistos',
    dinamicaDescricao:
        'Sorteio aleatório de equipes a cada 10 minutos para todos jogarem com todo mundo.',
  ),
  CronogramaMes(
    mes: 2,
    nomeMes: 'Fevereiro',
    temaGerador: 'Alegria e Respeito (Carnaval)',
    focoEducativo:
        'Brincar com entusiasmo, respeitando o espaço e os limites do colega.',
    dinamicaTitulo: 'Comemoração Criativa',
    dinamicaDescricao:
        'Após o gol, o time todo faz uma dancinha ou grito de guerra junto (proibido provocar o rival).',
  ),
  CronogramaMes(
    mes: 3,
    nomeMes: 'Março',
    temaGerador: 'Igualdade e Inclusão',
    focoEducativo:
        'Combate ao preconceito; meninos e meninas jogando em igualdade de condições.',
    dinamicaTitulo: 'Gol Dobrado',
    dinamicaDescricao:
        'Gols marcados por iniciantes ou após passe de todos do time valem 2 pontos.',
  ),
  CronogramaMes(
    mes: 4,
    nomeMes: 'Abril',
    temaGerador: 'Saúde e Autocuidado',
    focoEducativo:
        'Importância da hidratação no calor, alimentação saudável e uso de tênis.',
    dinamicaTitulo: 'Pit-Stop da Água',
    dinamicaDescricao:
        'Pausas cronometradas de hidratação onde as crianças dizem uma fruta que gostam.',
  ),
  CronogramaMes(
    mes: 5,
    nomeMes: 'Maio',
    temaGerador: 'Família e Gratidão',
    focoEducativo:
        'Valorizar pais, avós e cuidadores que apoiam e acompanham os treinos.',
    dinamicaTitulo: 'Jogo Pais & Filhos',
    dinamicaDescricao:
        'Um sábado especial com partida amistosa envolvendo os familiares.',
  ),
  CronogramaMes(
    mes: 6,
    nomeMes: 'Junho',
    temaGerador: Marca.wr ? 'Meio Ambiente' : 'Meio Ambiente (Flor do Ananin)',
    focoEducativo:
        Marca.wr
            ? 'Cuidado com a natureza, reciclagem e limpeza do espaço de treino.'
            : 'Cuidado com a natureza, reciclagem e limpeza das áreas verdes do condomínio.',
    dinamicaTitulo: 'Guardiões da Quadra',
    dinamicaDescricao:
        'Pontos extras na tabela para a equipe que recolher garrafas e organizar os materiais.',
  ),
  CronogramaMes(
    mes: 7,
    nomeMes: 'Julho',
    temaGerador: 'Autonomia e Liderança',
    focoEducativo:
        'Tomada de decisão, honestidade (Fair Play) e resolução pacífica de conflitos.',
    dinamicaTitulo: 'Jogo Sem Juiz',
    dinamicaDescricao:
        'As próprias crianças marcam faltas e decidem lances duvidosos no diálogo.',
  ),
  CronogramaMes(
    mes: 8,
    nomeMes: 'Agosto',
    temaGerador: 'Cultura e Folclore Paraense',
    focoEducativo: 'Valorização das brincadeiras tradicionais da nossa região.',
    dinamicaTitulo: 'Aquecimento Regional',
    dinamicaDescricao:
        'Incluir Pira-Pega, Pira-Esconde ou Bandeirinha com bola antes do futebol.',
  ),
  CronogramaMes(
    mes: 9,
    nomeMes: 'Setembro',
    temaGerador: 'Cidadania e Boa Vizinhança',
    focoEducativo:
        Marca.wr
            ? 'Respeito às regras da escola, aos vizinhos e aos funcionários.'
            : 'Respeito ao regimento do condomínio, horários de silêncio e funcionários.',
    dinamicaTitulo: 'Cartão Verde da Gentileza',
    dinamicaDescricao:
        Marca.wr
            ? 'Destaque para quem cumprimentar os funcionários e ajudar os colegas.'
            : 'Destaque para quem cumprimentar os funcionários e respeitar o silêncio nos corredores.',
  ),
  CronogramaMes(
    mes: 10,
    nomeMes: 'Outubro',
    temaGerador: 'Acolhimento e Solidariedade (Círio)',
    focoEducativo:
        'Empatia, ajuda mútua e espírito de união característicos do Círio de Nazaré.',
    dinamicaTitulo: 'Passe Solidário',
    dinamicaDescricao:
        'Ninguém pode fazer gol sem antes passar a bola para um colega melhor posicionado.',
  ),
  CronogramaMes(
    mes: 11,
    nomeMes: 'Novembro',
    temaGerador: 'Controle Emocional',
    focoEducativo:
        'Saber ganhar com humildade e lidar com a frustração da derrota sem culpar o colega.',
    dinamicaTitulo: 'Rodízio de Posições',
    dinamicaDescricao:
        'Todos passam pelo gol e pela defesa para sentir a responsabilidade de cada função.',
  ),
  CronogramaMes(
    mes: 12,
    nomeMes: 'Dezembro',
    temaGerador: 'Celebração e Conquistas',
    focoEducativo:
        'Retrospectiva do ano, valorização do esforço e confraternização de encerramento.',
    dinamicaTitulo: Marca.wr ? 'Festival WR' : 'Festival Flor do Ananin',
    dinamicaDescricao:
        'Torneio festivo sem eliminação, entrega de certificados e lanche coletivo.',
  ),
];
