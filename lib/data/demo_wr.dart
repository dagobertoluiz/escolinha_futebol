import '../models/aluno.dart';
import '../models/encontro.dart';
import '../models/turma.dart';

/// Atletas e chamadas FICTÍCIOS da demonstração da WR Escola de Futebol.
class DemoWr {
  DemoWr._();

  /// Conta de responsável usada para mostrar a área dos pais na demo.
  static const String responsavelId = 'demo_responsavel';

  // nome, idade, turma, camisa/posição, responsável, parentesco, alergia, asma
  static const List<(String, int, Turma, String, String, String, String, String)>
      _fichas = [
    ('Arthur Nunes', 6, Turma.sub7, 'Nº 1 / Goleiro', 'Carla Nunes', 'Mãe', '', ''),
    ('Bento Farias', 5, Turma.sub7, 'Nº 2 / Defesa', 'Rafael Farias', 'Pai', 'Amendoim', ''),
    ('Cecília Moura', 7, Turma.sub7, 'Nº 3 / Meia', 'Joana Moura', 'Mãe', '', ''),
    ('Davi Lucas Reis', 6, Turma.sub7, 'Nº 4 / Ataque', 'Patrícia Reis', 'Mãe', '', ''),
    ('Enzo Barros', 9, Turma.sub11, 'Nº 5 / Defesa', 'Marcos Barros', 'Pai', '', ''),
    ('Gabriel Pinheiro', 10, Turma.sub11, 'Nº 6 / Meia', 'Simone Pinheiro', 'Mãe', '', ''),
    ('Heitor Lobato', 8, Turma.sub11, 'Nº 7 / Ataque', 'Renata Lobato', 'Mãe', '', 'Asma leve (usa bombinha)'),
    ('Isabela Couto', 11, Turma.sub11, 'Nº 8 / Meia', 'André Couto', 'Pai', '', ''),
    ('João Pedro Maia', 10, Turma.sub11, 'Nº 9 / Ataque', 'Luciana Maia', 'Mãe', '', ''),
    ('Lorenzo Dias', 13, Turma.sub14, 'Nº 10 / Meia', 'Cláudia Dias', 'Mãe', '', ''),
    ('Miguel Sarmento', 12, Turma.sub14, 'Nº 11 / Ataque', 'Paulo Sarmento', 'Pai', 'Dipirona', ''),
    ('Nicolas Freire', 14, Turma.sub14, 'Nº 12 / Goleiro', 'Vera Freire', 'Mãe', '', ''),
  ];

  static List<Aluno> alunos(DateTime agora) {
    const tamanhos = {Turma.sub7: 'P', Turma.sub11: 'M', Turma.sub14: 'G'};
    return [
      for (var i = 0; i < _fichas.length; i++)
        Aluno(
          id: 'demo_${i + 1}',
          nomeCompleto: _fichas[i].$1,
          dataNascimento: DateTime(agora.year - _fichas[i].$2, 1, 1),
          turma: _fichas[i].$3,
          blocoApto: _fichas[i].$4,
          tamanhoCamisa: tamanhos[_fichas[i].$3] ?? 'M',
          responsavelNome: _fichas[i].$5,
          responsavelParentesco: _fichas[i].$6,
          whatsapp: '(91) 90000-00${(i + 1).toString().padLeft(2, '0')}',
          temAlergia: _fichas[i].$7.isNotEmpty,
          qualAlergia: _fichas[i].$7,
          temAsmaCoracaoConvulsao: _fichas[i].$8.isNotEmpty,
          qualAsmaCoracaoConvulsao: _fichas[i].$8,
          acompanhanteNome: _fichas[i].$5,
          acompanhanteParentesco: _fichas[i].$6,
          autorizaTreinosJogos: true,
          autorizaFotosVideos: i != 7,
          emergenciaNome: _fichas[i].$5,
          emergenciaTelefone:
              '(91) 90000-01${(i + 1).toString().padLeft(2, '0')}',
          // Heitor é o filho que aparece na área dos pais.
          responsavelUserId: i == 6 ? responsavelId : null,
          criadoEm: agora,
        ),
    ];
  }

  /// Terças e quintas para Sub-7 e Sub-11; segundas e quartas para Sub-14.
  static (List<Encontro>, List<RegistroFrequencia>) chamadas(DateTime agora) {
    final encontros = <Encontro>[];
    final registros = <RegistroFrequencia>[];
    final atletas = alunos(agora);
    for (var volta = 21; volta >= 1; volta--) {
      final dia = DateTime(agora.year, agora.month, agora.day - volta);
      for (final turma in Turma.values) {
        final dias = turma == Turma.sub14
            ? const [DateTime.monday, DateTime.wednesday]
            : const [DateTime.tuesday, DateTime.thursday];
        if (!dias.contains(dia.weekday)) continue;
        final id = 'demo_enc_${turma.codigo}_${dia.year}_${dia.month}_${dia.day}';
        final hora = turma == Turma.sub7 ? 16 : (turma == Turma.sub11 ? 17 : 18);
        encontros.add(
          Encontro(id: id, data: dia, turma: turma, monitores: 'Prof. Wesley'),
        );
        for (var i = 0; i < atletas.length; i++) {
          if (atletas[i].turma != turma) continue;
          final sorte = (i * 7 + volta * 5) % 9;
          final status = sorte == 0
              ? StatusPresenca.falta
              : (sorte == 1 ? StatusPresenca.justificada : StatusPresenca.presente);
          final veio = status == StatusPresenca.presente;
          registros.add(
            RegistroFrequencia(
              id: '$id::${atletas[i].id}',
              encontroId: id,
              alunoId: atletas[i].id,
              status: status,
              cartoesVerdes: veio && sorte >= 7 ? 1 : 0,
              horaEntrada: veio
                  ? DateTime(dia.year, dia.month, dia.day, hora).toIso8601String()
                  : null,
              horaSaida: veio
                  ? DateTime(dia.year, dia.month, dia.day, hora + 1, 10)
                      .toIso8601String()
                  : null,
            ),
          );
        }
      }
    }
    return (encontros, registros);
  }
}
