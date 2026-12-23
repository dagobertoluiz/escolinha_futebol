import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../marca.dart';
import '../../models/aluno.dart';
import '../../models/cronograma_mes.dart';
import '../../models/encontro.dart';
import '../../models/material_item.dart';
import '../cronograma_seed.dart';
import 'app_repository.dart';

/// Persistência local para Web (sem depender de sqlite3.wasm).
class WebRepository implements AppRepository {
  static const _kAlunos = 'flor_ananin_alunos_v1';
  static const _kEncontros = 'flor_ananin_encontros_v1';
  static const _kFrequencias = 'flor_ananin_frequencias_v1';
  static const _kCronograma = 'flor_ananin_cronograma_v1';
  static const _kMateriais = 'flor_ananin_materiais_v1';

  SharedPreferences? _prefs;

  SharedPreferences get _storage {
    final p = _prefs;
    if (p == null) {
      throw StateError('WebRepository não foi inicializado.');
    }
    return p;
  }

  @override
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    if (!_storage.containsKey(_kCronograma)) {
      await _salvarLista(
        _kCronograma,
        kCronogramaAnualPadrao.map((e) => e.toMap()).toList(),
      );
    }
  }

  List<Map<String, dynamic>> _lerLista(String chave) {
    final raw = _storage.getString(chave);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> _salvarLista(
    String chave,
    List<Map<String, dynamic>> lista,
  ) async {
    await _storage.setString(chave, jsonEncode(lista));
  }

  @override
  Future<List<Aluno>> listarAlunos() async {
    final list = _lerLista(_kAlunos).map(Aluno.fromMap).toList();
    list.sort(
      (a, b) => a.nomeCompleto.toLowerCase().compareTo(
            b.nomeCompleto.toLowerCase(),
          ),
    );
    return list;
  }

  @override
  Future<void> salvarAluno(Aluno aluno) async {
    final list = _lerLista(_kAlunos);
    final idx = list.indexWhere((e) => e['id'] == aluno.id);
    if (idx >= 0) {
      list[idx] = aluno.toMap();
    } else {
      list.add(aluno.toMap());
    }
    await _salvarLista(_kAlunos, list);
  }

  @override
  Future<void> excluirAluno(String alunoId) async {
    final alunos = _lerLista(_kAlunos)..removeWhere((e) => e['id'] == alunoId);
    await _salvarLista(_kAlunos, alunos);

    final freqs = _lerLista(_kFrequencias)
      ..removeWhere((e) => e['aluno_id'] == alunoId);
    await _salvarLista(_kFrequencias, freqs);
  }

  @override
  Future<List<Encontro>> listarEncontros() async {
    final list = _lerLista(_kEncontros).map(Encontro.fromMap).toList();
    list.sort((a, b) => b.data.compareTo(a.data));
    return list;
  }

  @override
  Future<void> salvarEncontro(Encontro encontro) async {
    final list = _lerLista(_kEncontros);
    final idx = list.indexWhere((e) => e['id'] == encontro.id);
    if (idx >= 0) {
      list[idx] = encontro.toMap();
    } else {
      list.add(encontro.toMap());
    }
    await _salvarLista(_kEncontros, list);
  }

  @override
  Future<void> excluirEncontro(String encontroId) async {
    final encontros = _lerLista(_kEncontros)
      ..removeWhere((e) => e['id'] == encontroId);
    await _salvarLista(_kEncontros, encontros);
    await excluirFrequenciasDoEncontro(encontroId);
  }

  @override
  Future<List<RegistroFrequencia>> listarFrequencias() async {
    return _lerLista(_kFrequencias).map(RegistroFrequencia.fromMap).toList();
  }

  @override
  Future<void> salvarFrequencia(RegistroFrequencia registro) async {
    final list = _lerLista(_kFrequencias);
    final idx = list.indexWhere((e) => e['id'] == registro.id);
    if (idx >= 0) {
      list[idx] = registro.toMap();
    } else {
      list.add(registro.toMap());
    }
    await _salvarLista(_kFrequencias, list);
  }

  @override
  Future<void> excluirFrequenciasDoEncontro(String encontroId) async {
    final freqs = _lerLista(_kFrequencias)
      ..removeWhere((e) => e['encontro_id'] == encontroId);
    await _salvarLista(_kFrequencias, freqs);
  }

  @override
  Future<List<CronogramaMes>> listarCronograma() async {
    final list = _lerLista(_kCronograma).map(CronogramaMes.fromMap).toList();
    if (list.isEmpty) return List<CronogramaMes>.from(kCronogramaAnualPadrao);
    list.sort((a, b) => a.mes.compareTo(b.mes));
    return list;
  }

  @override
  Future<void> salvarCronogramaMes(CronogramaMes mes) async {
    final list = _lerLista(_kCronograma);
    final idx = list.indexWhere((e) => e['mes'] == mes.mes);
    if (idx >= 0) {
      list[idx] = mes.toMap();
    } else {
      list.add(mes.toMap());
    }
    await _salvarLista(_kCronograma, list);
  }

  @override
  Future<List<MaterialItem>> listarMateriais() async {
    final list = _lerLista(_kMateriais).map(MaterialItem.fromMap).toList();
    list.sort((a, b) {
      final cmpCat = a.categoria.codigo.compareTo(b.categoria.codigo);
      if (cmpCat != 0) return cmpCat;
      return a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
    });
    return list;
  }

  @override
  Future<void> salvarMaterial(MaterialItem item) async {
    final list = _lerLista(_kMateriais);
    final idx = list.indexWhere((e) => e['id'] == item.id);
    if (idx >= 0) {
      list[idx] = item.toMap();
    } else {
      list.add(item.toMap());
    }
    await _salvarLista(_kMateriais, list);
  }

  @override
  Future<void> excluirMaterial(String materialId) async {
    final list = _lerLista(_kMateriais)
      ..removeWhere((e) => e['id'] == materialId);
    await _salvarLista(_kMateriais, list);
  }

  @override
  Future<Map<String, dynamic>> exportarBackup() async {
    final alunos = await listarAlunos();
    final encontros = await listarEncontros();
    final frequencias = await listarFrequencias();
    final cronograma = await listarCronograma();
    final materiais = await listarMateriais();

    return {
      'versao': 2,
      'projeto': Marca.wr
          ? Marca.projeto
          : 'Projeto Futebol Educativo - Condomínio Flor do Ananin',
      'exportado_em': DateTime.now().toIso8601String(),
      'alunos': alunos.map((e) => e.toMap()).toList(),
      'encontros': encontros.map((e) => e.toMap()).toList(),
      'frequencias': frequencias.map((e) => e.toMap()).toList(),
      'cronograma': cronograma.map((e) => e.toMap()).toList(),
      'materiais': materiais.map((e) => e.toMap()).toList(),
    };
  }

  @override
  Future<void> importarBackup(Map<String, dynamic> dados) async {
    final alunos = (dados['alunos'] as List<dynamic>? ?? [])
        .map((e) => Aluno.fromMap(Map<String, dynamic>.from(e as Map)).toMap())
        .toList();
    final encontros = (dados['encontros'] as List<dynamic>? ?? [])
        .map(
          (e) => Encontro.fromMap(Map<String, dynamic>.from(e as Map)).toMap(),
        )
        .toList();
    final frequencias = (dados['frequencias'] as List<dynamic>? ?? [])
        .map(
          (e) => RegistroFrequencia.fromMap(
            Map<String, dynamic>.from(e as Map),
          ).toMap(),
        )
        .toList();
    final cronList = (dados['cronograma'] as List<dynamic>? ?? []);
    final cronograma = cronList.isEmpty
        ? kCronogramaAnualPadrao.map((e) => e.toMap()).toList()
        : cronList
            .map(
              (e) => CronogramaMes.fromMap(
                Map<String, dynamic>.from(e as Map),
              ).toMap(),
            )
            .toList();

    await _salvarLista(_kAlunos, alunos);
    await _salvarLista(_kEncontros, encontros);
    await _salvarLista(_kFrequencias, frequencias);
    await _salvarLista(_kCronograma, cronograma);

    if (dados.containsKey('materiais')) {
      final materiais = (dados['materiais'] as List<dynamic>? ?? [])
          .map(
            (e) => MaterialItem.fromMap(
              Map<String, dynamic>.from(e as Map),
            ).toMap(),
          )
          .toList();
      await _salvarLista(_kMateriais, materiais);
    }
  }
}
