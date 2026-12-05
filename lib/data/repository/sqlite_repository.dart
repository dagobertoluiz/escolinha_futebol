import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/aluno.dart';
import '../../models/cronograma_mes.dart';
import '../../models/encontro.dart';
import '../../models/material_item.dart';
import '../cronograma_seed.dart';
import 'app_repository.dart';

class SqliteRepository implements AppRepository {
  Database? _db;

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('SqliteRepository não foi inicializado.');
    }
    return db;
  }

  @override
  Future<void> init() async {
    if (_db != null) return;
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'escolinha_flor_do_ananin.db');

    _db = await openDatabase(
      dbPath,
      version: 5,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE alunos ADD COLUMN estilo_foto TEXT DEFAULT 'normal'",
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE frequencias ADD COLUMN hora_entrada TEXT',
          );
          await db.execute(
            'ALTER TABLE frequencias ADD COLUMN hora_saida TEXT',
          );
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS materiais (
              id TEXT PRIMARY KEY,
              nome TEXT NOT NULL,
              categoria TEXT NOT NULL,
              quantidade_total INTEGER DEFAULT 0,
              quantidade_em_uso INTEGER DEFAULT 0,
              estado TEXT DEFAULT 'bom',
              cor_tamanho TEXT,
              local_guarda TEXT,
              observacao TEXT,
              atualizado_em TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 5) {
          await db.execute(
            'ALTER TABLE alunos ADD COLUMN responsavel_user_id TEXT',
          );
          await db.execute(
            "ALTER TABLE alunos ADD COLUMN autorizacao_assinada_em TEXT DEFAULT ''",
          );
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE alunos (
            id TEXT PRIMARY KEY,
            nome_completo TEXT NOT NULL,
            data_nascimento TEXT NOT NULL,
            turma TEXT NOT NULL,
            bloco_apto TEXT,
            escola TEXT,
            serie_turno TEXT,
            tamanho_camisa TEXT,
            jogou_outra_escolinha INTEGER DEFAULT 0,
            onde_jogou TEXT,
            foto_base64 TEXT,
            estilo_foto TEXT DEFAULT 'normal',
            responsavel_nome TEXT,
            responsavel_parentesco TEXT,
            responsavel_parentesco_outro TEXT,
            whatsapp TEXT,
            outro_telefone TEXT,
            endereco TEXT,
            bairro TEXT,
            tem_doenca INTEGER DEFAULT 0,
            qual_doenca TEXT,
            tem_alergia INTEGER DEFAULT 0,
            qual_alergia TEXT,
            toma_remedio INTEGER DEFAULT 0,
            qual_remedio TEXT,
            tem_asma_coracao_convulsao INTEGER DEFAULT 0,
            qual_asma_coracao_convulsao TEXT,
            autista_tdah_deficiencia INTEGER DEFAULT 0,
            qual_autista_tdah_deficiencia TEXT,
            cuidado_especial TEXT,
            tipo_sanguineo TEXT,
            acompanhante_nome TEXT,
            acompanhante_parentesco TEXT,
            autoriza_treinos_jogos INTEGER DEFAULT 1,
            autoriza_fotos_videos INTEGER DEFAULT 1,
            emergencia_nome TEXT,
            emergencia_telefone TEXT,
            estrelas_carteirinha_manual INTEGER DEFAULT -1,
            ativo INTEGER DEFAULT 1,
            criado_em TEXT NOT NULL,
            responsavel_user_id TEXT,
            autorizacao_assinada_em TEXT DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE encontros (
            id TEXT PRIMARY KEY,
            data TEXT NOT NULL,
            turma TEXT NOT NULL,
            monitores TEXT,
            tema_pedagogico TEXT,
            observacoes_gerais TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE frequencias (
            id TEXT PRIMARY KEY,
            encontro_id TEXT NOT NULL,
            aluno_id TEXT NOT NULL,
            status TEXT NOT NULL,
            cartoes_verdes INTEGER DEFAULT 0,
            observacao TEXT,
            hora_entrada TEXT,
            hora_saida TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE cronograma (
            mes INTEGER PRIMARY KEY,
            nome_mes TEXT NOT NULL,
            tema_gerador TEXT NOT NULL,
            foco_educativo TEXT NOT NULL,
            dinamica_titulo TEXT NOT NULL,
            dinamica_descricao TEXT NOT NULL,
            concluido INTEGER DEFAULT 0,
            anotacoes_monitor TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE materiais (
            id TEXT PRIMARY KEY,
            nome TEXT NOT NULL,
            categoria TEXT NOT NULL,
            quantidade_total INTEGER DEFAULT 0,
            quantidade_em_uso INTEGER DEFAULT 0,
            estado TEXT DEFAULT 'bom',
            cor_tamanho TEXT,
            local_guarda TEXT,
            observacao TEXT,
            atualizado_em TEXT NOT NULL
          )
        ''');

        for (final item in kCronogramaAnualPadrao) {
          await db.insert('cronograma', item.toMap());
        }
      },
    );

    // Garante que o cronograma tenha os 12 meses caso esteja vazio
    final count = Sqflite.firstIntValue(
      await _database.rawQuery('SELECT COUNT(*) FROM cronograma'),
    );
    if (count == null || count == 0) {
      for (final item in kCronogramaAnualPadrao) {
        await _database.insert(
          'cronograma',
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }
  }

  @override
  Future<List<Aluno>> listarAlunos() async {
    final rows = await _database.query(
      'alunos',
      orderBy: 'nome_completo COLLATE NOCASE ASC',
    );
    return rows.map(Aluno.fromMap).toList();
  }

  @override
  Future<void> salvarAluno(Aluno aluno) async {
    await _database.insert(
      'alunos',
      aluno.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> excluirAluno(String alunoId) async {
    await _database.delete('alunos', where: 'id = ?', whereArgs: [alunoId]);
    await _database.delete(
      'frequencias',
      where: 'aluno_id = ?',
      whereArgs: [alunoId],
    );
  }

  @override
  Future<List<Encontro>> listarEncontros() async {
    final rows = await _database.query('encontros', orderBy: 'data DESC');
    return rows.map(Encontro.fromMap).toList();
  }

  @override
  Future<void> salvarEncontro(Encontro encontro) async {
    await _database.insert(
      'encontros',
      encontro.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> excluirEncontro(String encontroId) async {
    await _database.delete('encontros', where: 'id = ?', whereArgs: [encontroId]);
    await excluirFrequenciasDoEncontro(encontroId);
  }

  @override
  Future<List<RegistroFrequencia>> listarFrequencias() async {
    final rows = await _database.query('frequencias');
    return rows.map(RegistroFrequencia.fromMap).toList();
  }

  @override
  Future<void> salvarFrequencia(RegistroFrequencia registro) async {
    await _database.insert(
      'frequencias',
      registro.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> excluirFrequenciasDoEncontro(String encontroId) async {
    await _database.delete(
      'frequencias',
      where: 'encontro_id = ?',
      whereArgs: [encontroId],
    );
  }

  @override
  Future<List<CronogramaMes>> listarCronograma() async {
    final rows = await _database.query('cronograma', orderBy: 'mes ASC');
    return rows.map(CronogramaMes.fromMap).toList();
  }

  @override
  Future<void> salvarCronogramaMes(CronogramaMes mes) async {
    await _database.insert(
      'cronograma',
      mes.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<MaterialItem>> listarMateriais() async {
    final rows = await _database.query(
      'materiais',
      orderBy: 'categoria ASC, nome COLLATE NOCASE ASC',
    );
    return rows.map(MaterialItem.fromMap).toList();
  }

  @override
  Future<void> salvarMaterial(MaterialItem item) async {
    await _database.insert(
      'materiais',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> excluirMaterial(String materialId) async {
    await _database.delete(
      'materiais',
      where: 'id = ?',
      whereArgs: [materialId],
    );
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
      'projeto': 'Projeto Futebol Educativo - Condomínio Flor do Ananin',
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
    await _database.transaction((txn) async {
      await txn.delete('frequencias');
      await txn.delete('encontros');
      await txn.delete('alunos');
      await txn.delete('cronograma');
      if (dados.containsKey('materiais')) {
        await txn.delete('materiais');
      }

      final alunosList = (dados['alunos'] as List<dynamic>? ?? []);
      for (final item in alunosList) {
        await txn.insert(
          'alunos',
          Aluno.fromMap(Map<String, dynamic>.from(item as Map)).toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final encontrosList = (dados['encontros'] as List<dynamic>? ?? []);
      for (final item in encontrosList) {
        await txn.insert(
          'encontros',
          Encontro.fromMap(Map<String, dynamic>.from(item as Map)).toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final freqList = (dados['frequencias'] as List<dynamic>? ?? []);
      for (final item in freqList) {
        await txn.insert(
          'frequencias',
          RegistroFrequencia.fromMap(Map<String, dynamic>.from(item as Map))
              .toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final cronList = (dados['cronograma'] as List<dynamic>? ?? []);
      if (cronList.isEmpty) {
        for (final item in kCronogramaAnualPadrao) {
          await txn.insert('cronograma', item.toMap());
        }
      } else {
        for (final item in cronList) {
          await txn.insert(
            'cronograma',
            CronogramaMes.fromMap(Map<String, dynamic>.from(item as Map)).toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      if (dados.containsKey('materiais')) {
        final matList = (dados['materiais'] as List<dynamic>? ?? []);
        for (final item in matList) {
          await txn.insert(
            'materiais',
            MaterialItem.fromMap(Map<String, dynamic>.from(item as Map))
                .toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }
}
