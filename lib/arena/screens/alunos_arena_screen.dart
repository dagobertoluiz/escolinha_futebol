import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/faixa.dart';
import '../models/modalidade.dart';
import '../models/registros.dart';
import 'aluno_arena_detail_screen.dart';
import 'aluno_arena_form_screen.dart';
import 'painel_arena_screen.dart' show corStatus, textoStatus;

class AlunosArenaScreen extends StatefulWidget {
  const AlunosArenaScreen({super.key});

  @override
  State<AlunosArenaScreen> createState() => _AlunosArenaScreenState();
}

class _AlunosArenaScreenState extends State<AlunosArenaScreen> {
  String _busca = '';
  Modalidade? _filtro;
  bool _mostrarInativos = false;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final hoje = DateTime.now();
    final competencia = Mensalidade.competenciaDe(hoje);
    final lista = p.alunos.where((a) {
      if (!_mostrarInativos && !a.ativo) return false;
      if (_filtro != null && !a.modalidades.contains(_filtro)) return false;
      if (_busca.isNotEmpty &&
          !a.nome.toLowerCase().contains(_busca.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AlunoArenaFormScreen()),
        ),
        icon: const Icon(Icons.person_add),
        label: const Text('Novo aluno'),
      ),
      body: LarguraMax(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => _busca = v),
                decoration: const InputDecoration(
                  hintText: 'Buscar aluno pelo nome',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('Todos (${p.alunos.where((a) => a.ativo).length})'),
                    selected: _filtro == null,
                    onSelected: (_) => setState(() => _filtro = null),
                  ),
                  for (final m in Modalidade.values) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      avatar: Icon(m.icone, size: 16),
                      label: Text(m.label),
                      selected: _filtro == m,
                      onSelected: (_) => setState(() => _filtro = m),
                    ),
                  ],
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Mostrar inativos'),
                    selected: _mostrarInativos,
                    onSelected: (v) => setState(() => _mostrarInativos = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: lista.isEmpty
                  ? EstadoVazio(
                      icone: Icons.people_outline,
                      mensagem: p.alunos.isEmpty
                          ? 'Nenhum aluno cadastrado ainda.\nComece pelo botão "Novo aluno".'
                          : 'Nenhum aluno encontrado com esse filtro.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: lista.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final a = lista[i];
                        Mensalidade? mens;
                        for (final m in p.mensalidades) {
                          if (m.alunoId == a.id && m.competencia == competencia) {
                            mens = m;
                          }
                        }
                        final status = mens?.statusEm(hoje);
                        return Card(
                          child: ListTile(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AlunoArenaDetailScreen(alunoId: a.id),
                              ),
                            ),
                            leading: CircleAvatar(
                              backgroundColor: a.ativo
                                  ? ArenaTheme.verdeClaro
                                  : Colors.grey.shade200,
                              child: Text(
                                a.nome.isEmpty ? '?' : a.nome[0].toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: ArenaTheme.verde,
                                ),
                              ),
                            ),
                            title: Text(
                              a.nome,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: a.ativo ? null : ArenaTheme.textoSec,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  for (final m in a.modalidades)
                                    ModalidadeChip(m, compacto: true),
                                  if (a.treinaJiuJitsu)
                                    Tooltip(
                                      message: Faixa.descrever(a.faixa, a.graus),
                                      child: FaixaVisual(
                                        faixa: a.faixa,
                                        graus: a.graus,
                                        largura: 56,
                                        altura: 12,
                                      ),
                                    ),
                                  if (a.idade != null) Text('${a.idade} anos'),
                                  if (a.temRestricaoSaude)
                                    const Tooltip(
                                      message: 'Possui restrição de saúde',
                                      child: Icon(
                                        Icons.health_and_safety,
                                        size: 16,
                                        color: ArenaTheme.vermelho,
                                      ),
                                    ),
                                  if (!a.ativo) const Text('· inativo'),
                                ],
                              ),
                            ),
                            trailing: status == null
                                ? null
                                : Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: corStatus(status).withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      textoStatus(status),
                                      style: TextStyle(
                                        color: corStatus(status),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
