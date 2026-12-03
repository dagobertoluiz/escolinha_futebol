import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<String?> salvarArquivoTextoPlataforma({
  required String nomeArquivo,
  required String conteudo,
}) async {
  final bytes = Uint8List.fromList(utf8.encode(conteudo));
  await FilePicker.platform.saveFile(
    dialogTitle: 'Salvar backup da escolinha',
    fileName: nomeArquivo,
    type: FileType.custom,
    allowedExtensions: ['json'],
    bytes: bytes,
  );
  return nomeArquivo;
}
