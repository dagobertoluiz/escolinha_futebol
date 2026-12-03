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
}
