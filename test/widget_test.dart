import 'package:escolinha_futebol/models/estilo_foto.dart';
import 'package:escolinha_futebol/models/turma.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Sugere turma correta pela faixa etária', () {
    expect(Turma.sugerirPorIdade(6), Turma.sub7);
    expect(Turma.sugerirPorIdade(7), Turma.sub7);
    expect(Turma.sugerirPorIdade(10), Turma.sub11);
    expect(Turma.sugerirPorIdade(11), Turma.sub11);
    expect(Turma.sugerirPorIdade(13), Turma.sub14);
  });

  test('Resolve estilos animados de foto corretamente', () {
    expect(EstiloFoto.fromCodigo('free_fire'), EstiloFoto.freeFire);
    expect(EstiloFoto.fromCodigo('gta_6'), EstiloFoto.gta6);
    expect(EstiloFoto.fromCodigo('estrela_pop'), EstiloFoto.estrelaPop);
    expect(EstiloFoto.fromCodigo('desconhecido'), EstiloFoto.normal);
  });
}
