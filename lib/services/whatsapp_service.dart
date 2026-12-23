import 'package:url_launcher/url_launcher.dart';

import '../models/aluno.dart';
import '../models/cronograma_mes.dart';
import '../models/proximo_treino.dart';

class WhatsAppService {
  static String _somenteDigitos(String telefone) {
    final digitos = telefone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.isEmpty) return '';
    if (digitos.startsWith('55') && digitos.length >= 12) return digitos;
    return '55$digitos';
  }

  static Future<bool> abrirConversa({
    required String telefone,
    String mensagem = '',
  }) async {
    final numero = _somenteDigitos(telefone);
    final textoEncoded = Uri.encodeComponent(mensagem);
    final uri = numero.isNotEmpty
        ? Uri.parse('https://wa.me/$numero?text=$textoEncoded')
        : Uri.parse('https://wa.me/?text=$textoEncoded');

    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> ligarTelefone(String telefone) async {
    final digitos = telefone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digitos.isEmpty) return false;
    final uri = Uri.parse('tel:$digitos');
    return launchUrl(uri);
  }

  static String montarMensagemTemaDoMes(CronogramaMes mes) {
    return '''⚽ *PROJETO FUTEBOL EDUCATIVO — CONDOMÍNIO FLOR DO ANANIN*

📅 *Tema Pedagógico de ${mes.nomeMes}:* ${mes.temaGerador}

🎯 *Foco Educativo:*
${mes.focoEducativo}

🏟️ *Dinâmica / Regra na Quadra (${mes.dinamicaTitulo}):*
${mes.dinamicaDescricao}

📌 *Orientações da Família:*
Reforce este valor em casa durante a semana! Contamos com a participação de todos. 💚💛''';
  }

  static String montarMensagemEntrada({
    required Aluno aluno,
    required String horaEntrada,
  }) {
    final resp = aluno.responsavelNome.trim().isEmpty
        ? 'responsável'
        : aluno.responsavelNome.trim();
    return '''⚽ *FUTEBOL DA CRIANÇADA — FLOR DO ANANIN* ⚽

Olá, *$resp*! 👋
Avisamos que *${aluno.nomeCompleto}* (${aluno.turma.label}) deu *ENTRADA* no treino agora às *$horaEntrada*! ✅

Estamos acompanhando na quadra. Qualquer necessidade, estamos à disposição! 💚💛''';
  }

  static String montarMensagemEntradaGrupo({
    required String nomeCrianca,
    required String turmaLabel,
    required String horaEntrada,
    bool ehVisitante = false,
    String local = 'Quadra Flor do Ananin',
  }) {
    final seloVisitante = ehVisitante ? ' *(Visitante / sem cadastro ainda)*' : '';
    return '''⚽ *FUTEBOL DA CRIANÇADA — FLOR DO ANANIN* ⚽

✅ *ENTRADA NO TREINO ($horaEntrada)*
👟 *Criança:* $nomeCrianca ($turmaLabel)$seloVisitante
🏟️ *Local:* $local

Já deu entrada e está com a equipe participando do treino! 💚💛''';
  }

  static String montarMensagemEntradaResponsavelLivre({
    required String nomeCrianca,
    required String turmaLabel,
    required String horaEntrada,
    String responsavelNome = '',
  }) {
    final resp = responsavelNome.trim().isEmpty
        ? 'responsável'
        : responsavelNome.trim();
    return '''⚽ *FUTEBOL DA CRIANÇADA — FLOR DO ANANIN* ⚽

Olá, *$resp*! 👋
Avisamos que *$nomeCrianca* ($turmaLabel) deu *ENTRADA* no treino agora às *$horaEntrada*! ✅

Estamos acompanhando na quadra. Qualquer necessidade, estamos à disposição! 💚💛''';
  }

  static String montarMensagemSaidaIndividual({
    required Aluno aluno,
    String? horaEntrada,
    required String horaSaida,
  }) {
    final resp = aluno.responsavelNome.trim().isEmpty
        ? 'responsável'
        : aluno.responsavelNome.trim();
    final resumoHorario = horaEntrada != null
        ? '\n⏱️ Entrada: *$horaEntrada* • Saída: *$horaSaida*'
        : '';
    return '''⚽ *PROJETO FUTEBOL EDUCATIVO — FLOR DO ANANIN*

Olá, *$resp*! 👋
Avisamos que *${aluno.nomeCompleto}* (${aluno.turma.label}) encerrou o treino e registrou *SAÍDA* às *$horaSaida*! 🏁$resumoHorario

Até o próximo treino! 💚💛''';
  }

  static String montarMensagemSaidaEmLote({
    required String turmaLabel,
    required String horaSaida,
    required List<Aluno> alunos,
  }) {
    final nomes = alunos.map((a) => '• ${a.nomeCompleto}').join('\n');
    return '''⚽ *PROJETO FUTEBOL EDUCATIVO — FLOR DO ANANIN*

🏁 *FIM DE TREINO — TURMA $turmaLabel*
Saída registrada em lote às *$horaSaida* para os seguintes atletas:

$nomes

Obrigado pela confiança, famílias! Até o próximo encontro! 💚💛''';
  }

  static String montarMensagemProximoTreino(ProximoTreino treino) {
    final obs = treino.observacao.trim().isNotEmpty
        ? '\n📌 *Obs.:* ${treino.observacao.trim()}'
        : '';
    return '''⚽ *FUTEBOL DA CRIANÇADA — FLOR DO ANANIN* ⚽

📅 *Próximo Treino:* ${treino.dataFormatada}
⏰ *Horário:* ${treino.horaInicio} às ${treino.horaFim}
👟 *Turma(s):* ${treino.turmas}
🏟️ *Local:* ${treino.local}$obs

Esperamos a criançada com muita energia e garrafinha de água! 💚💛''';
  }

  static String montarMensagemInicioTreino(ProximoTreino treino) {
    final agora = DateTime.now();
    final hh = agora.hour.toString().padLeft(2, '0');
    final mm = agora.minute.toString().padLeft(2, '0');
    final obs = treino.observacao.trim().isNotEmpty
        ? '\n📌 *Obs.:* ${treino.observacao.trim()}'
        : '';
    return '''⚽ *FUTEBOL DA CRIANÇADA — FLOR DO ANANIN* ⚽

🟢 *TREINO INICIADO AGORA ($hh:$mm)!*
📅 *Data:* ${treino.dataFormatada}
⏰ *Horário previsto:* ${treino.horaInicio} às ${treino.horaFim} (${treino.duracaoFormatada})
👟 *Turma(s):* ${treino.turmas}
🏟️ *Local:* ${treino.local}$obs

A bola já está rolando com a criançada na quadra! Avisaremos aqui assim que encerrar. 💚💛''';
  }

  static String montarMensagemFimTreino(ProximoTreino treino) {
    final dt = treino.encerradoEm ?? DateTime.now();
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '''⚽ *FUTEBOL DA CRIANÇADA — FLOR DO ANANIN* ⚽

🏁 *TREINO ENCERRADO ($hh:$mm)!*
📅 *Data:* ${treino.dataFormatada}
👟 *Turma(s):* ${treino.turmas}
🏟️ *Local:* ${treino.local}

Famílias, o treino terminou! Já podem vir buscar a criançada na quadra. Obrigado e até o próximo treino! 💚💛''';
  }
}
