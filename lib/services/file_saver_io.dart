import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String?> salvarArquivoTextoPlataforma({
  required String nomeArquivo,
  required String conteudo,
}) async {
  final isDesktop = defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS;

  if (isDesktop) {
    final chosenPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Salvar backup da escolinha',
      fileName: nomeArquivo,
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (chosenPath == null || chosenPath.trim().isEmpty) return null;
    final file = File(chosenPath);
    await file.writeAsString(conteudo);
    return file.path;
  }

  final bytes = Uint8List.fromList(utf8.encode(conteudo));
  final saved = await FilePicker.platform.saveFile(
    dialogTitle: 'Salvar backup da escolinha',
    fileName: nomeArquivo,
    type: FileType.custom,
    allowedExtensions: ['json'],
    bytes: bytes,
  );
  if (saved != null && saved.trim().isNotEmpty) return saved;

  final dir = await getApplicationDocumentsDirectory();
  final file = File(p.join(dir.path, nomeArquivo));
  await file.writeAsString(conteudo);
  return file.path;
}
