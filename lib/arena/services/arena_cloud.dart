import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/cloud_sync_service.dart';

/// Conexão com o Supabase do módulo Arena.
///
/// Usa o MESMO projeto Supabase da escolinha (mesmos secrets
/// SUPABASE_URL / SUPABASE_ANON_KEY), mas tabelas próprias com prefixo
/// `arena_` — ver docs/arena_supabase_schema.sql.
class ArenaCloud {
  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String _kPrefUrl = 'arena_fabio_supabase_url_v1';
  static const String _kPrefKey = 'arena_fabio_supabase_anon_key_v1';

  static const String tabela = 'arena_registros';
  static const String tabelaEquipe = 'arena_equipe';

  /// Tipos de registro que a página pública pode ler sem login.
  /// (Depoimentos: o banco só entrega os marcados como publicados.)
  static const tiposPublicos = ['turma', 'config', 'depoimento'];

  bool _inicializado = false;
  String _url = '';
  String _anonKey = '';

  bool get configurado => _url.isNotEmpty && _anonKey.isNotEmpty;
  bool get configuradoPorBuild =>
      CloudSyncService.limparSegredo(_envUrl).isNotEmpty &&
      CloudSyncService.limparSegredo(_envAnonKey).isNotEmpty;
  bool get pronto => _inicializado;

  SupabaseClient? get _client => _inicializado ? Supabase.instance.client : null;

  bool get autenticado => _client?.auth.currentUser != null;
  String? get userId => _client?.auth.currentUser?.id;
  String? get email => _client?.auth.currentUser?.email;

  Future<void> inicializar() async {
    final prefs = await SharedPreferences.getInstance();
    final envUrl = CloudSyncService.limparSegredo(_envUrl);
    final envKey = CloudSyncService.limparSegredo(_envAnonKey);
    _url = envUrl.isNotEmpty
        ? envUrl
        : CloudSyncService.limparSegredo(prefs.getString(_kPrefUrl) ?? '');
    _anonKey = envKey.isNotEmpty
        ? envKey
        : CloudSyncService.limparSegredo(prefs.getString(_kPrefKey) ?? '');
    await _iniciarSupabase();
  }

  Future<void> salvarConfiguracaoManual(String url, String anonKey) async {
    final prefs = await SharedPreferences.getInstance();
    _url = CloudSyncService.limparSegredo(url);
    _anonKey = CloudSyncService.limparSegredo(anonKey);
    await prefs.setString(_kPrefUrl, _url);
    await prefs.setString(_kPrefKey, _anonKey);
    await _iniciarSupabase();
  }

  Future<void> _iniciarSupabase() async {
    if (!configurado || _inicializado) return;
    try {
      await Supabase.initialize(url: _url, anonKey: _anonKey);
      _inicializado = true;
    } catch (e) {
      debugPrint('Arena: erro ao inicializar Supabase: $e');
    }
  }

  Future<void> entrar(String email, String senha) async {
    final c = _client;
    if (c == null) {
      throw StateError('Nuvem não configurada (Supabase).');
    }
    await c.auth
        .signInWithPassword(email: email.trim(), password: senha)
        .timeout(const Duration(seconds: 15));
  }

  Future<void> sair() async {
    await _client?.auth.signOut();
  }

  /// O usuário logado faz parte da equipe da Arena?
  Future<bool> ehDaEquipe() async {
    final c = _client;
    final uid = userId;
    if (c == null || uid == null) return false;
    final row = await c
        .from(tabelaEquipe)
        .select('user_id')
        .eq('user_id', uid)
        .maybeSingle()
        .timeout(const Duration(seconds: 12));
    return row != null;
  }

  /// Baixa todos os registros (inclui os marcados como excluídos, para
  /// que a exclusão também chegue aos outros aparelhos).
  Future<List<Map<String, dynamic>>> baixarTudo() async {
    final c = _client;
    if (c == null) return const [];
    final rows = await c
        .from(tabela)
        .select('id, tipo, dados, excluido, atualizado_em')
        .timeout(const Duration(seconds: 20));
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Leitura pública (sem login): grade de turmas e configurações.
  Future<List<Map<String, dynamic>>> baixarPublico() async {
    final c = _client;
    if (c == null) return const [];
    final rows = await c
        .from(tabela)
        .select('id, tipo, dados, excluido, atualizado_em')
        .inFilter('tipo', tiposPublicos)
        .eq('excluido', false)
        .timeout(const Duration(seconds: 15));
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> enviar(List<Map<String, dynamic>> linhas) async {
    final c = _client;
    if (c == null || linhas.isEmpty) return;
    await c.from(tabela).upsert(linhas).timeout(const Duration(seconds: 20));
  }

  /// Pedido de aula experimental feito por um visitante (sem login).
  Future<void> enviarInteressado(Map<String, dynamic> linha) async {
    final c = _client;
    if (c == null) throw StateError('Nuvem não configurada.');
    await c.from(tabela).insert(linha).timeout(const Duration(seconds: 15));
  }
}
