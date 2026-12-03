import 'package:url_launcher/url_launcher.dart';

import '../models/cronograma_mes.dart';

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
}
