import '../../models/aluno.dart';
import '../../models/cronograma_mes.dart';
import '../../models/encontro.dart';
import '../../models/material_item.dart';

abstract class AppRepository {
  Future<void> init();

  // Alunos
  Future<List<Aluno>> listarAlunos();
  Future<void> salvarAluno(Aluno aluno);
  Future<void> excluirAluno(String alunoId);

  // Encontros
  Future<List<Encontro>> listarEncontros();
  Future<void> salvarEncontro(Encontro encontro);
  Future<void> excluirEncontro(String encontroId);

  // Frequências
  Future<List<RegistroFrequencia>> listarFrequencias();
  Future<void> salvarFrequencia(RegistroFrequencia registro);
  Future<void> excluirFrequenciasDoEncontro(String encontroId);

  // Cronograma
  Future<List<CronogramaMes>> listarCronograma();
  Future<void> salvarCronogramaMes(CronogramaMes mes);

  // Materiais da Escola
  Future<List<MaterialItem>> listarMateriais();
  Future<void> salvarMaterial(MaterialItem item);
  Future<void> excluirMaterial(String materialId);

  // Backup / Restauração completa
  Future<Map<String, dynamic>> exportarBackup();
  Future<void> importarBackup(Map<String, dynamic> dados);
}
