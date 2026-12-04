import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String?> salvarArquivoTextoPlataforma({
  required String nomeArquivo,
  required String conteudo,
}) async {
  final ext = nomeArquivo.contains('.')
      ? nomeArquivo.split('.').last.toLowerCase()
      : 'txt';
  final isDesktop = defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS;

  if (isDesktop) {
    final chosenPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Salvar arquivo',
      fileName: nomeArquivo,
      type: FileType.custom,
      allowedExtensions: [ext],
    );
    if (chosenPath == null || chosenPath.trim().isEmpty) return null;
    final file = File(chosenPath);
    await file.writeAsString(conteudo);
    return file.path;
  }

  final bytes = Uint8List.fromList(utf8.encode(conteudo));
  final saved = await FilePicker.platform.saveFile(
    dialogTitle: 'Salvar arquivo',
    fileName: nomeArquivo,
    type: FileType.custom,
    allowedExtensions: [ext],
    bytes: bytes,
  );
  if (saved != null && saved.trim().isNotEmpty) return saved;

  final dir = await getApplicationDocumentsDirectory();
  final file = File(p.join(dir.path, nomeArquivo));
  await file.writeAsString(conteudo);
  return file.path;
}
