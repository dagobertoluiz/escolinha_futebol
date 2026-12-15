import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'arena_cloud.dart';

/// Armazenamento "offline-first" do módulo Arena.
///
/// Analogia: é um caderno (cache local no aparelho) que, quando há
/// internet, é fotocopiado para o armário da academia (Supabase).
/// Cada registro guarda `atualizado_em`: na sincronização vence sempre
/// a versão mais recente.
class ArenaStore {
  ArenaStore(this.cloud);

  final ArenaCloud cloud;

  static const _kDados = 'arena_fabio_registros_v1';
  static const _kPendentes = 'arena_fabio_pendentes_v1';

  SharedPreferences? _prefs;

  /// id -> linha completa {id, tipo, dados, excluido, atualizado_em}
  final Map<String, Map<String, dynamic>> _linhas = {};

  /// ids salvos localmente que ainda não chegaram à nuvem.
  final Set<String> _pendentes = {};

  int get pendentes => _pendentes.length;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_kDados);
    if (raw != null && raw.isNotEmpty) {
      final mapa = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      mapa.forEach((id, v) => _linhas[id] = Map<String, dynamic>.from(v as Map));
    }
    _pendentes
      ..clear()
      ..addAll(_prefs!.getStringList(_kPendentes) ?? const []);
  }

  Future<void> _persistir() async {
    await _prefs?.setString(_kDados, jsonEncode(_linhas));
    await _prefs?.setStringList(_kPendentes, _pendentes.toList());
  }

  List<Map<String, dynamic>> listar(String tipo) => _linhas.values
      .where((l) => l['tipo'] == tipo && l['excluido'] != true)
      .map((l) => Map<String, dynamic>.from(l['dados'] as Map))
      .toList();

  Map<String, dynamic>? obter(String id) {
    final l = _linhas[id];
    if (l == null || l['excluido'] == true) return null;
    return Map<String, dynamic>.from(l['dados'] as Map);
  }

  Future<void> salvar(String tipo, Map<String, dynamic> dados) =>
      _gravar(tipo, dados['id'] as String, dados, excluido: false);

  Future<void> excluir(String tipo, String id) {
    final atual = _linhas[id];
    final dados = atual == null
        ? <String, dynamic>{'id': id}
        : Map<String, dynamic>.from(atual['dados'] as Map);
    return _gravar(tipo, id, dados, excluido: true);
  }

  Future<void> _gravar(
    String tipo,
    String id,
    Map<String, dynamic> dados, {
    required bool excluido,
  }) async {
    final linha = {
      'id': id,
      'tipo': tipo,
      'dados': dados,
      'excluido': excluido,
      'atualizado_em': DateTime.now().toUtc().toIso8601String(),
    };
    _linhas[id] = linha;
    _pendentes.add(id);
    await _persistir();
    await enviarPendentes();
  }

  /// Envia o que ficou pendente. Falhas de rede não perdem nada:
  /// o registro continua na fila para a próxima tentativa.
  Future<bool> enviarPendentes() async {
    if (!cloud.autenticado || _pendentes.isEmpty) return true;
    final lote = _pendentes
        .where(_linhas.containsKey)
        .map((id) => _linhas[id]!)
        .toList();
    try {
      await cloud.enviar(lote);
      _pendentes.clear();
      await _persistir();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Junta o que veio da nuvem com o local: vence o `atualizado_em` maior.
  /// Retorna quantos registros mudaram localmente.
  Future<int> mesclar(List<Map<String, dynamic>> remotas) async {
    var mudou = 0;
    for (final r in remotas) {
      final id = r['id'] as String;
      final local = _linhas[id];
      final tsRemoto = DateTime.tryParse('${r['atualizado_em']}');
      final tsLocal = DateTime.tryParse('${local?['atualizado_em']}');
      final remotoMaisNovo = local == null ||
          tsLocal == null ||
          (tsRemoto != null && tsRemoto.isAfter(tsLocal));
      if (remotoMaisNovo && !_pendentes.contains(id)) {
        _linhas[id] = {
          'id': id,
          'tipo': r['tipo'],
          'dados': Map<String, dynamic>.from(r['dados'] as Map),
          'excluido': r['excluido'] == true,
          'atualizado_em': tsRemoto?.toUtc().toIso8601String() ??
              DateTime.now().toUtc().toIso8601String(),
        };
        mudou++;
      }
    }
    if (mudou > 0) await _persistir();
    return mudou;
  }

  /// Ciclo completo: envia pendentes, baixa tudo e mescla.
  Future<int> sincronizar() async {
    if (!cloud.autenticado) return 0;
    await enviarPendentes();
    final remotas = await cloud.baixarTudo();
    return mesclar(remotas);
  }

  /// Para a página pública: baixa turmas/config sem login.
  Future<void> carregarPublico() async {
    if (!cloud.pronto) return;
    try {
      final remotas = await cloud.baixarPublico();
      await mesclar(remotas);
      // Visitante: o que o banco deixou de entregar (despublicado ou
      // excluído) também sai da cópia local.
      final ids = remotas.map((r) => r['id']).toSet();
      final sobras = _linhas.values
          .where((l) =>
              ArenaCloud.tiposPublicos.contains(l['tipo']) &&
              !ids.contains(l['id']) &&
              !_pendentes.contains(l['id']))
          .map((l) => l['id'] as String)
          .toList();
      if (sobras.isNotEmpty) {
        sobras.forEach(_linhas.remove);
        await _persistir();
      }
    } catch (_) {
      // Sem internet: a página usa o que já estiver no aparelho.
    }
  }

  Map<String, dynamic> exportarBackup() => {
        'versao': 1,
        'gerado_em': DateTime.now().toIso8601String(),
        'registros': _linhas.values.toList(),
      };
}
