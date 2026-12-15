import '../models/aluno_arena.dart';
import '../models/modalidade.dart';
import '../models/registros.dart';
import '../models/turma_arena.dart';

/// Regras de negócio puras (sem tela, sem banco) — fáceis de testar.
class ArenaRegras {
  /// Gera as mensalidades que faltam no mês para os alunos ativos.
  /// Não duplica: quem já tem mensalidade na competência é ignorado.
  static List<Mensalidade> gerarMensalidades({
    required List<AlunoArena> alunos,
    required List<Mensalidade> existentes,
    required DateTime mes,
    required ArenaConfig config,
  }) {
    final competencia = Mensalidade.competenciaDe(mes);
    final jaTem = existentes
        .where((m) => m.competencia == competencia)
        .map((m) => m.alunoId)
        .toSet();
    final ultimoDia = DateTime(mes.year, mes.month + 1, 0).day;

    return [
      for (final a in alunos)
        if (a.ativo && a.plano != PlanoArena.isento && !jaTem.contains(a.id))
          Mensalidade(
            id: Mensalidade.idPara(a.id, competencia),
            alunoId: a.id,
            competencia: competencia,
            valor: config.precoDo(a.plano),
            vencimento: DateTime(
              mes.year,
              mes.month,
              a.diaVencimento.clamp(1, ultimoDia),
            ),
          ),
    ];
  }

  /// Data da última graduação do aluno (ou a data de início, se nunca graduou).
  static DateTime ultimaGraduacao(AlunoArena aluno, List<Graduacao> historico) {
    final dele = historico.where((g) => g.alunoId == aluno.id).toList()
      ..sort((a, b) => b.data.compareTo(a.data));
    return dele.isEmpty ? aluno.dataInicio : dele.first.data;
  }

  /// Quantas aulas de Jiu-Jitsu o aluno fez desde a última graduação.
  static int aulasJiuDesdeGraduacao({
    required AlunoArena aluno,
    required List<Graduacao> historico,
    required List<AulaRegistro> aulas,
    required Map<String, TurmaArena> turmasPorId,
  }) {
    final desde = ultimaGraduacao(aluno, historico);
    final inicioDoDia = DateTime(desde.year, desde.month, desde.day);
    return aulas.where((a) {
      final t = turmasPorId[a.turmaId];
      return t != null &&
          t.modalidade == Modalidade.jiuJitsu &&
          !a.data.isBefore(inicioDoDia) &&
          a.presentes.contains(aluno.id);
    }).length;
  }

  /// Frequência do aluno em um mês (todas as modalidades).
  static int presencasNoMes(String alunoId, List<AulaRegistro> aulas, DateTime mes) {
    return aulas
        .where((a) =>
            a.data.year == mes.year &&
            a.data.month == mes.month &&
            a.presentes.contains(alunoId))
        .length;
  }

  /// Mensagem educada de lembrete de mensalidade para o WhatsApp.
  static String mensagemCobranca({
    required AlunoArena aluno,
    required Mensalidade mensalidade,
    required ArenaConfig config,
    required DateTime hoje,
  }) {
    final venc = '${mensalidade.vencimento.day.toString().padLeft(2, '0')}/'
        '${mensalidade.vencimento.month.toString().padLeft(2, '0')}';
    final atrasada =
        mensalidade.statusEm(hoje) == StatusMensalidade.atrasada;
    final saudacao = aluno.menorDeIdade && aluno.responsavelNome.isNotEmpty
        ? 'Olá, ${aluno.responsavelNome.split(' ').first}!'
        : 'Olá, ${aluno.primeiroNome}!';
    final sobre = aluno.menorDeIdade
        ? 'a mensalidade de ${aluno.primeiroNome}'
        : 'sua mensalidade';
    final pix = config.chavePix.trim().isEmpty
        ? ''
        : '\n\nChave Pix: ${config.chavePix.trim()}';
    final linhaStatus = atrasada
        ? 'Passando para lembrar que $sobre (${formatarMoeda(mensalidade.valor)}) venceu em $venc.'
        : 'Passando para lembrar que $sobre (${formatarMoeda(mensalidade.valor)}) vence em $venc.';
    return '$saudacao 🥋\n$linhaStatus$pix\n\nQualquer dúvida, estou à disposição. '
        'Obrigado!\n${config.nomeProfessor}';
  }

  static String formatarMoeda(double v) {
    final inteiro = v.truncate();
    final centavos = ((v - inteiro) * 100).round().toString().padLeft(2, '0');
    final s = inteiro.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'R\$ $buf,$centavos';
  }

  static String formatarData(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static const nomesMeses = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho',
    'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
  ];
}
