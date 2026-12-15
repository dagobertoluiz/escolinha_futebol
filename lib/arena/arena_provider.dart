import 'dart:math';

import 'package:flutter/foundation.dart';

import '../services/cloud_sync_service.dart';
import 'models/aluno_arena.dart';
import 'models/faixa.dart';
import 'models/modalidade.dart';
import 'models/registros.dart';
import 'models/turma_arena.dart';
import 'services/arena_cloud.dart';
import 'services/arena_regras.dart';
import 'services/arena_store.dart';

enum EstadoAcesso { publico, semPermissao, liberado }

class ArenaProvider extends ChangeNotifier {
  ArenaProvider(this.cloud) : store = ArenaStore(cloud);

  final ArenaCloud cloud;
  final ArenaStore store;

  List<AlunoArena> alunos = [];
  List<TurmaArena> turmas = [];
  List<AulaRegistro> aulas = [];
  List<Graduacao> graduacoes = [];
  List<Mensalidade> mensalidades = [];
  List<Interessado> interessados = [];
  List<Depoimento> depoimentos = [];
  ArenaConfig config = const ArenaConfig();

  EstadoAcesso acesso = EstadoAcesso.publico;
  bool sincronizando = false;
  String? ultimoErroSync;
  DateTime? ultimaSync;

  /// Sem Supabase configurado o painel funciona só neste aparelho (modo local).
  bool get modoLocal => !cloud.configurado;

  Map<String, TurmaArena> get turmasPorId => {for (final t in turmas) t.id: t};
  Map<String, AlunoArena> get alunosPorId => {for (final a in alunos) a.id: a};

  // ------------------------------------------------------------------ ciclo
  Future<void> iniciar() async {
    await cloud.inicializar();
    await store.init();
    if (cloud.autenticado) {
      await _verificarEquipe();
      if (acesso == EstadoAcesso.liberado) await sincronizar(silencioso: true);
    } else {
      await store.carregarPublico();
    }
    _recarregar();
  }

  void _recarregar() {
    alunos = store.listar(AlunoArena.tipo).map(AlunoArena.fromMap).toList()
      ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
    turmas = store.listar(TurmaArena.tipo).map(TurmaArena.fromMap).toList()
      ..sort((a, b) {
        final m = a.modalidade.index.compareTo(b.modalidade.index);
        return m != 0 ? m : a.horaInicio.compareTo(b.horaInicio);
      });
    aulas = store.listar(AulaRegistro.tipo).map(AulaRegistro.fromMap).toList()
      ..sort((a, b) => b.data.compareTo(a.data));
    graduacoes = store.listar(Graduacao.tipo).map(Graduacao.fromMap).toList()
      ..sort((a, b) => b.data.compareTo(a.data));
    mensalidades =
        store.listar(Mensalidade.tipo).map(Mensalidade.fromMap).toList()
          ..sort((a, b) => a.vencimento.compareTo(b.vencimento));
    interessados =
        store.listar(Interessado.tipo).map(Interessado.fromMap).toList()
          ..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
    depoimentos = store.listar(Depoimento.tipo).map(Depoimento.fromMap).toList()
      ..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
    final cfg = store.obter(ArenaConfig.idUnico);
    config = cfg == null ? const ArenaConfig() : ArenaConfig.fromMap(cfg);
    notifyListeners();
  }

  // ------------------------------------------------------------------ acesso
  Future<void> _verificarEquipe() async {
    try {
      acesso = await cloud.ehDaEquipe()
          ? EstadoAcesso.liberado
          : EstadoAcesso.semPermissao;
    } catch (_) {
      // Sem internet: confia na sessão já salva no aparelho.
      acesso = EstadoAcesso.liberado;
    }
  }

  /// Modo local (sem Supabase): entra direto no painel.
  void entrarModoLocal() {
    acesso = EstadoAcesso.liberado;
    notifyListeners();
  }

  Future<String?> entrar(String email, String senha) async {
    try {
      await cloud.entrar(email, senha);
      await _verificarEquipe();
      if (acesso == EstadoAcesso.liberado) await sincronizar(silencioso: true);
      notifyListeners();
      return null;
    } catch (e) {
      return CloudSyncService.descreverErroAutenticacao(e);
    }
  }

  Future<void> sair() async {
    if (!modoLocal) await cloud.sair();
    acesso = EstadoAcesso.publico;
    notifyListeners();
  }

  Future<void> sincronizar({bool silencioso = false}) async {
    if (!cloud.autenticado) return;
    sincronizando = true;
    if (!silencioso) notifyListeners();
    try {
      await store.sincronizar();
      ultimoErroSync = null;
      ultimaSync = DateTime.now();
    } catch (e) {
      ultimoErroSync = 'Não foi possível sincronizar agora. Os dados ficam '
          'salvos no aparelho e sobem quando a internet voltar.';
    }
    sincronizando = false;
    _recarregar();
  }

  // ------------------------------------------------------------------ ids
  static final _rnd = Random();
  static String novoId(String prefixo) =>
      '${prefixo}_${DateTime.now().microsecondsSinceEpoch}_${_rnd.nextInt(9999)}';

  Future<void> _salvar(String tipo, Map<String, dynamic> dados) async {
    await store.salvar(tipo, dados);
    _recarregar();
  }

  // ------------------------------------------------------------------ alunos
  Future<void> salvarAluno(AlunoArena a) => _salvar(AlunoArena.tipo, a.toMap());

  Future<void> excluirAluno(String id) async {
    await store.excluir(AlunoArena.tipo, id);
    _recarregar();
  }

  List<AlunoArena> alunosDaTurma(TurmaArena t) => alunos
      .where((a) => a.ativo && a.turmaIds.contains(t.id))
      .toList();

  // ------------------------------------------------------------------ turmas
  Future<void> salvarTurma(TurmaArena t) => _salvar(TurmaArena.tipo, t.toMap());

  Future<void> excluirTurma(String id) async {
    await store.excluir(TurmaArena.tipo, id);
    _recarregar();
  }

  List<TurmaArena> turmasDoDia(DateTime dia) =>
      turmas.where((t) => t.aconteceNo(dia)).toList();

  // ------------------------------------------------------------------ chamada
  AulaRegistro? aulaDe(String turmaId, DateTime dia) {
    final id = AulaRegistro.idPara(turmaId, dia);
    for (final a in aulas) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<void> salvarChamada({
    required TurmaArena turma,
    required DateTime dia,
    required Set<String> presentes,
    String observacao = '',
  }) {
    final aula = AulaRegistro(
      id: AulaRegistro.idPara(turma.id, dia),
      turmaId: turma.id,
      data: DateTime(dia.year, dia.month, dia.day),
      presentes: presentes.toList(),
      observacao: observacao,
    );
    return _salvar(AulaRegistro.tipo, aula.toMap());
  }

  int aulasDesdeGraduacao(AlunoArena a) => ArenaRegras.aulasJiuDesdeGraduacao(
        aluno: a,
        historico: graduacoes,
        aulas: aulas,
        turmasPorId: turmasPorId,
      );

  /// Alunos de Jiu-Jitsu que já bateram a meta de aulas para o próximo grau.
  List<AlunoArena> get prontosParaGraduar => alunos
      .where((a) =>
          a.ativo &&
          a.treinaJiuJitsu &&
          aulasDesdeGraduacao(a) >= config.aulasParaGrau)
      .toList();

  // ------------------------------------------------------------------ graduação
  Future<void> graduar(
    AlunoArena aluno, {
    required Faixa novaFaixa,
    required int novosGraus,
    required DateTime data,
    String observacao = '',
  }) async {
    final g = Graduacao(
      id: novoId('grad'),
      alunoId: aluno.id,
      data: data,
      faixaAnterior: aluno.faixa,
      grausAnterior: aluno.graus,
      faixaNova: novaFaixa,
      grausNovo: novosGraus,
      observacao: observacao,
    );
    await store.salvar(Graduacao.tipo, g.toMap());
    await salvarAluno(aluno.copyWith(faixa: novaFaixa, graus: novosGraus));
  }

  List<Graduacao> graduacoesDe(String alunoId) =>
      graduacoes.where((g) => g.alunoId == alunoId).toList();

  // ------------------------------------------------------------------ financeiro
  List<Mensalidade> mensalidadesDoMes(DateTime mes) {
    final c = Mensalidade.competenciaDe(mes);
    return mensalidades.where((m) => m.competencia == c).toList();
  }

  List<Mensalidade> mensalidadesDe(String alunoId) =>
      mensalidades.where((m) => m.alunoId == alunoId).toList()
        ..sort((a, b) => b.competencia.compareTo(a.competencia));

  Future<int> gerarMensalidades(DateTime mes) async {
    final novas = ArenaRegras.gerarMensalidades(
      alunos: alunos,
      existentes: mensalidades,
      mes: mes,
      config: config,
    );
    for (final m in novas) {
      await store.salvar(Mensalidade.tipo, m.toMap());
    }
    _recarregar();
    return novas.length;
  }

  Future<void> salvarMensalidade(Mensalidade m) =>
      _salvar(Mensalidade.tipo, m.toMap());

  Future<void> excluirMensalidade(String id) async {
    await store.excluir(Mensalidade.tipo, id);
    _recarregar();
  }

  List<Mensalidade> get emAtraso {
    final hoje = DateTime.now();
    return mensalidades
        .where((m) => m.statusEm(hoje) == StatusMensalidade.atrasada)
        .toList();
  }

  // ------------------------------------------------------------------ interessados
  /// Usado pela página pública. Com Supabase vai direto para a nuvem;
  /// sem Supabase fica no aparelho (modo demonstração).
  Future<void> registrarInteressado({
    required String nome,
    required String whatsapp,
    required Modalidade modalidade,
    String idadeOuObs = '',
  }) async {
    final lead = Interessado(
      id: novoId('lead'),
      nome: nome.trim(),
      whatsapp: whatsapp.trim(),
      modalidade: modalidade,
      idadeOuObs: idadeOuObs.trim(),
      criadoEm: DateTime.now(),
    );
    if (cloud.pronto && !cloud.autenticado) {
      await cloud.enviarInteressado({
        'id': lead.id,
        'tipo': Interessado.tipo,
        'dados': lead.toMap(),
        'excluido': false,
        'atualizado_em': DateTime.now().toUtc().toIso8601String(),
      });
      return;
    }
    await _salvar(Interessado.tipo, lead.toMap());
  }

  Future<void> atualizarInteressado(Interessado i) =>
      _salvar(Interessado.tipo, i.toMap());

  Future<void> excluirInteressado(String id) async {
    await store.excluir(Interessado.tipo, id);
    _recarregar();
  }

  int get interessadosNovos =>
      interessados.where((i) => i.status == StatusInteressado.novo).length;

  // ------------------------------------------------------------------ depoimentos
  /// Depoimentos que podem aparecer no site (publicados) para a modalidade.
  List<Depoimento> depoimentosDoSite([Modalidade? m]) =>
      depoimentos.where((d) => d.publicado && d.valePara(m)).toList();

  Future<void> salvarDepoimento(Depoimento d) =>
      _salvar(Depoimento.tipo, d.toMap());

  Future<void> excluirDepoimento(String id) async {
    await store.excluir(Depoimento.tipo, id);
    _recarregar();
  }

  // ------------------------------------------------------------------ config
  Future<void> salvarConfig(ArenaConfig c) =>
      _salvar(ArenaConfig.tipo, c.toMap());
}
