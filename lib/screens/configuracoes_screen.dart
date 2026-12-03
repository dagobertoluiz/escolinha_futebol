import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/escolinha_provider.dart';
import '../services/file_saver.dart';
import '../theme/app_theme.dart';

class ConfiguracoesScreen extends StatelessWidget {
  const ConfiguracoesScreen({super.key});

  Future<void> _exportarArquivoJson(BuildContext context) async {
    final provider = context.read<EscolinhaProvider>();
    final jsonStr = await provider.exportarBackupJson();
    final hoje = DateTime.now();
    final nomeArquivo =
        'backup_flor_do_ananin_${hoje.year}${hoje.month.toString().padLeft(2, '0')}${hoje.day.toString().padLeft(2, '0')}.json';

    try {
      final path = await salvarArquivoTexto(
        nomeArquivo: nomeArquivo,
        conteudo: jsonStr,
      );
      if (context.mounted && path != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup salvo com sucesso: $path')),
        );
      }
    } catch (e) {
      await Clipboard.setData(ClipboardData(text: jsonStr));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Backup copiado para a área de transferência (cole em um arquivo .json).',
            ),
          ),
        );
      }
    }
  }

  Future<void> _importarArquivoJson(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final bytes = result.files.first.bytes;
      if (bytes == null) return;
      final jsonStr = utf8.decode(bytes);

      if (!context.mounted) return;
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Restaurar backup?'),
          content: const Text(
            'Os dados atuais neste aparelho serão substituídos pelos dados do arquivo de backup.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Restaurar'),
            ),
          ],
        ),
      );
      if (confirmar == true && context.mounted) {
        await context.read<EscolinhaProvider>().importarBackupJson(jsonStr);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Backup restaurado com sucesso!')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao importar backup: $e')),
        );
      }
    }
  }

  Future<void> _copiarJsonBackup(BuildContext context) async {
    final jsonStr =
        await context.read<EscolinhaProvider>().exportarBackupJson();
    await Clipboard.setData(ClipboardData(text: jsonStr));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Backup JSON copiado para a área de transferência!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Backup e Configurações')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.backup_outlined,
                              color: AppTheme.verdeEscuro),
                          SizedBox(width: 8),
                          Text(
                            'Backup e Transferência de Dados',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.verdeEscuro,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Os dados ficam salvos offline neste aparelho (SQLite no Android/Windows e armazenamento local na Web). '
                        'Use o backup JSON para guardar uma cópia de segurança ou transferir tudo entre celular e computador.',
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _exportarArquivoJson(context),
                            icon: const Icon(Icons.download),
                            label: const Text('Exportar Backup (.json)'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _importarArquivoJson(context),
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Importar Backup (.json)'),
                          ),
                          TextButton.icon(
                            onPressed: () => _copiarJsonBackup(context),
                            icon: const Icon(Icons.copy),
                            label: const Text('Copiar JSON'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.science_outlined,
                              color: AppTheme.azulMarinho),
                          SizedBox(width: 8),
                          Text(
                            'Dados de Teste / Demonstração',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.azulMarinho,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Adiciona 3 alunos fictícios (Sub-7, Sub-11 e Sub-14) com alertas de saúde/foto e 1 encontro de chamada para testar todas as telas e PDFs.',
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await provider.carregarDadosDemonstracao();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Dados de demonstração carregados!',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.auto_fix_high),
                        label: const Text('Carregar Alunos de Demonstração'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sobre o Aplicativo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.verdeEscuro,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Projeto Futebol Educativo — Condomínio Flor do Ananin\n'
                        'Versão 1.0.0\n\n'
                        '• Turmas: Sub-7, Sub-11 e Sub-14\n'
                        '• Fichas completas com alertas de saúde e autorização de imagem\n'
                        '• Lista de frequência, Cartões Verdes (★) e PDFs oficiais\n'
                        '• Cronograma Pedagógico Anual (12 meses) integrado ao WhatsApp\n'
                        '• Carteirinha oficial do Atleta da Cooperação e do Respeito',
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Resumo atual: ${provider.alunos.length} cadastro(s), ${provider.encontros.length} encontro(s) registrado(s).',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
