import 'file_saver_web.dart' if (dart.library.io) 'file_saver_io.dart';

Future<String?> salvarArquivoTexto({
  required String nomeArquivo,
  required String conteudo,
}) {
  return salvarArquivoTextoPlataforma(
    nomeArquivo: nomeArquivo,
    conteudo: conteudo,
  );
}
