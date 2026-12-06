import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/aluno.dart';
import '../models/cronograma_mes.dart';
import '../models/encontro.dart';
import '../models/material_item.dart';
import '../models/papel_usuario.dart';

class CloudSyncService {
  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static const String _kPrefUrl = 'flor_ananin_supabase_url_v1';
  static const String _kPrefKey = 'flor_ananin_supabase_anon_key_v1';

  bool _inicializado = false;
  bool _realtimeConectado = false;
  String _urlAtiva = '';
  String _anonKeyAtiva = '';
  RealtimeChannel? _canalRealtime;
  VoidCallback? _onMudancaRemota;

  bool get configurado =>
      _urlAtiva.trim().isNotEmpty && _anonKeyAtiva.trim().isNotEmpty;

  bool get configuradoPorBuild =>
      limparSegredo(_envUrl).isNotEmpty &&
      limparSegredo(_envAnonKey).isNotEmpty;

  /// Remove espaços, quebras de linha e aspas acidentais de segredos de build.
  static String limparSegredo(String raw) {
    var s = raw.trim();
    while (s.length >= 2 &&
        ((s.startsWith('"') && s.endsWith('"')) ||
            (s.startsWith("'") && s.endsWith("'")))) {
      s = s.substring(1, s.length - 1).trim();
    }
    return s;
  }

  /// Traduz exceções reais do Supabase Auth / rede em mensagens claras ao monitor.
  static String descreverErroAutenticacao(Object erro) {
    if (erro is TimeoutException) {
      return 'Tempo limite excedido ao conectar ao servidor. Verifique sua internet e tente novamente.';
    }
    if (erro is StateError) {
      return erro.message;
    }

    String? statusCode;
    String mensagemOriginal = erro.toString();

    if (erro is AuthException) {
      statusCode = erro.statusCode;
      mensagemOriginal = erro.message;
    } else if (mensagemOriginal.startsWith('Exception: ')) {
      mensagemOriginal = mensagemOriginal.substring('Exception: '.length);
    }

    final lower = mensagemOriginal.toLowerCase();

    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials') ||
        lower.contains('invalid_grant')) {
      return 'E-mail ou senha incorretos. Confira os dados digitados e tente novamente.';
    }

    if (lower.contains('email not confirmed') ||
        lower.contains('email_not_confirmed')) {
      return 'Este e-mail ainda não foi confirmado no Supabase. Ative "Auto Confirm User" para o monitor.';
    }

    if (lower.contains('user not found') || lower.contains('user_not_found')) {
      return 'Usuário não encontrado. Verifique se o e-mail está cadastrado no Supabase.';
    }

    if (lower.contains('already registered') ||
        lower.contains('user_already_exists') ||
        lower.contains('already exists')) {
      return 'Este e-mail já possui conta cadastrada. Use a aba "Entrar" para acessar.';
    }

    if (lower.contains('password should be at least') ||
        lower.contains('weak_password')) {
      return 'A senha precisa ter pelo menos 6 caracteres.';
    }

    if (lower.contains('signups not allowed') ||
        lower.contains('signup_disabled')) {
      return 'O cadastro de novas contas está desativado no Supabase. Peça ao administrador para habilitar "Allow new users to sign up".';
    }

    if (lower.contains('invalid api key') ||
        lower.contains('no api key') ||
        lower.contains('apikey') ||
        statusCode == '401' ||
        (lower.contains('401') && lower.contains('unauthorized'))) {
      return 'Chave do Supabase inválida ou de outro projeto (erro 401). Verifique o Secret SUPABASE_ANON_KEY no GitHub e gere um novo build.';
    }

    if (lower.contains('too many requests') ||
        lower.contains('rate limit') ||
        statusCode == '429') {
      return 'Muitas tentativas em sequência. Aguarde alguns instantes e tente novamente.';
    }

    if (lower.contains('failed host lookup') ||
        lower.contains('socketexception') ||
        lower.contains('failed to fetch') ||
        lower.contains('xmlhttprequest') ||
        lower.contains('clientexception') ||
        lower.contains('network') ||
        lower.contains('connection refused') ||
        lower.contains('connection reset')) {
      return 'Sem conexão com a internet ou servidor inacessível. Verifique sua rede e tente novamente.';
    }

    final sufixoCodigo =
        (statusCode != null && statusCode.isNotEmpty) ? ' (código $statusCode)' : '';
    return 'Não foi possível entrar$sufixoCodigo: $mensagemOriginal';
  }

  String get urlAtiva => _urlAtiva;
  String get anonKeyAtiva => _anonKeyAtiva;

  SupabaseClient? get _client =>
      _inicializado ? Supabase.instance.client : null;

  bool get autenticado => _client?.auth.currentUser != null;

  String? get userId => _client?.auth.currentUser?.id;

  String? get emailMonitor => _client?.auth.currentUser?.email;

  String? get nomeMonitorMetadados {
    final meta = _client?.auth.currentUser?.userMetadata;
    if (meta == null) return null;
    for (final key in ['nome', 'name', 'full_name', 'display_name']) {
      final v = meta[key];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  Future<void> inicializar() async {
    final prefs = await SharedPreferences.getInstance();
    final urlPref = prefs.getString(_kPrefUrl) ?? '';
    final keyPref = prefs.getString(_kPrefKey) ?? '';

    final envUrl = limparSegredo(_envUrl);
    final envKey = limparSegredo(_envAnonKey);

    _urlAtiva = envUrl.isNotEmpty ? envUrl : limparSegredo(urlPref);
    _anonKeyAtiva = envKey.isNotEmpty ? envKey : limparSegredo(keyPref);

    if (!configurado || _inicializado) return;

    try {
      await Supabase.initialize(
        url: _urlAtiva,
        anonKey: _anonKeyAtiva,
      );
      _inicializado = true;
    } catch (e) {
      debugPrint('Erro ao inicializar Supabase: $e');
    }
  }

  Future<void> salvarConfiguracaoManual({
    required String url,
    required String anonKey,
  }) async {
    final limpaUrl = limparSegredo(url);
    final limpaKey = limparSegredo(anonKey);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefUrl, limpaUrl);
    await prefs.setString(_kPrefKey, limpaKey);

    _urlAtiva = limpaUrl;
    _anonKeyAtiva = limpaKey;

    if (configurado && !_inicializado) {
      await Supabase.initialize(url: _urlAtiva, anonKey: _anonKeyAtiva);
      _inicializado = true;
    }
  }

  Future<void> entrar({
    required String email,
    required String senha,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError(
        'Nuvem não configurada. Informe a URL e a Anon Key do Supabase.',
      );
    }
    await client.auth
        .signInWithPassword(
          email: email.trim(),
          password: senha,
        )
        .timeout(const Duration(seconds: 15));
  }

  /// Cria conta própria de Pai/Responsável.
  /// Retorna `true` se o usuário já entrou com sessão ativa imediata, ou `false`
  /// se o Supabase exigiu confirmação do e-mail antes do primeiro login.
  Future<bool> cadastrarResponsavel({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError(
        'Nuvem não configurada. Informe a URL e a Anon Key do Supabase.',
      );
    }
    final res = await client.auth
        .signUp(
          email: email.trim(),
          password: senha,
          data: {'nome': nome.trim()},
        )
        .timeout(const Duration(seconds: 15));
    return res.session != null;
  }

  /// Consulta o nível de acesso (`monitor` ou `responsavel`) do usuário logado.
  Future<PapelUsuario> buscarPapelUsuario() async {
    final client = _client;
    final uid = userId;
    if (client == null || uid == null) return PapelUsuario.monitor;

    try {
      await garantirSessaoValida();
      final row = await client
          .from('perfis')
          .select('papel')
          .eq('user_id', uid)
          .maybeSingle()
          .timeout(const Duration(seconds: 12));

      if (row != null) {
        return PapelUsuario.fromCodigo(row['papel'] as String?);
      }

      // Garante registro padrão como 'responsavel' se a trigger ainda não criou
      try {
        await client.from('perfis').insert({
          'user_id': uid,
          'email': emailMonitor ?? '',
          'nome': nomeMonitorMetadados ?? '',
          'papel': PapelUsuario.responsavel.codigo,
        });
      } catch (_) {}
      return PapelUsuario.responsavel;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      // Compatibilidade: se a tabela perfis ainda não foi criada no Supabase,
      // mantém os monitores atuais funcionando sem travar o app.
      if (msg.contains('42p01') ||
          msg.contains('could not find the table') ||
          msg.contains('does not exist')) {
        debugPrint('Tabela perfis ainda não criada no Supabase: $e');
        return PapelUsuario.monitor;
      }
      debugPrint('Erro ao consultar papel do usuário: $e');
      return PapelUsuario.responsavel;
    }
  }

  Future<List<PerfilUsuario>> listarPerfis() async {
    final client = _client;
    if (client == null || !autenticado) return const [];
    final rows = await _comRetry<List<Map<String, dynamic>>>(
      () => client.from('perfis').select().order('created_at'),
    );
    return rows.map(PerfilUsuario.fromMap).toList();
  }

  Future<void> atualizarPapelUsuario({
    required String userId,
    required PapelUsuario papel,
  }) async {
    final client = _client;
    if (client == null || !autenticado) return;
    await _comRetry(
      () => client
          .from('perfis')
          .update({'papel': papel.codigo})
          .eq('user_id', userId),
    );
  }

  Future<void> sair() async {
    await pararRealtime();
    await _client?.auth.signOut();
  }

  /// Garante que o token JWT do Supabase esteja válido antes de consultar/gravar.
  Future<void> garantirSessaoValida({bool forcarRefresh = false}) async {
    final client = _client;
    if (client == null) return;
    final session = client.auth.currentSession;
    if (session == null) return;

    final expiraEm = session.expiresAt;
    final agoraSeg = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final pertoDeExpirar = expiraEm != null && (expiraEm - agoraSeg) < 90;

    if (forcarRefresh || session.isExpired || pertoDeExpirar) {
      try {
        await client.auth.refreshSession().timeout(
              const Duration(seconds: 12),
            );
      } catch (e) {
        debugPrint('Aviso ao renovar sessão Supabase: $e');
      }
    }
  }

  /// Executa operação na nuvem com timeout e 1 retry automático
  /// (inclusive renovando o JWT se retornar erro de autenticação/expiração).
  Future<T> _comRetry<T>(Future<T> Function() operacao) async {
    await garantirSessaoValida();
    try {
      return await operacao().timeout(const Duration(seconds: 15));
    } catch (e) {
      final texto = e.toString().toLowerCase();
      final ehJwtExpirado = texto.contains('jwt') ||
          texto.contains('401') ||
          texto.contains('unauthorized') ||
          texto.contains('expired');
      if (ehJwtExpirado) {
        await garantirSessaoValida(forcarRefresh: true);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 1200));
      }
      return operacao().timeout(const Duration(seconds: 15));
    }
  }

  bool _ultimoRealtimeMonitor = true;

  void iniciarRealtime(
    VoidCallback onMudancaRemota, {
    bool ehMonitor = true,
  }) {
    _onMudancaRemota = onMudancaRemota;
    _ultimoRealtimeMonitor = ehMonitor;
    final client = _client;
    if (client == null || !autenticado) return;
    if (_canalRealtime != null && _realtimeConectado) return;

    // Se havia canal quebrado/desconectado, limpa antes de recriar
    if (_canalRealtime != null) {
      try {
        client.removeChannel(_canalRealtime!);
      } catch (_) {}
      _canalRealtime = null;
      _realtimeConectado = false;
    }

    final canal = client.channel(
      'flor_ananin_realtime_${DateTime.now().millisecondsSinceEpoch}',
    );
    final tabelas = ehMonitor
        ? const [
            'alunos',
            'encontros',
            'frequencias',
            'cronograma',
            'materiais',
            'configuracoes',
          ]
        : const [
            'alunos',
            'encontros',
            'frequencias',
            'cronograma',
            'configuracoes',
          ];
    for (final tabela in tabelas) {
      canal.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: tabela,
        callback: (_) => onMudancaRemota(),
      );
    }
    canal.subscribe((status, error) {
      if (status == RealtimeSubscribeStatus.subscribed) {
        _realtimeConectado = true;
      } else if (status == RealtimeSubscribeStatus.closed ||
          status == RealtimeSubscribeStatus.channelError ||
          status == RealtimeSubscribeStatus.timedOut) {
        _realtimeConectado = false;
      }
    });
    _canalRealtime = canal;
  }

  void garantirRealtimeAtivo() {
    final cb = _onMudancaRemota;
    if (cb != null && autenticado && !_realtimeConectado) {
      iniciarRealtime(cb, ehMonitor: _ultimoRealtimeMonitor);
    }
  }

  Future<void> pararRealtime() async {
    final canal = _canalRealtime;
    final client = _client;
    _canalRealtime = null;
    _realtimeConectado = false;
    if (canal != null && client != null) {
      try {
        await client.removeChannel(canal);
      } catch (_) {}
    }
  }

  /// Busca somente dados públicos não pessoais (próximo treino e tema do mês)
  /// para exibir na página inicial pública antes do login.
  Future<Map<String, dynamic>?> baixarDadosPublicos() async {
    final client = _client;
    if (client == null) return null;

    final resultado = <String, dynamic>{};
    try {
      final configs = await client
          .from('configuracoes')
          .select()
          .timeout(const Duration(seconds: 10));
      resultado['configuracoes'] = configs;
    } catch (e) {
      debugPrint('Leitura pública de configuracoes indisponível: $e');
    }

    try {
      final cron = await client
          .from('cronograma')
          .select()
          .timeout(const Duration(seconds: 10));
      resultado['cronograma'] = cron;
    } catch (e) {
      debugPrint('Leitura pública de cronograma indisponível: $e');
    }

    return resultado.isEmpty ? null : resultado;
  }

  Future<Map<String, dynamic>?> baixarTudoDaNuvem({
    bool ehMonitor = true,
  }) async {
    final client = _client;
    if (client == null || !autenticado) return null;

    return _comRetry(() async {
      final resultado = <String, dynamic>{};

      if (ehMonitor) {
        // Executa as consultas principais em paralelo (muito mais rápido no 4G)
        final resultados = await Future.wait<List<Map<String, dynamic>>>([
          client.from('alunos').select(),
          client.from('encontros').select(),
          client.from('frequencias').select(),
          client.from('cronograma').select(),
        ]);

        resultado['alunos'] = resultados[0];
        resultado['encontros'] = resultados[1];
        resultado['frequencias'] = resultados[2];
        resultado['cronograma'] = resultados[3];

        // Busca materiais de forma segura (não quebra o resto se a tabela ainda não foi criada)
        try {
          final materiais = await client.from('materiais').select();
          resultado['materiais'] = materiais;
        } catch (e) {
          debugPrint('Tabela materiais ainda não disponível na nuvem: $e');
        }
      } else {
        // Área dos Responsáveis: busca somente seus filhos + frequência deles (filtrados por RLS) + cronograma
        final resultados = await Future.wait<List<Map<String, dynamic>>>([
          client.from('alunos').select(),
          client.from('cronograma').select(),
        ]);
        resultado['alunos'] = resultados[0];
        resultado['cronograma'] = resultados[1];

        try {
          final freqEnc = await Future.wait<List<Map<String, dynamic>>>([
            client.from('frequencias').select(),
            client.from('encontros').select(),
          ]);
          resultado['frequencias'] = freqEnc[0];
          resultado['encontros'] = freqEnc[1];
        } catch (e) {
          debugPrint(
            'Leitura de frequência dos filhos ainda não habilitada no RLS: $e',
          );
        }
      }

      // Busca configurações compartilhadas (ex.: próximo treino) de forma segura
      try {
        final configs = await client.from('configuracoes').select();
        resultado['configuracoes'] = configs;
      } catch (e) {
        debugPrint('Tabela configuracoes ainda não disponível na nuvem: $e');
      }

      return resultado;
    });
  }

  Future<void> enviarTudoParaNuvem({
    required List<Aluno> alunos,
    required List<Encontro> encontros,
    required List<RegistroFrequencia> frequencias,
    required List<CronogramaMes> cronograma,
    List<MaterialItem> materiais = const [],
  }) async {
    final client = _client;
    if (client == null || !autenticado) return;

    await _comRetry(() async {
      if (alunos.isNotEmpty) {
        await client
            .from('alunos')
            .upsert(alunos.map((e) => e.toCloudMap()).toList());
      }
      if (encontros.isNotEmpty) {
        await client
            .from('encontros')
            .upsert(encontros.map((e) => e.toMap()).toList());
      }
      if (frequencias.isNotEmpty) {
        await client
            .from('frequencias')
            .upsert(frequencias.map((e) => e.toMap()).toList());
      }
      if (cronograma.isNotEmpty) {
        await client
            .from('cronograma')
            .upsert(cronograma.map((e) => e.toMap()).toList());
      }
      if (materiais.isNotEmpty) {
        await client
            .from('materiais')
            .upsert(materiais.map((e) => e.toMap()).toList());
      }
    });
  }

  Future<void> upsertAluno(Aluno aluno) async {
    final client = _client;
    if (client == null || !autenticado) return;
    await _comRetry(() => client.from('alunos').upsert(aluno.toCloudMap()));
  }

  Future<void> deleteAluno(String alunoId) async {
    final client = _client;
    if (client == null || !autenticado) return;
    await _comRetry(() async {
      await client.from('frequencias').delete().eq('aluno_id', alunoId);
      await client.from('alunos').delete().eq('id', alunoId);
    });
  }

  Future<void> upsertEncontro(Encontro encontro) async {
    final client = _client;
    if (client == null || !autenticado) return;
    await _comRetry(() => client.from('encontros').upsert(encontro.toMap()));
  }

  Future<void> deleteEncontro(String encontroId) async {
    final client = _client;
    if (client == null || !autenticado) return;
    await _comRetry(() async {
      await client.from('frequencias').delete().eq('encontro_id', encontroId);
      await client.from('encontros').delete().eq('id', encontroId);
    });
  }

  Future<void> upsertFrequencia(RegistroFrequencia registro) async {
    final client = _client;
    if (client == null || !autenticado) return;
    await _comRetry(() => client.from('frequencias').upsert(registro.toMap()));
  }

  Future<void> upsertCronogramaMes(CronogramaMes mes) async {
    final client = _client;
    if (client == null || !autenticado) return;
    await _comRetry(() => client.from('cronograma').upsert(mes.toMap()));
  }

  Future<void> upsertMaterial(MaterialItem item) async {
    final client = _client;
    if (client == null || !autenticado) return;
    await _comRetry(() => client.from('materiais').upsert(item.toMap()));
  }

  Future<void> deleteMaterial(String materialId) async {
    final client = _client;
    if (client == null || !autenticado) return;
    await _comRetry(
      () => client.from('materiais').delete().eq('id', materialId),
    );
  }

  Future<void> upsertConfiguracao(String chave, String valor) async {
    final client = _client;
    if (client == null || !autenticado) return;
    try {
      await _comRetry(
        () => client.from('configuracoes').upsert({
          'chave': chave,
          'valor': valor,
        }),
      );
    } catch (e) {
      debugPrint('Tabela configuracoes ainda não disponível na nuvem: $e');
    }
  }
}
