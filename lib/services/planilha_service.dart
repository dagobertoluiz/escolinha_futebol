import '../models/aluno.dart';
import '../models/encontro.dart';
import '../models/turma.dart';
import '../providers/escolinha_provider.dart';
import 'file_saver.dart';

class PlanilhaService {
  static String _escaparCsv(String valor) {
    final limpo = valor.replaceAll('\r', ' ').replaceAll('\n', ' ').trim();
    if (limpo.contains(';') || limpo.contains('"')) {
      return '"${limpo.replaceAll('"', '""')}"';
    }
    return limpo;
  }

  static String _fmtData(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  /// Exporta planilha CSV (UTF-8 com BOM e separador ';' para abrir perfeito no Excel BR)
  /// contendo os horários de Entrada e Saída de todos os encontros do mês/turma.
  static Future<String?> exportarFrequenciaMensalCsv({
    required int ano,
    required int mes,
    required String nomeMes,
    required Turma turma,
    required List<Aluno> alunos,
    required List<Encontro> encontros,
    required EscolinhaProvider provider,
  }) async {
    final buffer = StringBuffer();
    // BOM UTF-8 para o Excel reconhecer acentos (ç, ã, é) automaticamente
    buffer.write('\uFEFF');
    buffer.writeln(
      'Data;Turma;Monitor(es);Nome da Criança;Bloco / Apto;Presença;Hora Entrada;Hora Saída;Cartões Verdes;Responsável;WhatsApp;Saída Autorizada;Observações',
    );

    for (final enc in encontros) {
      final dataFmt = _fmtData(enc.data);
      for (final aluno in alunos) {
        final reg = provider.obterFrequencia(enc.id, aluno.id);
        final statusTxt = reg?.status.label ?? 'Sem registro';
        final horaEnt = reg?.horaEntradaFormatada ?? '';
        final horaSai = reg?.horaSaidaFormatada ?? '';
        final cartoes = '${reg?.cartoesVerdes ?? 0}';
        final obs = [
          if (aluno.resumoObservacaoChamada.isNotEmpty)
            aluno.resumoObservacaoChamada,
          if (reg?.observacao.trim().isNotEmpty == true) reg!.observacao.trim(),
        ].join(' | ');

        final linha = [
          dataFmt,
          turma.label,
          enc.monitores,
          aluno.nomeCompleto,
          aluno.blocoApto,
          statusTxt,
          horaEnt,
          horaSai,
          cartoes,
          aluno.responsavelNome,
          aluno.whatsapp,
          aluno.acompanhanteNome.isEmpty
              ? ''
              : '${aluno.acompanhanteNome} (${aluno.acompanhanteParentesco})',
          obs,
        ].map(_escaparCsv).join(';');

        buffer.writeln(linha);
      }
    }

    final nomeArquivo =
        'Planilha_Frequencia_${turma.label}_${nomeMes}_$ano.csv';
    return salvarArquivoTexto(
      nomeArquivo: nomeArquivo,
      conteudo: buffer.toString(),
    );
  }
}
