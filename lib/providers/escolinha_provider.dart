import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cronograma_seed.dart';
import '../data/demo_wr.dart';
import '../data/repository/app_repository.dart';
import '../data/treinos_modelo.dart';
import '../marca.dart';
import '../models/aluno.dart';
import '../models/cronograma_mes.dart';
import '../models/encontro.dart';
import '../models/material_item.dart';
import '../models/papel_usuario.dart';
import '../models/plano_dinamicas.dart';
import '../models/proximo_treino.dart';
import '../models/turma.dart';
import '../models/visitante_treino.dart';
import '../services/cloud_sync_service.dart';
import '../services/qr_presenca_service.dart';
import '../widgets/field_background.dart';

class ResultadoQrPresenca {
  final bool sucesso;
  final bool jaPresente;
  final bool ehSaida;
  final Aluno? aluno;
  final Encontro? encontro;
  final RegistroFrequencia? registro;
  final String mensagem;

  const ResultadoQrPresenca({
    required this.sucesso,
    this.jaPresente = false,
    this.ehSaida = false,
    this.aluno,
    this.encontro,
    this.registro,
    required this.mensagem,
  });
}

class EscolinhaProvider extends ChangeNotifier {
  final AppRepository _repository;
  final CloudSyncService _cloud;

  EscolinhaProvider(this._repository, this._cloud);

  bool _carregando = true;
  bool get carregando => _carregando;

  bool _sincronizando = false;
  bool get sincronizando => _sincronizando;

  bool _temPendenciaLocal = false;
  bool get temPendenciaLocal => _temPendenciaLocal;

  String? _ultimoErroNuvem;
  String? get ultimoErroNuvem => _ultimoErroNuvem;

  DateTime? _ultimaSincronizacao;
  DateTime? get ultimaSincronizacao => _ultimaSincronizacao;

  bool _ignorarTelaLogin = false;
  bool get exigirLogin =>
      _cloud.configurado && !_cloud.autenticado && !_ignorarTelaLogin;

  static const String _kPrefNomeMonitor = 'flor_ananin_nome_monitor_v1';
  static const String _kPrefEstiloFundo = 'flor_ananin_estilo_fundo_v2';
  static const String _kPrefProximoTreino = 'flor_ananin_proximo_treino_v1';
  static const String _kPrefVisitantes = 'flor_ananin_visitantes_v1';
  static const String _kPrefDinamicas = 'flor_ananin_dinamicas_treino_v1';
  static const String _kChaveNuvemDinamicas = 'dinamicas_treino';
  static const String _kPrefModelosOcultos = 'flor_ananin_modelos_ocultos_v1';
  static const String _kChaveNuvemModelosOcultos = 'dinamicas_modelos_ocultos';
  static const String _kPrefPapelUsuario = 'flor_ananin_papel_usuario_v1';

  String _nomeMonitorPersonalizado = '';
  String get nomeMonitorPersonalizado => _nomeMonitorPersonalizado;

  FieldStyle _estiloFundo = FieldStyle.jogoSuave;
  FieldStyle get estiloFundo => _estiloFundo;

  ProximoTreino _proximoTreino = ProximoTreino.padrao();
  ProximoTreino get proximoTreino => _proximoTreino;

  List<VisitanteTreino> _visitantes = [];
  List<VisitanteTreino> get visitantes => List.unmodifiable(_visitantes);

  // --- Dinâmicas de Treino (fichas com resumo, dinâmicas, pauta e regras) ---
  List<PlanoDinamicas> _planosDinamicas = [PlanoDinamicas.exemplo()];
  /// Ids dos treinos prontos (modelos) que o monitor excluiu.
  Set<String> _modelosOcultos = {};

  /// Fichas salvas pelo monitor + treinos prontos do app (Sub-7 e Sub-11)
  /// que ainda não foram editados nem excluídos.
  List<PlanoDinamicas> get planosDinamicas {
    final ids = _planosDinamicas.map((p) => p.id).toSet();
    return List.unmodifiable([
      ..._planosDinamicas,
      ...treinosModelo.where(
        (m) => !ids.contains(m.id) && !_modelosOcultos.contains(m.id),
      ),
    ]);
  }

  void _aplicarModelosOcultos(String raw) {
    _modelosOcultos = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();
  }

  void _ordenarPlanosDinamicas() {
    _planosDinamicas.sort((a, b) {
      final da = a.dataTreino ?? a.atualizadoEm;
      final db = b.dataTreino ?? b.atualizadoEm;
      return db.compareTo(da);
    });
  }

  Future<void> _persistirPlanosDinamicas() async {
    _ordenarPlanosDinamicas();
    final prefs = await SharedPreferences.getInstance();
    final raw = PlanoDinamicas.encodeLista(_planosDinamicas);
    await prefs.setString(_kPrefDinamicas, raw);
    notifyListeners();
    await _cloud.upsertConfiguracao(_kChaveNuvemDinamicas, raw);
  }

  Future<void> salvarPlanoDinamicas(PlanoDinamicas plano) async {
    final atualizado = plano.copyWith(atualizadoEm: DateTime.now());
    final idx = _planosDinamicas.indexWhere((p) => p.id == atualizado.id);
    if (idx >= 0) {
      _planosDinamicas[idx] = atualizado;
    } else {
      _planosDinamicas.add(atualizado);
    }
    await _persistirPlanosDinamicas();
  }

  Future<void> excluirPlanoDinamicas(String planoId) async {
    _planosDinamicas.removeWhere((p) => p.id == planoId);
    if (treinosModelo.any((m) => m.id == planoId)) {
      _modelosOcultos.add(planoId);
      final raw = _modelosOcultos.join(',');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefModelosOcultos, raw);
      await _cloud.upsertConfiguracao(_kChaveNuvemModelosOcultos, raw);
    }
    await _persistirPlanosDinamicas();
  }

  /// Aplica a lista de fichas vinda da nuvem (tabela `configuracoes`).
  Future<void> _aplicarDinamicasRemotas(String raw) async {
    try {
      _planosDinamicas = PlanoDinamicas.decodeLista(raw);
      _ordenarPlanosDinamicas();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefDinamicas, raw);
    } catch (_) {}
  }

  List<VisitanteTreino> visitantesDoDia(DateTime data) {
    final chave = VisitanteTreino.chaveDia(data);
    return _visitantes
        .where((v) => v.dataDia == chave)
        .toList(growable: false);
  }

  Future<void> _persistirVisitantes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = VisitanteTreino.encodeLista(_visitantes);
    await prefs.setString(_kPrefVisitantes, raw);
    notifyListeners();
    await _cloud.upsertConfiguracao('visitantes_treino', raw);
  }

  Future<VisitanteTreino> adicionarVisitanteTreino({
    required String nome,
    required Turma turma,
    String responsavelNome = '',
    String whatsapp = '',
    DateTime? data,
  }) async {
    final agora = DateTime.now();
    final ref = data ?? agora;
    final hh = agora.hour.toString().padLeft(2, '0');
    final mm = agora.minute.toString().padLeft(2, '0');
    final visitante = VisitanteTreino(
      id: 'vis_${agora.microsecondsSinceEpoch}',
      nome: nome.trim(),
      turma: turma,
      responsavelNome: responsavelNome.trim(),
      whatsapp: whatsapp.trim(),
      dataDia: VisitanteTreino.chaveDia(ref),
      horaEntrada: '$hh:$mm',
    );
    _visitantes = [visitante, ..._visitantes];
    await _persistirVisitantes();
    return visitante;
  }

  Future<void> registrarSaidaVisitante(String visitanteId) async {
    final agora = DateTime.now();
    final hh = agora.hour.toString().padLeft(2, '0');
    final mm = agora.minute.toString().padLeft(2, '0');
    _visitantes = _visitantes
        .map((v) => v.id == visitanteId ? v.copyWith(horaSaida: '$hh:$mm') : v)
        .toList();
    await _persistirVisitantes();
  }

  Future<void> removerVisitanteTreino(String visitanteId) async {
    _visitantes = _visitantes.where((v) => v.id != visitanteId).toList();
    await _persistirVisitantes();
  }

  Future<void> salvarProximoTreino(ProximoTreino treino) async {
    _proximoTreino = treino;
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = treino.toJson();
    await prefs.setString(_kPrefProximoTreino, jsonStr);
    notifyListeners();
    await _cloud.upsertConfiguracao('proximo_treino', jsonStr);
  }

  Future<void> iniciarProximoTreino() async {
    final duracao = ProximoTreino.calcularDuracaoMinutos(
      _proximoTreino.horaInicio,
      _proximoTreino.horaFim,
    );
    final iniciado = _proximoTreino.copyWith(
      status: StatusTreino.emAndamento,
      iniciadoEm: DateTime.now(),
      limparEncerradoEm: true,
      duracaoMinutos: duracao,
    );
    await salvarProximoTreino(iniciado);
  }

  Future<void> encerrarProximoTreino() async {
    final encerrado = _proximoTreino.copyWith(
      status: StatusTreino.encerrado,
      encerradoEm: DateTime.now(),
    );
    await salvarProximoTreino(encerrado);
  }

  Future<void> reiniciarStatusProximoTreino() async {
    final reagendado = _proximoTreino.copyWith(
      status: StatusTreino.agendado,
      limparIniciadoEm: true,
      limparEncerradoEm: true,
    );
    await salvarProximoTreino(reagendado);
  }

  Future<void> salvarEstiloFundo(FieldStyle estilo) async {
    _estiloFundo = estilo;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefEstiloFundo, estilo.codigo);
    notifyListeners();
  }

  /// Retorna o nome salvo pelo monitor, ou o primeiro nome extraído do login,
  /// ou vazio para exibir uma saudação genérica ("Bom dia", "Boa tarde", "Boa noite").
  String get nomeExibicaoMonitor {
    if (_nomeMonitorPersonalizado.trim().isNotEmpty) {
      return _nomeMonitorPersonalizado.trim();
    }
    final meta = _cloud.nomeMonitorMetadados;
    if (meta != null && meta.isNotEmpty) {
      return meta.split(' ').first;
    }
    final email = _cloud.emailMonitor;
    if (email != null && email.contains('@')) {
      final antesArroba = email.split('@').first;
      final primeiraParte =
          antesArroba.split(RegExp(r'[._\-+]')).firstWhere(
                (p) => p.trim().isNotEmpty,
                orElse: () => '',
              );
      if (primeiraParte.length >= 2) {
        return '${primeiraParte[0].toUpperCase()}${primeiraParte.substring(1).toLowerCase()}';
      }
    }
    return Marca.wr && !_responsavelDemo ? 'Wesley' : '';
  }

  Future<void> salvarNomeMonitor(String nome) async {
    _nomeMonitorPersonalizado = nome.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefNomeMonitor, _nomeMonitorPersonalizado);
    notifyListeners();
  }

  bool get nuvemConfigurada => _cloud.configurado;
  bool get nuvemConfiguradaPorBuild => _cloud.configuradoPorBuild;
  bool get nuvemConectada => _cloud.autenticado;
  String? get usuarioId =>
      _responsavelDemo ? DemoWr.responsavelId : _cloud.userId;
  String? get emailMonitor => _cloud.emailMonitor;
  String get urlSupabase => _cloud.urlAtiva;
  String get anonKeySupabase => _cloud.anonKeyAtiva;

  PapelUsuario _papelUsuario = PapelUsuario.monitor;
  PapelUsuario get papelUsuario => _papelUsuario;
  bool get ehMonitor => !ehResponsavel;
  bool get ehResponsavel =>
      _responsavelDemo ||
      (_cloud.autenticado && _papelUsuario == PapelUsuario.responsavel);

  /// Só na demonstração da WR: abre a área dos pais sem login.
  bool _responsavelDemo = false;
  void entrarComoResponsavelDemo() {
    if (!Marca.wr) return;
    _responsavelDemo = true;
    notifyListeners();
  }

  List<Aluno> get meusFilhos {
    final uid = usuarioId;
    if (uid == null || uid.isEmpty) return const [];
    return _alunos
        .where((a) => a.responsavelUserId == uid)
        .toList(growable: false);
  }

  static const Duration intervaloBackupSync = Duration(minutes: 10);
  static const Duration tempoMaximoInatividade = Duration(hours: 2);

  Timer? _debounceRealtime;
  Timer? _timerAutoSync;
  Timer? _timerInatividade;
  DateTime _ultimaAtividade = DateTime.now();
  String? _avisoSessaoEncerrada;
  String? get avisoSessaoEncerrada => _avisoSessaoEncerrada;

  bool _appEmPrimeiroPlano = true;
  int _falhasSilenciosasConsecutivas = 0;

  // IDs que já existiam na nuvem na última sincronização (evita apagar cadastros locais ainda não enviados)
  Set<String> _alunosConhecidosNuvem = {};
  Set<String> _encontrosConhecidosNuvem = {};
  Set<String> _frequenciasConhecidasNuvem = {};
  Set<String> _materiaisConhecidosNuvem = {};

  List<Aluno> _alunos = [];
  List<Encontro> _encontros = [];
  List<RegistroFrequencia> _frequencias = [];
  List<CronogramaMes> _cronograma = List<CronogramaMes>.from(
    kCronogramaAnualPadrao,
  );
  List<MaterialItem> _materiais = [];

  List<Aluno> get alunos => List.unmodifiable(_alunos);
  List<Aluno> get alunosAtivos =>
      _alunos.where((a) => a.ativo).toList(growable: false);
  List<Encontro> get encontros => List.unmodifiable(_encontros);
  List<RegistroFrequencia> get frequencias => List.unmodifiable(_frequencias);
  List<CronogramaMes> get cronograma => List.unmodifiable(_cronograma);
  List<MaterialItem> get materiais => List.unmodifiable(_materiais);

  @override
  void dispose() {
    _debounceRealtime?.cancel();
    _timerAutoSync?.cancel();
    _timerInatividade?.cancel();
    _cloud.pararRealtime();
    super.dispose();
  }

  Future<void> carregarTudo() async {
    _carregando = true;
    notifyListeners();
    try {
      await _repository.init();
      final prefs = await SharedPreferences.getInstance();
      _nomeMonitorPersonalizado = prefs.getString(_kPrefNomeMonitor) ?? '';
      _estiloFundo = FieldStyle.fromCodigo(prefs.getString(_kPrefEstiloFundo));
      final treinoRaw = prefs.getString(_kPrefProximoTreino);
      if (treinoRaw != null && treinoRaw.isNotEmpty) {
        try {
          _proximoTreino = ProximoTreino.fromJson(treinoRaw);
        } catch (_) {}
      }
      final visitantesRaw = prefs.getString(_kPrefVisitantes);
      if (visitantesRaw != null && visitantesRaw.isNotEmpty) {
        try {
          _visitantes = VisitanteTreino.decodeLista(visitantesRaw);
        } catch (_) {}
      }
      final dinamicasRaw = prefs.getString(_kPrefDinamicas);
      if (dinamicasRaw != null && dinamicasRaw.isNotEmpty) {
        try {
          _planosDinamicas = PlanoDinamicas.decodeLista(dinamicasRaw);
          _ordenarPlanosDinamicas();
        } catch (_) {}
      }
      _aplicarModelosOcultos(prefs.getString(_kPrefModelosOcultos) ?? '');
      final papelSalvo = prefs.getString(_kPrefPapelUsuario);
      if (papelSalvo != null && papelSalvo.isNotEmpty) {
        _papelUsuario = PapelUsuario.fromCodigo(papelSalvo);
      }
      await _cloud.inicializar();
      await _recarregarLocal();
      if (Marca.wr) await _semearDemoWr(prefs);

      // Dispara a sincronização de rede em segundo plano para NÃO travar o primeiro
      // frame do Flutter Web (reduz drasticamente o tempo até a tela aparecer).
      unawaited(_sincronizarInicialEmSegundoPlano());
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> _sincronizarInicialEmSegundoPlano() async {
    try {
      if (_cloud.autenticado) {
        _ultimaAtividade = DateTime.now();
        _papelUsuario = await _cloud.buscarPapelUsuario();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kPrefPapelUsuario, _papelUsuario.codigo);
        notifyListeners();
        await sincronizarComNuvem(enviarLocaisSeNuvemVazia: ehMonitor);
        _iniciarEscutaRealtime();
        _agendarTimerInatividade();
      } else if (_cloud.configurado) {
        await _carregarDadosPublicosDaNuvem();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Aviso na sincronização inicial em segundo plano: $e');
    }
  }

  Future<void> _carregarDadosPublicosDaNuvem() async {
    final dados = await _cloud.baixarDadosPublicos();
    if (dados == null) return;

    final cronNuvem = dados['cronograma'] as List<dynamic>? ?? [];
    if (cronNuvem.isNotEmpty) {
      _cronograma = cronNuvem
          .map(
            (e) => CronogramaMes.fromMap(Map<String, dynamic>.from(e as Map)),
          )
          .toList()
        ..sort((a, b) => a.mes.compareTo(b.mes));
    }

    if (dados.containsKey('configuracoes')) {
      final configs = dados['configuracoes'] as List<dynamic>? ?? [];
      for (final row in configs) {
        final map = Map<String, dynamic>.from(row as Map);
        if (map['chave'] == _kChaveNuvemDinamicas &&
            map['valor'] is String &&
            (map['valor'] as String).isNotEmpty) {
          await _aplicarDinamicasRemotas(map['valor'] as String);
        } else if (map['chave'] == _kChaveNuvemModelosOcultos &&
            map['valor'] is String) {
          _aplicarModelosOcultos(map['valor'] as String);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_kPrefModelosOcultos, map['valor'] as String);
        } else if (map['chave'] == 'proximo_treino' &&
            map['valor'] is String &&
            (map['valor'] as String).isNotEmpty) {
          try {
            final remoto = ProximoTreino.fromJson(map['valor'] as String);
            _proximoTreino = remoto;
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_kPrefProximoTreino, remoto.toJson());
          } catch (_) {}
        }
      }
    }
  }

  Future<void> _recarregarLocal() async {
    _alunos = await _repository.listarAlunos();
    _encontros = await _repository.listarEncontros();
    _frequencias = await _repository.listarFrequencias();
    _cronograma = await _repository.listarCronograma();
    _materiais = await _repository.listarMateriais();
  }

  void continuarOfflineSemLogin() {
    _ignorarTelaLogin = true;
    notifyListeners();
  }

  Future<void> salvarConfiguracaoNuvem({
    required String url,
    required String anonKey,
  }) async {
    await _cloud.salvarConfiguracaoManual(url: url, anonKey: anonKey);
    _ignorarTelaLogin = false;
    notifyListeners();
  }

  Future<void> entrarNaNuvem({
    required String email,
    required String senha,
  }) async {
    await _cloud.entrar(email: email, senha: senha);
    _ignorarTelaLogin = false;
    _avisoSessaoEncerrada = null;
    _ultimaAtividade = DateTime.now();
    _papelUsuario = await _cloud.buscarPapelUsuario();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefPapelUsuario, _papelUsuario.codigo);
    await sincronizarComNuvem(enviarLocaisSeNuvemVazia: ehMonitor);
    _iniciarEscutaRealtime();
    _agendarTimerInatividade();
    notifyListeners();
  }

  /// Cria nova conta de Pai/Responsável. Retorna `true` se já entrou logado,
  /// ou `false` se o Supabase pediu confirmação por e-mail.
  Future<bool> cadastrarResponsavelNaNuvem({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final entrouAgora = await _cloud.cadastrarResponsavel(
      nome: nome,
      email: email,
      senha: senha,
    );
    if (entrouAgora) {
      _ignorarTelaLogin = false;
      _avisoSessaoEncerrada = null;
      _ultimaAtividade = DateTime.now();
      _papelUsuario = await _cloud.buscarPapelUsuario();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefPapelUsuario, _papelUsuario.codigo);
      await sincronizarComNuvem(enviarLocaisSeNuvemVazia: false);
      _iniciarEscutaRealtime();
      _agendarTimerInatividade();
      notifyListeners();
    }
    return entrouAgora;
  }

  void registrarAtividadeUsuario() {
    if (!_cloud.autenticado) return;
    final agora = DateTime.now();
    if (agora.difference(_ultimaAtividade).inSeconds < 15) return;
    _ultimaAtividade = agora;
    _agendarTimerInatividade();
  }

  void limparAvisoSessaoEncerrada() {
    if (_avisoSessaoEncerrada == null) return;
    _avisoSessaoEncerrada = null;
    notifyListeners();
  }

  void _agendarTimerInatividade() {
    _timerInatividade?.cancel();
    if (!_cloud.autenticado) return;
    _timerInatividade = Timer(tempoMaximoInatividade, () {
      _encerrarPorInatividade();
    });
  }

  Future<void> _encerrarPorInatividade() async {
    if (!_cloud.autenticado) return;
    final inativoHa = DateTime.now().difference(_ultimaAtividade);
    if (inativoHa < tempoMaximoInatividade) {
      _agendarTimerInatividade();
      return;
    }
    await sairDaNuvem(motivoInatividade: true);
  }

  Future<List<PerfilUsuario>> listarPerfisAcesso() async {
    if (!ehMonitor || !_cloud.autenticado) return const [];
    return _cloud.listarPerfis();
  }

  Future<void> alterarPapelUsuario({
    required String userId,
    required PapelUsuario papel,
  }) async {
    if (!ehMonitor || !_cloud.autenticado) return;
    await _cloud.atualizarPapelUsuario(userId: userId, papel: papel);
  }

  Future<void> sairDaNuvem({bool motivoInatividade = false}) async {
    _timerAutoSync?.cancel();
    _timerAutoSync = null;
    _timerInatividade?.cancel();
    _timerInatividade = null;
    await _cloud.sair();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPrefPapelUsuario);
    _papelUsuario = PapelUsuario.monitor;
    _ultimoErroNuvem = null;
    _temPendenciaLocal = false;
    _avisoSessaoEncerrada = motivoInatividade
        ? 'Sessão encerrada automaticamente após 2 horas sem atividade (economia e segurança). Entre novamente quando precisar.'
        : null;
    notifyListeners();
  }

  void definirAppEmPrimeiroPlano(bool ativo) {
    _appEmPrimeiroPlano = ativo;
    if (!ativo) {
      _timerAutoSync?.cancel();
      _timerAutoSync = null;
      // Pausa o canal Realtime em segundo plano para economizar conexões e tráfego no Supabase
      _cloud.pararRealtime();
      return;
    }

    if (_cloud.autenticado) {
      if (DateTime.now().difference(_ultimaAtividade) >=
          tempoMaximoInatividade) {
        _encerrarPorInatividade();
        return;
      }
      _ultimaAtividade = DateTime.now();
      _agendarTimerInatividade();
      _agendarTimerAutoSync();
      // Aguarda 600ms para a rede estabilizar ao voltar para a aba/aparelho
      Future<void>.delayed(const Duration(milliseconds: 600), () {
        if (_appEmPrimeiroPlano && _cloud.autenticado) {
          _cloud.garantirRealtimeAtivo();
          sincronizarComNuvem(silencioso: true);
        }
      });
    }
  }

  void _agendarTimerAutoSync() {
    _timerAutoSync?.cancel();
    if (!_appEmPrimeiroPlano || !_cloud.autenticado) return;
    // Backup periódico econômico a cada 10 minutos (o Realtime já sincroniza mudanças na hora!)
    _timerAutoSync = Timer.periodic(intervaloBackupSync, (_) {
      if (_appEmPrimeiroPlano && _cloud.autenticado && !_sincronizando) {
        _cloud.garantirRealtimeAtivo();
        sincronizarComNuvem(silencioso: true);
      }
    });
  }

  void _iniciarEscutaRealtime() {
    _cloud.iniciarRealtime(
      () {
        _debounceRealtime?.cancel();
        _debounceRealtime = Timer(const Duration(milliseconds: 600), () {
          if (_appEmPrimeiroPlano) {
            sincronizarComNuvem(silencioso: true);
          }
        });
      },
      ehMonitor: ehMonitor,
    );

    _agendarTimerAutoSync();
  }

  Future<void> sincronizarComNuvem({
    bool enviarLocaisSeNuvemVazia = false,
    bool forcarEnvioLocais = false,
    bool silencioso = false,
  }) async {
    if (!_cloud.autenticado || _sincronizando) return;
    _sincronizando = true;
    if (!silencioso) notifyListeners();

    try {
      // Fluxo isolado para Área dos Responsáveis (nunca acessa dados de outras famílias)
      if (ehResponsavel) {
        final dadosNuvem = await _cloud.baixarTudoDaNuvem(ehMonitor: false);
        if (dadosNuvem != null) {
          final alunosNuvem = dadosNuvem['alunos'] as List<dynamic>? ?? [];
          _alunos = alunosNuvem
              .map((e) => Aluno.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList()
            ..sort(
              (a, b) => a.nomeCompleto.toLowerCase().compareTo(
                    b.nomeCompleto.toLowerCase(),
                  ),
            );

          if (dadosNuvem.containsKey('encontros')) {
            final encNuvem = dadosNuvem['encontros'] as List<dynamic>? ?? [];
            _encontros = encNuvem
                .map(
                  (e) => Encontro.fromMap(Map<String, dynamic>.from(e as Map)),
                )
                .toList()
              ..sort((a, b) => b.data.compareTo(a.data));
          }

          if (dadosNuvem.containsKey('frequencias')) {
            final freqNuvem =
                dadosNuvem['frequencias'] as List<dynamic>? ?? [];
            _frequencias = freqNuvem
                .map(
                  (e) => RegistroFrequencia.fromMap(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList();
          }

          final cronNuvem = dadosNuvem['cronograma'] as List<dynamic>? ?? [];
          if (cronNuvem.isNotEmpty) {
            _cronograma = cronNuvem
                .map(
                  (e) => CronogramaMes.fromMap(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
              ..sort((a, b) => a.mes.compareTo(b.mes));
          }

          if (dadosNuvem.containsKey('configuracoes')) {
            final configs = dadosNuvem['configuracoes'] as List<dynamic>? ?? [];
            for (final row in configs) {
              final map = Map<String, dynamic>.from(row as Map);
              if (map['chave'] == _kChaveNuvemDinamicas &&
                  map['valor'] is String &&
                  (map['valor'] as String).isNotEmpty) {
                await _aplicarDinamicasRemotas(map['valor'] as String);
              } else if (map['chave'] == _kChaveNuvemModelosOcultos &&
                  map['valor'] is String) {
                _aplicarModelosOcultos(map['valor'] as String);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(
                  _kPrefModelosOcultos,
                  map['valor'] as String,
                );
              } else if (map['chave'] == 'proximo_treino' &&
                  map['valor'] is String &&
                  (map['valor'] as String).isNotEmpty) {
                try {
                  final remoto = ProximoTreino.fromJson(map['valor'] as String);
                  _proximoTreino = remoto;
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString(_kPrefProximoTreino, remoto.toJson());
                } catch (_) {}
              }
            }
          }
        }

        _ultimaSincronizacao = DateTime.now();
        _ultimoErroNuvem = null;
        _falhasSilenciosasConsecutivas = 0;
        _cloud.garantirRealtimeAtivo();
        return;
      }

      if (forcarEnvioLocais || _temPendenciaLocal) {
        await _cloud.enviarTudoParaNuvem(
          alunos: _alunos,
          encontros: _encontros,
          frequencias: _frequencias,
          cronograma: _cronograma,
          materiais: _materiais,
        );
        _temPendenciaLocal = false;
      }

      final dadosNuvem = await _cloud.baixarTudoDaNuvem(ehMonitor: true);
      if (dadosNuvem != null) {
        var alunosNuvem = dadosNuvem['alunos'] as List<dynamic>? ?? [];
        var encontrosNuvem = dadosNuvem['encontros'] as List<dynamic>? ?? [];
        var freqsNuvem = dadosNuvem['frequencias'] as List<dynamic>? ?? [];
        final cronNuvem = dadosNuvem['cronograma'] as List<dynamic>? ?? [];
        final temMateriaisNuvem = dadosNuvem.containsKey('materiais');
        var matsNuvem = dadosNuvem['materiais'] as List<dynamic>? ?? [];

        final idsAlunosNuvem =
            alunosNuvem.map((e) => (e as Map)['id'] as String).toSet();
        final idsEncontrosNuvem =
            encontrosNuvem.map((e) => (e as Map)['id'] as String).toSet();
        final idsFreqsNuvem =
            freqsNuvem.map((e) => (e as Map)['id'] as String).toSet();
        final idsMatsNuvem =
            matsNuvem.map((e) => (e as Map)['id'] as String).toSet();

        // Detecta registros locais novos que nunca estiveram na nuvem para NÃO perdê-los
        final alunosParaSubir = _alunos
            .where(
              (a) =>
                  !idsAlunosNuvem.contains(a.id) &&
                  !_alunosConhecidosNuvem.contains(a.id),
            )
            .toList();
        final encontrosParaSubir = _encontros
            .where(
              (e) =>
                  !idsEncontrosNuvem.contains(e.id) &&
                  !_encontrosConhecidosNuvem.contains(e.id),
            )
            .toList();
        final freqsParaSubir = _frequencias
            .where(
              (f) =>
                  !idsFreqsNuvem.contains(f.id) &&
                  !_frequenciasConhecidasNuvem.contains(f.id),
            )
            .toList();
        final matsParaSubir = temMateriaisNuvem
            ? _materiais
                .where(
                  (m) =>
                      !idsMatsNuvem.contains(m.id) &&
                      !_materiaisConhecidosNuvem.contains(m.id),
                )
                .toList()
            : <MaterialItem>[];

        final precisaSubirCron = cronNuvem.isEmpty && _cronograma.isNotEmpty;

        if (alunosParaSubir.isNotEmpty ||
            encontrosParaSubir.isNotEmpty ||
            freqsParaSubir.isNotEmpty ||
            matsParaSubir.isNotEmpty ||
            precisaSubirCron) {
          await _cloud.enviarTudoParaNuvem(
            alunos: alunosParaSubir,
            encontros: encontrosParaSubir,
            frequencias: freqsParaSubir,
            cronograma: precisaSubirCron ? _cronograma : const [],
            materiais: matsParaSubir,
          );
          // Recarrega o estado completo já unificado na nuvem
          final dadosAtualizados = await _cloud.baixarTudoDaNuvem();
          if (dadosAtualizados != null) {
            alunosNuvem = dadosAtualizados['alunos'] as List<dynamic>? ?? [];
            encontrosNuvem =
                dadosAtualizados['encontros'] as List<dynamic>? ?? [];
            freqsNuvem =
                dadosAtualizados['frequencias'] as List<dynamic>? ?? [];
            matsNuvem =
                dadosAtualizados['materiais'] as List<dynamic>? ?? [];
            await _repository.importarBackup(dadosAtualizados);
          }
        } else {
          await _repository.importarBackup(dadosNuvem);
        }

        await _recarregarLocal();
        _alunosConhecidosNuvem =
            alunosNuvem.map((e) => (e as Map)['id'] as String).toSet();
        _encontrosConhecidosNuvem =
            encontrosNuvem.map((e) => (e as Map)['id'] as String).toSet();
        _frequenciasConhecidasNuvem =
            freqsNuvem.map((e) => (e as Map)['id'] as String).toSet();
        if (temMateriaisNuvem) {
          _materiaisConhecidosNuvem =
              matsNuvem.map((e) => (e as Map)['id'] as String).toSet();
        }

        // Atualiza Próximo Treino e Visitantes sincronizados na nuvem (se existirem)
        if (dadosNuvem.containsKey('configuracoes')) {
          final configs = dadosNuvem['configuracoes'] as List<dynamic>? ?? [];
          for (final row in configs) {
            final map = Map<String, dynamic>.from(row as Map);
            if (map['chave'] == _kChaveNuvemDinamicas &&
                map['valor'] is String &&
                (map['valor'] as String).isNotEmpty) {
              await _aplicarDinamicasRemotas(map['valor'] as String);
            } else if (map['chave'] == 'proximo_treino' &&
                map['valor'] is String &&
                (map['valor'] as String).isNotEmpty) {
              try {
                final remoto = ProximoTreino.fromJson(map['valor'] as String);
                _proximoTreino = remoto;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(_kPrefProximoTreino, remoto.toJson());
              } catch (_) {}
            } else if (map['chave'] == 'visitantes_treino' &&
                map['valor'] is String &&
                (map['valor'] as String).isNotEmpty) {
              try {
                final lista = VisitanteTreino.decodeLista(
                  map['valor'] as String,
                );
                _visitantes = lista;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(
                  _kPrefVisitantes,
                  VisitanteTreino.encodeLista(lista),
                );
              } catch (_) {}
            }
          }
        }
      }

      _ultimaSincronizacao = DateTime.now();
      _ultimoErroNuvem = null;
      _falhasSilenciosasConsecutivas = 0;
      _cloud.garantirRealtimeAtivo();
    } catch (e) {
      if (silencioso) {
        _falhasSilenciosasConsecutivas++;
        // Evita piscar banner de erro em oscilações rápidas de 4G/Wi-Fi
        if (_falhasSilenciosasConsecutivas >= 3) {
          _ultimoErroNuvem =
              'Conexão instável com a nuvem. Tentando reconectar automaticamente...';
        }
      } else {
        _ultimoErroNuvem = 'Erro ao sincronizar com a nuvem: $e';
      }
    } finally {
      _sincronizando = false;
      notifyListeners();
    }
  }

  Future<void> _executarNaNuvem(Future<void> Function() acao) async {
    if (!_cloud.autenticado) return;
    try {
      await acao();
      _ultimaSincronizacao = DateTime.now();
      _ultimoErroNuvem = null;
      notifyListeners();
    } catch (e) {
      _temPendenciaLocal = true;
      _ultimoErroNuvem =
          'Salvo neste aparelho, mas falhou ao enviar para a nuvem: $e';
      notifyListeners();
    }
  }

  // --- Alunos ---

  List<Aluno> alunosPorTurma(Turma? turma, {bool apenasAtivos = true}) {
    final base = apenasAtivos ? alunosAtivos : _alunos;
    if (turma == null) return base;
    return base.where((a) => a.turma == turma).toList(growable: false);
  }

  Aluno? buscarAlunoPorId(String id) {
    for (final a in _alunos) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<void> salvarAluno(Aluno aluno) async {
    if (ehResponsavel && !_responsavelDemo) {
      final alunoResponsavel = aluno.copyWith(
        responsavelUserId: usuarioId,
        ativo: true,
      );
      await _cloud.upsertAluno(alunoResponsavel);
      final idx = _alunos.indexWhere((a) => a.id == alunoResponsavel.id);
      if (idx >= 0) {
        _alunos[idx] = alunoResponsavel;
      } else {
        _alunos.add(alunoResponsavel);
      }
      _alunos.sort(
        (a, b) => a.nomeCompleto.toLowerCase().compareTo(
              b.nomeCompleto.toLowerCase(),
            ),
      );
      _ultimaSincronizacao = DateTime.now();
      _ultimoErroNuvem = null;
      notifyListeners();
      return;
    }

    await _repository.salvarAluno(aluno);
    final idx = _alunos.indexWhere((a) => a.id == aluno.id);
    if (idx >= 0) {
      _alunos[idx] = aluno;
    } else {
      _alunos.add(aluno);
    }
    _alunos.sort(
      (a, b) => a.nomeCompleto.toLowerCase().compareTo(
            b.nomeCompleto.toLowerCase(),
          ),
    );
    notifyListeners();
    await _executarNaNuvem(() async {
      await _cloud.upsertAluno(aluno);
      _alunosConhecidosNuvem.add(aluno.id);
    });
  }

  Future<void> excluirAluno(String alunoId) async {
    await _repository.excluirAluno(alunoId);
    _alunos.removeWhere((a) => a.id == alunoId);
    _frequencias.removeWhere((f) => f.alunoId == alunoId);
    _alunosConhecidosNuvem.remove(alunoId);
    notifyListeners();
    await _executarNaNuvem(() => _cloud.deleteAluno(alunoId));
  }

  // --- Encontros e Frequência ---

  List<Encontro> encontrosPorMesTurma({
    required int ano,
    required int mes,
    required Turma turma,
  }) {
    final list = _encontros
        .where(
          (e) => e.turma == turma && e.data.year == ano && e.data.month == mes,
        )
        .toList();
    list.sort((a, b) => a.data.compareTo(b.data));
    return list;
  }

  Future<Encontro> criarOuAtualizarEncontro(Encontro encontro) async {
    await _repository.salvarEncontro(encontro);
    final idx = _encontros.indexWhere((e) => e.id == encontro.id);
    if (idx >= 0) {
      _encontros[idx] = encontro;
    } else {
      _encontros.add(encontro);
    }
    _encontros.sort((a, b) => b.data.compareTo(a.data));
    notifyListeners();
    await _executarNaNuvem(() async {
      await _cloud.upsertEncontro(encontro);
      _encontrosConhecidosNuvem.add(encontro.id);
    });
    return encontro;
  }

  Future<void> excluirEncontro(String encontroId) async {
    await _repository.excluirEncontro(encontroId);
    _encontros.removeWhere((e) => e.id == encontroId);
    _frequencias.removeWhere((f) => f.encontroId == encontroId);
    _encontrosConhecidosNuvem.remove(encontroId);
    notifyListeners();
    await _executarNaNuvem(() => _cloud.deleteEncontro(encontroId));
  }

  RegistroFrequencia? obterFrequencia(String encontroId, String alunoId) {
    final chave = '$encontroId::$alunoId';
    for (final f in _frequencias) {
      if (f.id == chave) return f;
    }
    return null;
  }

  Future<RegistroFrequencia> registrarFrequencia({
    required String encontroId,
    required String alunoId,
    required StatusPresenca status,
    int? cartoesVerdes,
    String? observacao,
    String? horaEntrada,
    String? horaSaida,
    bool limparHorarios = false,
  }) async {
    final existente = obterFrequencia(encontroId, alunoId);

    String? entradaFinal;
    String? saidaFinal;

    if (limparHorarios || status != StatusPresenca.presente) {
      entradaFinal = null;
      saidaFinal = null;
    } else {
      entradaFinal = horaEntrada ??
          existente?.horaEntrada ??
          DateTime.now().toIso8601String();
      saidaFinal = horaSaida ?? existente?.horaSaida;
    }

    final novo = RegistroFrequencia(
      id: '$encontroId::$alunoId',
      encontroId: encontroId,
      alunoId: alunoId,
      status: status,
      cartoesVerdes: cartoesVerdes ?? existente?.cartoesVerdes ?? 0,
      observacao: observacao ?? existente?.observacao ?? '',
      horaEntrada: entradaFinal,
      horaSaida: saidaFinal,
    );
    await _repository.salvarFrequencia(novo);
    final idx = _frequencias.indexWhere((f) => f.id == novo.id);
    if (idx >= 0) {
      _frequencias[idx] = novo;
    } else {
      _frequencias.add(novo);
    }
    notifyListeners();
    await _executarNaNuvem(() async {
      await _cloud.upsertFrequencia(novo);
      _frequenciasConhecidasNuvem.add(novo.id);
    });
    return novo;
  }

  /// Registra horário de saída individual de um aluno presente.
  Future<RegistroFrequencia> registrarSaidaIndividual({
    required String encontroId,
    required String alunoId,
  }) async {
    final existente = obterFrequencia(encontroId, alunoId);
    final agoraIso = DateTime.now().toIso8601String();
    return registrarFrequencia(
      encontroId: encontroId,
      alunoId: alunoId,
      status: StatusPresenca.presente,
      cartoesVerdes: existente?.cartoesVerdes ?? 0,
      observacao: existente?.observacao ?? '',
      horaEntrada: existente?.horaEntrada ?? agoraIso,
      horaSaida: agoraIso,
    );
  }

  /// Registra horário de saída em lote para todos os alunos presentes sem saída neste encontro.
  Future<List<Aluno>> registrarSaidaEmLote({
    required String encontroId,
    required List<Aluno> alunosDaTurma,
  }) async {
    final agoraIso = DateTime.now().toIso8601String();
    final liberados = <Aluno>[];

    for (final aluno in alunosDaTurma) {
      final reg = obterFrequencia(encontroId, aluno.id);
      if (reg != null &&
          reg.status == StatusPresenca.presente &&
          reg.horaSaida == null) {
        await registrarFrequencia(
          encontroId: encontroId,
          alunoId: aluno.id,
          status: StatusPresenca.presente,
          cartoesVerdes: reg.cartoesVerdes,
          observacao: reg.observacao,
          horaEntrada: reg.horaEntrada ?? agoraIso,
          horaSaida: agoraIso,
        );
        liberados.add(aluno);
      }
    }
    return liberados;
  }

  Future<void> alterarCartoesVerdes({
    required String encontroId,
    required String alunoId,
    required int delta,
  }) async {
    final existente = obterFrequencia(encontroId, alunoId);
    final atual = existente?.cartoesVerdes ?? 0;
    final proximo = (atual + delta).clamp(0, 99);
    await registrarFrequencia(
      encontroId: encontroId,
      alunoId: alunoId,
      status: existente?.status ?? StatusPresenca.presente,
      cartoesVerdes: proximo,
      observacao: existente?.observacao ?? '',
    );
  }

  int totalCartoesVerdesAluno(String alunoId, {int? ano, int? mes}) {
    final encontrosIds = (ano != null && mes != null)
        ? _encontros
            .where((e) => e.data.year == ano && e.data.month == mes)
            .map((e) => e.id)
            .toSet()
        : null;

    int total = 0;
    for (final f in _frequencias) {
      if (f.alunoId != alunoId) continue;
      if (encontrosIds != null && !encontrosIds.contains(f.encontroId)) {
        continue;
      }
      total += f.cartoesVerdes;
    }
    return total;
  }

  int estrelasParaCarteirinha(Aluno aluno) {
    if (aluno.estrelasCarteirinhaManual >= 0) {
      return aluno.estrelasCarteirinhaManual.clamp(0, 5);
    }
    final cartoes = totalCartoesVerdesAluno(aluno.id);
    return cartoes.clamp(0, 5);
  }

  int totalPresencasAluno(String alunoId) {
    return _frequencias
        .where((f) => f.alunoId == alunoId && f.status == StatusPresenca.presente)
        .length;
  }

  int totalFaltasAluno(String alunoId) {
    return _frequencias
        .where((f) => f.alunoId == alunoId && f.status == StatusPresenca.falta)
        .length;
  }

  /// Retorna o encontro da turma na data informada (ou cria automaticamente).
  Future<Encontro> obterOuCriarEncontroDoDia({
    required Turma turma,
    required DateTime data,
  }) async {
    for (final e in _encontros) {
      if (e.turma == turma &&
          e.data.year == data.year &&
          e.data.month == data.month &&
          e.data.day == data.day) {
        return e;
      }
    }
    final novo = Encontro(
      id: 'enc_${DateTime.now().microsecondsSinceEpoch}',
      data: DateTime(data.year, data.month, data.day),
      turma: turma,
      monitores: nomeExibicaoMonitor,
      temaPedagogico: cronogramaDoMes(data.month).temaGerador,
    );
    return criarOuAtualizarEncontro(novo);
  }

  /// Busca a frequência registrada do aluno na data informada (se houver encontro).
  RegistroFrequencia? obterFrequenciaDoDia({
    required Aluno aluno,
    required DateTime data,
  }) {
    for (final e in _encontros) {
      if (e.turma == aluno.turma &&
          e.data.year == data.year &&
          e.data.month == data.month &&
          e.data.day == data.day) {
        return obterFrequencia(e.id, aluno.id);
      }
    }
    return null;
  }

  /// Marca presença (entrada) manual de um aluno cadastrado na data do treino.
  Future<RegistroFrequencia> marcarEntradaManual({
    required Aluno aluno,
    required DateTime data,
  }) async {
    final encontro = await obterOuCriarEncontroDoDia(
      turma: aluno.turma,
      data: data,
    );
    final existente = obterFrequencia(encontro.id, aluno.id);
    return registrarFrequencia(
      encontroId: encontro.id,
      alunoId: aluno.id,
      status: StatusPresenca.presente,
      cartoesVerdes: existente?.cartoesVerdes ?? 0,
      observacao: existente?.observacao ?? '',
      horaEntrada: existente?.horaEntrada ?? DateTime.now().toIso8601String(),
      horaSaida: existente?.horaSaida,
    );
  }

  /// Marca saída manual de um aluno cadastrado na data do treino.
  Future<RegistroFrequencia> marcarSaidaManual({
    required Aluno aluno,
    required DateTime data,
  }) async {
    final encontro = await obterOuCriarEncontroDoDia(
      turma: aluno.turma,
      data: data,
    );
    return registrarSaidaIndividual(
      encontroId: encontro.id,
      alunoId: aluno.id,
    );
  }

  /// Registra entrada ou saída automaticamente a partir do QR Code da carteirinha.
  Future<ResultadoQrPresenca> registrarPresencaViaQr(
    String codigoLido, {
    Encontro? encontroPreferencial,
    bool modoSaida = false,
  }) async {
    final alunoId = QrPresencaService.extrairAlunoId(codigoLido);
    if (alunoId == null) {
      return const ResultadoQrPresenca(
        sucesso: false,
        mensagem: 'QR Code inválido ou vazio.',
      );
    }

    final aluno = buscarAlunoPorId(alunoId);
    if (aluno == null) {
      return const ResultadoQrPresenca(
        sucesso: false,
        mensagem: 'Atleta não encontrado neste aparelho. Verifique o cadastro.',
      );
    }

    Encontro alvo;
    if (encontroPreferencial != null &&
        encontroPreferencial.turma == aluno.turma) {
      alvo = encontroPreferencial;
    } else {
      final hoje = DateTime.now();
      Encontro? existenteHoje;
      for (final e in _encontros) {
        if (e.turma == aluno.turma &&
            e.data.year == hoje.year &&
            e.data.month == hoje.month &&
            e.data.day == hoje.day) {
          existenteHoje = e;
          break;
        }
      }
      if (existenteHoje != null) {
        alvo = existenteHoje;
      } else {
        final novo = Encontro(
          id: 'enc_${DateTime.now().microsecondsSinceEpoch}',
          data: DateTime(hoje.year, hoje.month, hoje.day),
          turma: aluno.turma,
          monitores: encontroPreferencial?.monitores ?? '',
          temaPedagogico: cronogramaDoMes(hoje.month).temaGerador,
        );
        alvo = await criarOuAtualizarEncontro(novo);
      }
    }

    final regAtual = obterFrequencia(alvo.id, aluno.id);

    if (modoSaida) {
      final atualizado = await registrarSaidaIndividual(
        encontroId: alvo.id,
        alunoId: aluno.id,
      );
      final horaSai = atualizado.horaSaidaFormatada ?? '';
      return ResultadoQrPresenca(
        sucesso: true,
        ehSaida: true,
        aluno: aluno,
        encontro: alvo,
        registro: atualizado,
        mensagem: 'Saída registrada às $horaSai (${aluno.turma.label})!',
      );
    }

    if (regAtual?.status == StatusPresenca.presente) {
      final horaEnt = regAtual?.horaEntradaFormatada;
      return ResultadoQrPresenca(
        sucesso: true,
        jaPresente: true,
        aluno: aluno,
        encontro: alvo,
        registro: regAtual,
        mensagem: horaEnt != null
            ? '${aluno.nomeCompleto} já deu entrada às $horaEnt!'
            : '${aluno.nomeCompleto} já estava marcado(a) como Presente!',
      );
    }

    final salvo = await registrarFrequencia(
      encontroId: alvo.id,
      alunoId: aluno.id,
      status: StatusPresenca.presente,
    );
    final horaEnt = salvo.horaEntradaFormatada ?? '';

    return ResultadoQrPresenca(
      sucesso: true,
      jaPresente: false,
      aluno: aluno,
      encontro: alvo,
      registro: salvo,
      mensagem: 'Entrada registrada às $horaEnt na folha ${aluno.turma.label}!',
    );
  }

  // --- Cronograma ---

  CronogramaMes cronogramaDoMes(int mes) {
    return _cronograma.firstWhere(
      (c) => c.mes == mes,
      orElse: () => kCronogramaAnualPadrao[(mes - 1).clamp(0, 11)],
    );
  }

  Future<void> salvarCronogramaMes(CronogramaMes item) async {
    await _repository.salvarCronogramaMes(item);
    final idx = _cronograma.indexWhere((c) => c.mes == item.mes);
    if (idx >= 0) {
      _cronograma[idx] = item;
    } else {
      _cronograma.add(item);
    }
    _cronograma.sort((a, b) => a.mes.compareTo(b.mes));
    notifyListeners();
    await _executarNaNuvem(() => _cloud.upsertCronogramaMes(item));
  }

  // --- Materiais da Escola (Bolas, Coletes, Redes, Cones) ---

  Future<void> salvarMaterial(MaterialItem item) async {
    final atualizado = item.copyWith(atualizadoEm: DateTime.now());
    await _repository.salvarMaterial(atualizado);
    final idx = _materiais.indexWhere((m) => m.id == atualizado.id);
    if (idx >= 0) {
      _materiais[idx] = atualizado;
    } else {
      _materiais.add(atualizado);
    }
    _materiais.sort((a, b) {
      final cmpCat = a.categoria.codigo.compareTo(b.categoria.codigo);
      if (cmpCat != 0) return cmpCat;
      return a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
    });
    notifyListeners();
    await _executarNaNuvem(() async {
      await _cloud.upsertMaterial(atualizado);
      _materiaisConhecidosNuvem.add(atualizado.id);
    });
  }

  Future<void> excluirMaterial(String materialId) async {
    await _repository.excluirMaterial(materialId);
    _materiais.removeWhere((m) => m.id == materialId);
    _materiaisConhecidosNuvem.remove(materialId);
    notifyListeners();
    await _executarNaNuvem(() => _cloud.deleteMaterial(materialId));
  }

  Future<void> alterarUsoMaterial(MaterialItem item, int delta) async {
    final novoEmUso = (item.quantidadeEmUso + delta).clamp(
      0,
      item.quantidadeTotal,
    );
    if (novoEmUso == item.quantidadeEmUso) return;
    await salvarMaterial(item.copyWith(quantidadeEmUso: novoEmUso));
  }

  Future<void> devolverTodosMateriais() async {
    final emUso = _materiais.where((m) => m.quantidadeEmUso > 0).toList();
    for (final item in emUso) {
      await salvarMaterial(item.copyWith(quantidadeEmUso: 0));
    }
  }

  Future<void> carregarKitPadraoMateriais() async {
    final agora = DateTime.now();
    final kit = [
      MaterialItem(
        id: 'mat_bola_sub7',
        nome: 'Bolas de Futebol Infantil',
        categoria: CategoriaMaterial.bolas,
        quantidadeTotal: 6,
        corTamanho: 'Tamanho Nº 4 / Futsal',
        localGuarda: 'Armário da Quadra',
        estado: EstadoMaterial.bom,
        atualizadoEm: agora,
      ),
      MaterialItem(
        id: 'mat_colete_verde',
        nome: 'Coletes Verdes',
        categoria: CategoriaMaterial.coletes,
        quantidadeTotal: 12,
        corTamanho: 'Verde — Infantil/Juvenil',
        localGuarda: 'Armário da Quadra',
        estado: EstadoMaterial.bom,
        atualizadoEm: agora,
      ),
      MaterialItem(
        id: 'mat_colete_amarelo',
        nome: 'Coletes Amarelos',
        categoria: CategoriaMaterial.coletes,
        quantidadeTotal: 12,
        corTamanho: 'Amarelo — Infantil/Juvenil',
        localGuarda: 'Armário da Quadra',
        estado: EstadoMaterial.bom,
        atualizadoEm: agora,
      ),
      MaterialItem(
        id: 'mat_redes',
        nome: 'Redes das Traves',
        categoria: CategoriaMaterial.redes,
        quantidadeTotal: 2,
        corTamanho: 'Par Trave Futsal / Society',
        localGuarda: 'Instaladas na Quadra',
        estado: EstadoMaterial.bom,
        atualizadoEm: agora,
      ),
      MaterialItem(
        id: 'mat_cones',
        nome: 'Cones e Pratinhos de Treino',
        categoria: CategoriaMaterial.cones,
        quantidadeTotal: 20,
        corTamanho: 'Coloridos',
        localGuarda: 'Armário da Quadra',
        estado: EstadoMaterial.bom,
        atualizadoEm: agora,
      ),
      MaterialItem(
        id: 'mat_bomba',
        nome: 'Bomba de Encher Bola + Agulhas',
        categoria: CategoriaMaterial.outros,
        quantidadeTotal: 1,
        corTamanho: 'Manual',
        localGuarda: 'Mochila do Monitor',
        estado: EstadoMaterial.bom,
        atualizadoEm: agora,
      ),
    ];

    for (final item in kit) {
      await salvarMaterial(item);
    }
  }

  // --- Backup / Restauração ---

  Future<String> exportarBackupJson() async {
    final mapa = await _repository.exportarBackup();
    return const JsonEncoder.withIndent('  ').convert(mapa);
  }

  Future<void> importarBackupJson(String jsonStr) async {
    final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
    await _repository.importarBackup(decoded);
    await _recarregarLocal();
    notifyListeners();
    if (_cloud.autenticado) {
      await sincronizarComNuvem(forcarEnvioLocais: true);
    }
  }

  // --- Dados de exemplo (para testar rapidamente) ---

  /// Primeira visita à demonstração da WR: já abre com atletas e chamadas.
  Future<void> _semearDemoWr(SharedPreferences prefs) async {
    const chave = 'semeada_v1';
    if (prefs.getBool(chave) ?? false) return;
    final agora = DateTime.now();
    final (encontros, registros) = DemoWr.chamadas(agora);
    await _repository.importarBackup({
      'alunos': DemoWr.alunos(agora).map((e) => e.toMap()).toList(),
      'encontros': encontros.map((e) => e.toMap()).toList(),
      'frequencias': registros.map((e) => e.toMap()).toList(),
    });
    await _recarregarLocal();
    await carregarKitPadraoMateriais();
    await prefs.setBool(chave, true);
  }

  Future<void> carregarDadosDemonstracao() async {
    final agora = DateTime.now();
    if (Marca.wr) {
      for (final aluno in DemoWr.alunos(agora)) {
        await salvarAluno(aluno);
      }
      return;
    }
    final exemplos = [
      Aluno(
        id: 'demo_1',
        nomeCompleto: 'Lucas Gabriel Silva',
        dataNascimento: DateTime(agora.year - 6, 4, 15),
        turma: Turma.sub7,
        blocoApto: 'Bloco B / Apto 204',
        escola: 'E.M. Flor do Ananin',
        serieTurno: '1º Ano / Manhã',
        tamanhoCamisa: 'P',
        responsavelNome: 'Mariana Silva',
        responsavelParentesco: 'Mãe',
        whatsapp: '(91) 98888-1111',
        endereco: 'Condomínio Flor do Ananin, Bloco B, Apto 204',
        bairro: 'Ananindeua',
        temAlergia: true,
        qualAlergia: 'Amendoim',
        acompanhanteNome: 'Carlos Silva',
        acompanhanteParentesco: 'Pai',
        autorizaTreinosJogos: true,
        autorizaFotosVideos: true,
        emergenciaNome: 'Carlos Silva',
        emergenciaTelefone: '(91) 98888-2222',
        criadoEm: agora,
      ),
      Aluno(
        id: 'demo_2',
        nomeCompleto: 'Sofia Mendonça Costa',
        dataNascimento: DateTime(agora.year - 9, 8, 22),
        turma: Turma.sub11,
        blocoApto: 'Bloco A / Apto 102',
        escola: 'Colégio Nazaré',
        serieTurno: '4º Ano / Tarde',
        tamanhoCamisa: 'M',
        jogouOutraEscolinha: true,
        ondeJogou: 'Escolinha da Praça',
        responsavelNome: 'Roberto Costa',
        responsavelParentesco: 'Pai',
        whatsapp: '(91) 98777-3333',
        endereco: 'Condomínio Flor do Ananin, Bloco A, Apto 102',
        bairro: 'Ananindeua',
        autorizaTreinosJogos: true,
        autorizaFotosVideos: false,
        emergenciaNome: 'Ana Costa',
        emergenciaTelefone: '(91) 98777-4444',
        criadoEm: agora,
      ),
      Aluno(
        id: 'demo_3',
        nomeCompleto: 'Pedro Henrique Oliveira',
        dataNascimento: DateTime(agora.year - 13, 2, 10),
        turma: Turma.sub14,
        blocoApto: 'Bloco C / Apto 301',
        escola: 'E.E. Pará Educador',
        serieTurno: '8º Ano / Manhã',
        tamanhoCamisa: 'G',
        responsavelNome: 'Dona Lúcia Oliveira',
        responsavelParentesco: 'Avó/Avô',
        whatsapp: '(91) 98666-5555',
        endereco: 'Condomínio Flor do Ananin, Bloco C, Apto 301',
        bairro: 'Ananindeua',
        temAsmaCoracaoConvulsao: true,
        qualAsmaCoracaoConvulsao: 'Asma leve (usa bombinha)',
        cuidadoEspecial: 'Pausas para hidratação em dias quentes',
        tipoSanguineo: 'O+',
        acompanhanteNome: 'Dona Lúcia',
        acompanhanteParentesco: 'Avó',
        autorizaTreinosJogos: true,
        autorizaFotosVideos: true,
        emergenciaNome: 'João Oliveira',
        emergenciaTelefone: '(91) 98666-6666',
        criadoEm: agora,
      ),
    ];

    for (final aluno in exemplos) {
      await salvarAluno(aluno);
    }

    final temaAtual = cronogramaDoMes(agora.month).temaGerador;
    final encontroDemo = Encontro(
      id: 'demo_enc_${agora.year}_${agora.month}_1',
      data: DateTime(agora.year, agora.month, agora.day),
      turma: Turma.sub7,
      monitores: 'Prof. Dagoberto / Pais Voluntários',
      temaPedagogico: temaAtual,
    );
    await criarOuAtualizarEncontro(encontroDemo);
    await registrarFrequencia(
      encontroId: encontroDemo.id,
      alunoId: 'demo_1',
      status: StatusPresenca.presente,
      cartoesVerdes: 3,
      observacao: 'Ajudou a recolher as bolas no final do treino.',
    );
  }
}
