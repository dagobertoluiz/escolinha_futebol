import 'package:escolinha_futebol/arena/models/aluno_arena.dart';
import 'package:escolinha_futebol/arena/models/faixa.dart';
import 'package:escolinha_futebol/arena/models/modalidade.dart';
import 'package:escolinha_futebol/arena/models/registros.dart';
import 'package:escolinha_futebol/arena/models/turma_arena.dart';
import 'package:escolinha_futebol/arena/screens/publico/conteudo_modalidades.dart';
import 'package:escolinha_futebol/arena/services/arena_cloud.dart';
import 'package:escolinha_futebol/arena/services/arena_regras.dart';
import 'package:escolinha_futebol/arena/services/arena_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final inicio = DateTime(2026, 1, 1);

  AlunoArena aluno(String id, {PlanoArena plano = PlanoArena.jiuJitsu, bool ativo = true, int dia = 10}) =>
      AlunoArena(
        id: id,
        nome: 'Aluno $id',
        plano: plano,
        ativo: ativo,
        diaVencimento: dia,
        dataInicio: inicio,
      );

  group('Faixas', () {
    test('sequência adulta e infantil', () {
      expect(Faixa.branca.proxima(crianca: false), Faixa.azul);
      expect(Faixa.branca.proxima(crianca: true), Faixa.cinzaBranca);
      expect(Faixa.azul.proxima(crianca: false), Faixa.roxa);
      expect(Faixa.marrom.proxima(crianca: false), Faixa.preta);
      expect(Faixa.preta.proxima(crianca: false), Faixa.preta);
      expect(Faixa.verdePreta.proxima(crianca: true), Faixa.azul);
      expect(Faixa.cinza.proxima(crianca: true), Faixa.cinzaPreta);
    });

    test('faixas por idade', () {
      expect(Faixa.paraIdade(10), contains(Faixa.amarela));
      expect(Faixa.paraIdade(10), isNot(contains(Faixa.roxa)));
      expect(Faixa.paraIdade(25), contains(Faixa.roxa));
      expect(Faixa.paraIdade(25), isNot(contains(Faixa.laranja)));
    });

    test('descrição', () {
      expect(Faixa.descrever(Faixa.azul, 0), 'Azul');
      expect(Faixa.descrever(Faixa.azul, 1), 'Azul · 1 grau');
      expect(Faixa.descrever(Faixa.azul, 3), 'Azul · 3 graus');
    });
  });

  test('Aluno: ida e volta pelo mapa (sincronização)', () {
    final a = AlunoArena(
      id: 'a1',
      nome: 'Maria Souza',
      dataNascimento: DateTime(2015, 5, 2),
      modalidades: {Modalidade.jiuJitsu, Modalidade.funcional},
      turmaIds: const ['t1'],
      plano: PlanoArena.combo,
      faixa: Faixa.amarela,
      graus: 2,
      temRestricaoSaude: true,
      restricaoSaude: 'Asma',
      dataInicio: inicio,
    );
    final b = AlunoArena.fromMap(a.toMap());
    expect(b.nome, 'Maria Souza');
    expect(b.modalidades, {Modalidade.jiuJitsu, Modalidade.funcional});
    expect(b.plano, PlanoArena.combo);
    expect(b.faixa, Faixa.amarela);
    expect(b.graus, 2);
    expect(b.menorDeIdade, isTrue);
    expect(b.primeiroNome, 'Maria');
  });

  test('Plano sugerido pelas modalidades', () {
    expect(PlanoArena.sugerir({Modalidade.jiuJitsu}), PlanoArena.jiuJitsu);
    expect(PlanoArena.sugerir({Modalidade.funcional}), PlanoArena.funcional);
    expect(
      PlanoArena.sugerir({Modalidade.jiuJitsu, Modalidade.funcional}),
      PlanoArena.combo,
    );
  });

  group('Mensalidades', () {
    const cfg = ArenaConfig(precoJiuJitsu: 150, precoFuncional: 120, precoCombo: 230);

    test('gera uma por aluno ativo, sem duplicar e sem isentos', () {
      final alunos = [
        aluno('1'),
        aluno('2', plano: PlanoArena.combo, dia: 31),
        aluno('3', ativo: false),
        aluno('4', plano: PlanoArena.isento),
      ];
      final mes = DateTime(2026, 2);
      final primeira = ArenaRegras.gerarMensalidades(
        alunos: alunos,
        existentes: const [],
        mes: mes,
        config: cfg,
      );
      expect(primeira.map((m) => m.alunoId), ['1', '2']);
      expect(primeira[0].valor, 150);
      expect(primeira[1].valor, 230);
      // Dia 31 em fevereiro vira o último dia do mês.
      expect(primeira[1].vencimento, DateTime(2026, 2, 28));

      final segunda = ArenaRegras.gerarMensalidades(
        alunos: alunos,
        existentes: primeira,
        mes: mes,
        config: cfg,
      );
      expect(segunda, isEmpty);
    });

    test('status: em aberto, atrasada e paga', () {
      final m = Mensalidade(
        id: 'm',
        alunoId: '1',
        competencia: '2026-03',
        valor: 150,
        vencimento: DateTime(2026, 3, 10),
      );
      expect(m.statusEm(DateTime(2026, 3, 10, 20)), StatusMensalidade.emAberto);
      expect(m.statusEm(DateTime(2026, 3, 11)), StatusMensalidade.atrasada);
      final paga = m.marcarPaga(DateTime(2026, 3, 12), 'Pix');
      expect(paga.statusEm(DateTime(2026, 4, 1)), StatusMensalidade.paga);
      expect(paga.desfazerPagamento().paga, isFalse);
    });

    test('mensagem de cobrança usa o responsável quando é criança', () {
      final crianca = AlunoArena(
        id: 'c',
        nome: 'Pedro Lima',
        dataNascimento: DateTime(2018, 1, 1),
        responsavelNome: 'Ana Lima',
        dataInicio: inicio,
      );
      final m = Mensalidade(
        id: 'm',
        alunoId: 'c',
        competencia: '2026-03',
        valor: 150,
        vencimento: DateTime(2026, 3, 10),
      );
      final txt = ArenaRegras.mensagemCobranca(
        aluno: crianca,
        mensalidade: m,
        config: const ArenaConfig(chavePix: 'pix@exemplo.com'),
        hoje: DateTime(2026, 3, 15),
      );
      expect(txt, contains('Olá, Ana!'));
      expect(txt, contains('mensalidade de Pedro'));
      expect(txt, contains('venceu em 10/03'));
      expect(txt, contains('pix@exemplo.com'));
    });
  });

  test('Conta aulas de Jiu-Jitsu desde a última graduação', () {
    final a = aluno('a');
    const jiu = TurmaArena(id: 'tj', nome: 'Jiu', modalidade: Modalidade.jiuJitsu);
    const func = TurmaArena(id: 'tf', nome: 'Func', modalidade: Modalidade.funcional);
    final aulas = [
      AulaRegistro(id: '1', turmaId: 'tj', data: DateTime(2026, 2, 1), presentes: const ['a']),
      AulaRegistro(id: '2', turmaId: 'tj', data: DateTime(2026, 3, 1), presentes: const ['a']),
      AulaRegistro(id: '3', turmaId: 'tj', data: DateTime(2026, 3, 3), presentes: const ['a']),
      AulaRegistro(id: '4', turmaId: 'tf', data: DateTime(2026, 3, 4), presentes: const ['a']),
      AulaRegistro(id: '5', turmaId: 'tj', data: DateTime(2026, 3, 5), presentes: const ['b']),
    ];
    final grads = [
      Graduacao(
        id: 'g',
        alunoId: 'a',
        data: DateTime(2026, 3, 1, 15),
        faixaAnterior: Faixa.branca,
        grausAnterior: 0,
        faixaNova: Faixa.branca,
        grausNovo: 1,
      ),
    ];
    final n = ArenaRegras.aulasJiuDesdeGraduacao(
      aluno: a,
      historico: grads,
      aulas: aulas,
      turmasPorId: {'tj': jiu, 'tf': func},
    );
    expect(n, 2); // 01/03 (mesmo dia) e 03/03; funcional não conta.
  });

  test('Moeda no padrão brasileiro', () {
    expect(ArenaRegras.formatarMoeda(150), r'R$ 150,00');
    expect(ArenaRegras.formatarMoeda(1234.5), r'R$ 1.234,50');
  });

  test('Turma: dias e horário', () {
    const t = TurmaArena(
      id: 't',
      nome: 'Kids',
      modalidade: Modalidade.jiuJitsu,
      diasSemana: [4, 2],
      horaInicio: '18:00',
      horaFim: '19:00',
    );
    expect(t.diasTexto, 'Ter · Qui');
    expect(t.aconteceNo(DateTime(2026, 12, 15)), isTrue); // terça
    expect(t.aconteceNo(DateTime(2026, 12, 16)), isFalse); // quarta
    expect(TurmaArena.fromMap(t.toMap()).diasSemana, [4, 2]);
  });

  group('Store offline-first', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('salva, exclui e mescla pela data mais recente', () async {
      final store = ArenaStore(ArenaCloud());
      await store.init();
      await store.salvar('turma', {'id': 't1', 'nome': 'Local'});
      expect(store.listar('turma').single['nome'], 'Local');
      // Sem login, fica pendente para subir depois.
      expect(store.pendentes, 1);

      await store.excluir('turma', 't1');
      expect(store.listar('turma'), isEmpty);

      // Registro remoto mais novo de outro id entra; o pendente local não é sobrescrito.
      final mudou = await store.mesclar([
        {
          'id': 't2',
          'tipo': 'turma',
          'dados': {'id': 't2', 'nome': 'Remota'},
          'excluido': false,
          'atualizado_em': DateTime.now().toUtc().toIso8601String(),
        },
        {
          'id': 't1',
          'tipo': 'turma',
          'dados': {'id': 't1', 'nome': 'Remota antiga'},
          'excluido': false,
          'atualizado_em': '2020-01-01T00:00:00Z',
        },
      ]);
      expect(mudou, 1);
      expect(store.listar('turma').map((e) => e['nome']), ['Remota']);

      // Persistiu: um novo store lê o mesmo conteúdo.
      final outro = ArenaStore(ArenaCloud());
      await outro.init();
      expect(outro.listar('turma').map((e) => e['nome']), ['Remota']);
    });
  });

  group('Depoimentos e conteúdo do site', () {
    test('ida e volta e filtro por modalidade', () {
      final d = Depoimento(
        id: 'd1',
        nome: 'Carla A.',
        descricao: 'mãe do Lucas',
        texto: 'Ótimo!',
        modalidade: Modalidade.jiuJitsu,
        publicado: true,
        criadoEm: DateTime(2026, 12, 1),
      );
      final b = Depoimento.fromMap(d.toMap());
      expect(b.modalidade, Modalidade.jiuJitsu);
      expect(b.publicado, isTrue);
      expect(b.valePara(Modalidade.jiuJitsu), isTrue);
      expect(b.valePara(Modalidade.funcional), isFalse);
      expect(b.valePara(null), isTrue);

      final ambas = Depoimento.fromMap({...d.toMap(), 'modalidade': null});
      expect(ambas.modalidade, isNull);
      expect(ambas.valePara(Modalidade.funcional), isTrue);
    });

    test('bio do professor tem texto padrão e é salva', () {
      expect(ArenaConfig.fromMap(const {}).bioProfessor, ArenaConfig.bioPadrao);
      const c = ArenaConfig(bioProfessor: 'Faixa preta');
      expect(ArenaConfig.fromMap(c.toMap()).bioProfessor, 'Faixa preta');
    });

    test('rotas e textos das páginas', () {
      expect(ConteudoModalidade.de(Modalidade.jiuJitsu).rota, '/jiu-jitsu');
      expect(ConteudoModalidade.de(Modalidade.funcional).rota, '/funcional');
      for (final m in Modalidade.values) {
        final c = ConteudoModalidade.de(m);
        expect(c.beneficios, isNotEmpty);
        expect(c.perguntas, isNotEmpty);
        expect(c.primeiraAula, isNotEmpty);
      }
    });
  });

  test('Visitante: o que o banco deixou de entregar sai da cópia local', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ArenaStore(ArenaCloud());
    await store.init();
    await store.mesclar([
      {
        'id': 'dep1',
        'tipo': 'depoimento',
        'dados': {'id': 'dep1', 'publicado': true},
        'excluido': false,
        'atualizado_em': '2026-01-01T00:00:00Z',
      },
    ]);
    expect(store.listar('depoimento'), hasLength(1));
    // Sem Supabase pronto, carregarPublico não mexe em nada.
    await store.carregarPublico();
    expect(store.listar('depoimento'), hasLength(1));
  });
}
