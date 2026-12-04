import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<String?> salvarArquivoTextoPlataforma({
  required String nomeArquivo,
  required String conteudo,
}) async {
  final ext = nomeArquivo.contains('.')
      ? nomeArquivo.split('.').last.toLowerCase()
      : 'txt';
  final bytes = Uint8List.fromList(utf8.encode(conteudo));
  await FilePicker.platform.saveFile(
    dialogTitle: 'Salvar arquivo',
    fileName: nomeArquivo,
    type: FileType.custom,
    allowedExtensions: [ext],
    bytes: bytes,
  );
  return nomeArquivo;
}
