import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/whatsapp_service.dart';
import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/registros.dart';
import '../services/arena_regras.dart';
import 'aluno_arena_form_screen.dart';

/// Pedidos de aula experimental que chegam pela página pública.
class InteressadosScreen extends StatelessWidget {
  const InteressadosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Interessados')),
      body: p.interessados.isEmpty
          ? const EstadoVazio(
              icone: Icons.person_search,
              mensagem:
                  'Nenhum pedido de aula experimental ainda.\nEles chegam pelo '
                  'formulário da página pública do site.',
            )
          : LarguraMax(
              max: 820,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: p.interessados.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final x = p.interessados[i];
                  return Card(
                    color: x.status == StatusInteressado.novo
                        ? ArenaTheme.douradoClaro
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ModalidadeChip(x.modalidade),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  x.nome,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Text(
                                ArenaRegras.formatarData(x.criadoEm),
                                style: const TextStyle(color: ArenaTheme.textoSec),
                              ),
                            ],
                          ),
                          if (x.idadeOuObs.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(x.idadeOuObs),
                            ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              DropdownButton<StatusInteressado>(
                                value: x.status,
                                underline: const SizedBox.shrink(),
                                items: [
                                  for (final s in StatusInteressado.values)
                                    DropdownMenuItem(value: s, child: Text(s.label)),
                                ],
                                onChanged: (s) {
                                  if (s != null) p.atualizarInteressado(x.comStatus(s));
                                },
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () {
                                  if (x.status == StatusInteressado.novo) {
                                    p.atualizarInteressado(
                                      x.comStatus(StatusInteressado.contatado),
                                    );
                                  }
                                  WhatsAppService.abrirConversa(
                                    telefone: x.whatsapp,
                                    mensagem:
                                        'Olá, ${x.nome.split(' ').first}! Aqui é o ${p.config.nomeProfessor}. '
                                        'Recebi seu pedido de aula experimental de ${x.modalidade.label} 🥋. '
                                        'Qual o melhor dia para você?',
                                  );
                                },
                                icon: const Icon(Icons.chat),
                                label: const Text('Responder'),
                              ),
                              if (x.status != StatusInteressado.matriculado)
                                OutlinedButton.icon(
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AlunoArenaFormScreen(deInteressado: x),
                                    ),
                                  ),
                                  icon: const Icon(Icons.how_to_reg),
                                  label: const Text('Matricular'),
                                ),
                              IconButton(
                                tooltip: 'Excluir',
                                onPressed: () => p.excluirInteressado(x.id),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
