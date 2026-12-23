import '../models/aluno.dart';

class QrPresencaService {
  static const String prefixo = 'FLOR_ANANIN_ATLETA:';

  static String gerarPayload(Aluno aluno) => '$prefixo${aluno.id}';

  /// Extrai o ID do aluno a partir do QR Code escaneado (ou código digitado).
  static String? extrairAlunoId(String raw) {
    final limpo = raw.trim();
    if (limpo.isEmpty) return null;
    if (limpo.startsWith(prefixo)) {
      final id = limpo.substring(prefixo.length).trim();
      return id.isEmpty ? null : id;
    }
    return limpo;
  }
}
