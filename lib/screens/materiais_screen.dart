import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/material_item.dart';
import '../providers/escolinha_provider.dart';
import '../services/planilha_service.dart';
import '../theme/app_theme.dart';

class MateriaisScreen extends StatefulWidget {
  const MateriaisScreen({super.key});

  @override
  State<MateriaisScreen> createState() => _MateriaisScreenState();
}

class _MateriaisScreenState extends State<MateriaisScreen> {
  CategoriaMaterial? _categoriaFiltro;
  String _busca = '';

  Future<void> _abrirFormulario(
    BuildContext context, {
    MaterialItem? existente,
  }) async {
    final provider = context.read<EscolinhaProvider>();
    final nomeCtrl = TextEditingController(text: existente?.nome ?? '');
    final totalCtrl = TextEditingController(
      text: '${existente?.quantidadeTotal ?? 1}',
    );
    final emUsoCtrl = TextEditingController(
      text: '${existente?.quantidadeEmUso ?? 0}',
    );
    final corTamCtrl = TextEditingController(text: existente?.corTamanho ?? '');
    final localCtrl = TextEditingController(
      text: existente?.localGuarda ?? 'Armário da Quadra',
    );
    final obsCtrl = TextEditingController(text: existente?.observacao ?? '');

    var categoria = existente?.categoria ?? CategoriaMaterial.bolas;
    var estado = existente?.estado ?? EstadoMaterial.bom;

    final salvo = await showDialog<MaterialItem>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return AlertDialog(
              title: Text(
                existente == null ? 'Novo Material' : 'Editar Material',
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 460,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: nomeCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Nome do Material *',
                          hintText: 'Ex.: Coletes Verdes, Bola Futsal Nº 4, Rede Trave',
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Categoria:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: CategoriaMaterial.values.map((c) {
                          return ChoiceChip(
                            selected: categoria == c,
                            avatar: Icon(c.icone, size: 16, color: c.cor),
                            label: Text(c.label),
                            onSelected: (_) => setModal(() => categoria = c),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: totalCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Qtd. Total *',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: emUsoCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Na Quadra (Em uso)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Estado de conservação:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: EstadoMaterial.values.map((e) {
                          return ChoiceChip(
                            selected: estado == e,
                            selectedColor: e.cor.withValues(alpha: 0.2),
                            label: Text(
                              e.label,
                              style: TextStyle(
                                color: estado == e ? e.cor : Colors.black87,
                                fontWeight: estado == e
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            onSelected: (_) => setModal(() => estado = e),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: corTamCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Cor / Tamanho',
                          hintText: 'Ex.: Verde Infantil, Nº 4, Par oficial',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: localCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Local / Responsável pela guarda',
                          hintText: 'Ex.: Armário da Quadra, Portaria, Monitor X',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: obsCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Observações',
                          hintText: 'Ex.: 2 bolas precisando calibrar, rede com rasgo...',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final nome = nomeCtrl.text.trim();
                    if (nome.isEmpty) return;
                    final total = int.tryParse(totalCtrl.text.trim()) ?? 0;
                    final emUso =
                        (int.tryParse(emUsoCtrl.text.trim()) ?? 0).clamp(0, total);
                    Navigator.pop(
                      ctx,
                      MaterialItem(
                        id: existente?.id ??
                            'mat_${DateTime.now().microsecondsSinceEpoch}',
                        nome: nome,
                        categoria: categoria,
                        quantidadeTotal: total,
                        quantidadeEmUso: emUso,
                        estado: estado,
                        corTamanho: corTamCtrl.text.trim(),
                        localGuarda: localCtrl.text.trim(),
                        observacao: obsCtrl.text.trim(),
                        atualizadoEm: DateTime.now(),
                      ),
                    );
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );

    nomeCtrl.dispose();
    totalCtrl.dispose();
    emUsoCtrl.dispose();
    corTamCtrl.dispose();
    localCtrl.dispose();
    obsCtrl.dispose();

    if (salvo != null) {
      await provider.salvarMaterial(salvo);
    }
  }

  Future<void> _confirmarExclusao(
    BuildContext context,
    MaterialItem item,
  ) async {
    final provider = context.read<EscolinhaProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir material?'),
        content: Text('Deseja remover "${item.nome}" do controle de materiais?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.vermelhoAlerta,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await provider.excluirMaterial(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final todos = provider.materiais;

    int somaCategoria(CategoriaMaterial cat) => todos
        .where((m) => m.categoria == cat)
        .fold<int>(0, (acc, m) => acc + m.quantidadeTotal);

    final totalBolas = somaCategoria(CategoriaMaterial.bolas);
    final totalColetes = somaCategoria(CategoriaMaterial.coletes);
    final totalRedes = somaCategoria(CategoriaMaterial.redes);
    final totalEmUso = todos.fold<int>(0, (acc, m) => acc + m.quantidadeEmUso);
    final totalManutencao =
        todos.where((m) => m.estado == EstadoMaterial.manutencao).length;

    final filtrados = todos.where((m) {
      if (_categoriaFiltro != null && m.categoria != _categoriaFiltro) {
        return false;
      }
      if (_busca.trim().isNotEmpty) {
        final q = _busca.toLowerCase();
        return m.nome.toLowerCase().contains(q) ||
            m.localGuarda.toLowerCase().contains(q) ||
            m.corTamanho.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Materiais da Escola'),
        actions: [
          if (totalEmUso > 0)
            TextButton.icon(
              onPressed: () async {
                await provider.devolverTodosMateriais();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Todos os materiais foram devolvidos ao estoque!',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.assignment_return, color: AppTheme.amarelo),
              label: const Text(
                'Devolver tudo',
                style: TextStyle(color: AppTheme.amarelo),
              ),
            ),
          if (todos.isNotEmpty)
            IconButton(
              tooltip: 'Exportar Planilha de Materiais (.csv)',
              icon: const Icon(Icons.table_view_outlined),
              onPressed: () async {
                final caminho =
                    await PlanilhaService.exportarMateriaisCsv(todos);
                if (context.mounted && caminho != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Planilha exportada: $caminho')),
                  );
                }
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(context),
        icon: const Icon(Icons.add),
        label: const Text('Novo Material'),
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.sincronizarComNuvem(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
              children: [
                // Cards de resumo rápido (Bolas, Coletes, Redes, Em uso)
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 720 ? 4 : 2;
                    const gap = 12.0;
                    final w = (c.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        _ResumoMaterialCard(
                          width: w,
                          icone: Icons.sports_soccer,
                          titulo: 'Bolas',
                          valor: '$totalBolas',
                          cor: CategoriaMaterial.bolas.cor,
                          onTap: () => setState(
                            () => _categoriaFiltro =
                                _categoriaFiltro == CategoriaMaterial.bolas
                                    ? null
                                    : CategoriaMaterial.bolas,
                          ),
                        ),
                        _ResumoMaterialCard(
                          width: w,
                          icone: Icons.checkroom,
                          titulo: 'Coletes',
                          valor: '$totalColetes',
                          cor: CategoriaMaterial.coletes.cor,
                          onTap: () => setState(
                            () => _categoriaFiltro =
                                _categoriaFiltro == CategoriaMaterial.coletes
                                    ? null
                                    : CategoriaMaterial.coletes,
                          ),
                        ),
                        _ResumoMaterialCard(
                          width: w,
                          icone: Icons.grid_on,
                          titulo: 'Redes',
                          valor: '$totalRedes',
                          cor: CategoriaMaterial.redes.cor,
                          onTap: () => setState(
                            () => _categoriaFiltro =
                                _categoriaFiltro == CategoriaMaterial.redes
                                    ? null
                                    : CategoriaMaterial.redes,
                          ),
                        ),
                        _ResumoMaterialCard(
                          width: w,
                          icone: totalManutencao > 0
                              ? Icons.build_circle_outlined
                              : Icons.sports,
                          titulo: totalManutencao > 0
                              ? 'Manutenção'
                              : 'Na Quadra',
                          valor: totalManutencao > 0
                              ? '$totalManutencao'
                              : '$totalEmUso',
                          cor: totalManutencao > 0
                              ? AppTheme.vermelhoAlerta
                              : AppTheme.verdePrincipal,
                          onTap: () => setState(() => _categoriaFiltro = null),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),

                // Busca e chips de categoria
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar bola, colete, rede, armário...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _busca = v),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          selected: _categoriaFiltro == null,
                          label: Text('Todos (${todos.length})'),
                          onSelected: (_) =>
                              setState(() => _categoriaFiltro = null),
                        ),
                      ),
                      ...CategoriaMaterial.values.map((cat) {
                        final sel = _categoriaFiltro == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: sel,
                            avatar: Icon(cat.icone, size: 16, color: cat.cor),
                            selectedColor: cat.cor.withValues(alpha: 0.16),
                            label: Text(cat.label),
                            onSelected: (_) => setState(
                              () => _categoriaFiltro = sel ? null : cat,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Lista vazia ou itens
                if (filtrados.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 56,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            todos.isEmpty
                                ? 'Nenhum material cadastrado ainda.\nCadastre suas bolas, coletes e redes ou carregue o kit padrão da escolinha!'
                                : 'Nenhum material encontrado com esse filtro.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                          if (todos.isEmpty) ...[
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () async {
                                await provider.carregarKitPadraoMateriais();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Kit padrão cadastrado (bolas, coletes, redes, cones e bomba)!',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.auto_fix_high),
                              label: const Text(
                                'Carregar Kit Padrão da Escolinha',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  ...filtrados.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: item.categoria.cor
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      item.categoria.icone,
                                      color: item.categoria.cor,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.nome,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          [
                                            item.categoria.label,
                                            if (item.corTamanho.isNotEmpty)
                                              item.corTamanho,
                                            if (item.localGuarda.isNotEmpty)
                                              'Guarda: ${item.localGuarda}',
                                          ].join(' • '),
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Editar',
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _abrirFormulario(
                                      context,
                                      existente: item,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Excluir',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppTheme.vermelhoAlerta,
                                    ),
                                    onPressed: () =>
                                        _confirmarExclusao(context, item),
                                  ),
                                ],
                              ),
                              if (item.observacao.trim().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Obs.: ${item.observacao}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                              ],
                              const Divider(height: 18),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: item.estado.cor
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          item.estado.label,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: item.estado.cor,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.fundo,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Total: ${item.quantidadeTotal}  •  Disp.: ${item.quantidadeDisponivel}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Controle rápido "Na Quadra (Em uso)"
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.verdeClaro,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          'Na quadra:',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.verdeEscuro,
                                          ),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                            size: 20,
                                          ),
                                          onPressed: item.quantidadeEmUso > 0
                                              ? () => provider
                                                  .alterarUsoMaterial(item, -1)
                                              : null,
                                        ),
                                        Text(
                                          '${item.quantidadeEmUso}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14.5,
                                          ),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.add_circle,
                                            size: 20,
                                            color: AppTheme.verdePrincipal,
                                          ),
                                          onPressed: item.quantidadeEmUso <
                                                  item.quantidadeTotal
                                              ? () => provider
                                                  .alterarUsoMaterial(item, 1)
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResumoMaterialCard extends StatelessWidget {
  final double width;
  final IconData icone;
  final String titulo;
  final String valor;
  final Color cor;
  final VoidCallback onTap;

  const _ResumoMaterialCard({
    required this.width,
    required this.icone,
    required this.titulo,
    required this.valor,
    required this.cor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppTheme.borda),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icone, color: cor, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        valor,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: cor,
                        ),
                      ),
                      Text(
                        titulo,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textoSec,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
