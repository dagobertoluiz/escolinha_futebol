import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/modalidade.dart';
import '../models/registros.dart';

/// Depoimentos que aparecem nas páginas do site.
/// Só entra no site o que estiver marcado como "Publicado".
class DepoimentosScreen extends StatelessWidget {
  const DepoimentosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Depoimentos do site')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => editarDepoimento(context),
        icon: const Icon(Icons.format_quote),
        label: const Text('Novo depoimento'),
      ),
      body: LarguraMax(
        max: 820,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Card(
              color: ArenaTheme.douradoClaro,
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Peça a autorização da pessoa antes de publicar. '
                  'Para crianças, quem autoriza é o responsável. '
                  'Use só o primeiro nome e a inicial do sobrenome (ex.: "Carla A.").',
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (p.depoimentos.isEmpty)
              const EstadoVazio(
                icone: Icons.format_quote,
                mensagem:
                    'Nenhum depoimento ainda.\nEnquanto não houver depoimento publicado, '
                    'a seção fica escondida no site.',
              )
            else
              for (final d in p.depoimentos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      onTap: () => editarDepoimento(context, atual: d),
                      title: Text('"${d.texto}"', maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        '${d.nome}${d.descricao.isEmpty ? '' : ' · ${d.descricao}'}\n'
                        '${d.modalidade?.label ?? 'Jiu-Jitsu e Funcional'}',
                      ),
                      isThreeLine: true,
                      trailing: Switch(
                        value: d.publicado,
                        onChanged: (v) => p.salvarDepoimento(
                          Depoimento(
                            id: d.id,
                            nome: d.nome,
                            descricao: d.descricao,
                            texto: d.texto,
                            modalidade: d.modalidade,
                            publicado: v,
                            criadoEm: d.criadoEm,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  static Future<void> editarDepoimento(BuildContext context, {Depoimento? atual}) async {
    final p = context.read<ArenaProvider>();
    final nome = TextEditingController(text: atual?.nome ?? '');
    final desc = TextEditingController(text: atual?.descricao ?? '');
    final texto = TextEditingController(text: atual?.texto ?? '');
    Modalidade? modalidade = atual?.modalidade;
    var publicado = atual?.publicado ?? false;

    final acao = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(atual == null ? 'Novo depoimento' : 'Editar depoimento'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: texto,
                    maxLines: 4,
                    maxLength: 280,
                    decoration: const InputDecoration(labelText: 'O que a pessoa disse'),
                  ),
                  TextField(
                    controller: nome,
                    decoration: const InputDecoration(
                      labelText: 'Nome',
                      hintText: 'Ex.: Carla A.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: desc,
                    decoration: const InputDecoration(
                      labelText: 'Quem é',
                      hintText: 'Ex.: mãe do Lucas, 8 anos',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: modalidade?.codigo ?? 'ambas',
                    decoration: const InputDecoration(labelText: 'Aparece na página'),
                    items: [
                      const DropdownMenuItem(value: 'ambas', child: Text('Jiu-Jitsu e Funcional')),
                      for (final m in Modalidade.values)
                        DropdownMenuItem(value: m.codigo, child: Text('Só ${m.label}')),
                    ],
                    onChanged: (v) => setD(
                      () => modalidade = v == 'ambas' ? null : Modalidade.fromCodigo(v),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Publicado no site'),
                    subtitle: const Text('Só ligue com a autorização da pessoa.'),
                    value: publicado,
                    onChanged: (v) => setD(() => publicado = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (atual != null)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: ArenaTheme.vermelho),
                onPressed: () => Navigator.pop(ctx, 'excluir'),
                child: const Text('Excluir'),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                if (texto.text.trim().isEmpty || nome.text.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Preencha o depoimento e o nome.')),
                  );
                  return;
                }
                Navigator.pop(ctx, 'salvar');
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );

    if (acao == 'salvar') {
      await p.salvarDepoimento(
        Depoimento(
          id: atual?.id ?? ArenaProvider.novoId('dep'),
          nome: nome.text.trim(),
          descricao: desc.text.trim(),
          texto: texto.text.trim(),
          modalidade: modalidade,
          publicado: publicado,
          criadoEm: atual?.criadoEm ?? DateTime.now(),
        ),
      );
    } else if (acao == 'excluir' && atual != null) {
      await p.excluirDepoimento(atual.id);
    }
    for (final c in [nome, desc, texto]) {
      c.dispose();
    }
  }
}
