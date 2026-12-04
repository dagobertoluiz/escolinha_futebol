import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/cronograma_mes.dart';
import '../providers/escolinha_provider.dart';
import '../services/whatsapp_service.dart';
import '../theme/app_theme.dart';

class CronogramaScreen extends StatelessWidget {
  const CronogramaScreen({super.key});

  Future<void> _editarAnotacoes(
    BuildContext context,
    CronogramaMes item,
  ) async {
    final temaCtrl = TextEditingController(text: item.temaGerador);
    final focoCtrl = TextEditingController(text: item.focoEducativo);
    final dinTituloCtrl = TextEditingController(text: item.dinamicaTitulo);
    final dinDescCtrl = TextEditingController(text: item.dinamicaDescricao);
    final anotacoesCtrl = TextEditingController(text: item.anotacoesMonitor);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Editar ${item.nomeMes}'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: temaCtrl,
                  decoration: const InputDecoration(labelText: 'Tema Gerador'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: focoCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Foco Educativo'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: dinTituloCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Título da Dinâmica / Regra',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: dinDescCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Descrição da Dinâmica / Regra na Quadra',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: anotacoesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Anotações dos Monitores',
                    hintText: 'Ex.: Materiais necessários, observações da roda de conversa...',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      await context.read<EscolinhaProvider>().salvarCronogramaMes(
            item.copyWith(
              temaGerador: temaCtrl.text.trim(),
              focoEducativo: focoCtrl.text.trim(),
              dinamicaTitulo: dinTituloCtrl.text.trim(),
              dinamicaDescricao: dinDescCtrl.text.trim(),
              anotacoesMonitor: anotacoesCtrl.text.trim(),
            ),
          );
    }

    temaCtrl.dispose();
    focoCtrl.dispose();
    dinTituloCtrl.dispose();
    dinDescCtrl.dispose();
    anotacoesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final meses = provider.cronograma;
    final mesAtual = DateTime.now().month;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Cronograma Pedagógico Anual'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Objetivo e Orientações Práticas (do PDF oficial)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.verdeClaro,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.verdePrincipal.withValues(alpha: 0.35),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Objetivo do Planejamento — Condomínio Flor do Ananin',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppTheme.verdeEscuro,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Utilizar a prática esportiva como ferramenta de formação cidadã, trabalhando valores humanos, convivência em condomínio, saúde e cultura regional de forma lúdica.',
                      style: TextStyle(fontSize: 13.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.amareloClaro,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.amarelo),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: Color(0xFF9A6700)),
                        SizedBox(width: 6),
                        Text(
                          'Orientações Práticas (Divisão das 4 Semanas)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7A5200),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Text(
                      '• Semana 1: Apresentar o tema do mês e compartilhar no grupo de WhatsApp dos pais.\n'
                      '• Semanas 2 e 3: Praticar a dinâmica e regras na quadra.\n'
                      '• Semana 4: Avaliar os aprendizados na roda de conversa.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Lista dos 12 meses
              ...meses.map((item) {
                final ehAtual = item.mes == mesAtual;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: ehAtual
                            ? AppTheme.verdePrincipal
                            : Colors.grey.shade200,
                        width: ehAtual ? 2 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: ehAtual
                                      ? AppTheme.verdePrincipal
                                      : AppTheme.verdeClaro,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item.nomeMes.toUpperCase(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: ehAtual
                                        ? Colors.white
                                        : AppTheme.verdeEscuro,
                                  ),
                                ),
                              ),
                              if (ehAtual) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.amarelo,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'MÊS ATUAL',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              IconButton(
                                tooltip: 'Editar tema / anotações',
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () => _editarAnotacoes(context, item),
                              ),
                              Checkbox(
                                value: item.concluido,
                                activeColor: AppTheme.verdePrincipal,
                                onChanged: (v) {
                                  provider.salvarCronogramaMes(
                                    item.copyWith(concluido: v ?? false),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.temaGerador,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.azulMarinho,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Foco Educativo: ${item.focoEducativo}',
                            style: const TextStyle(fontSize: 13.5),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.fundo,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dinâmica: ${item.dinamicaTitulo}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.verdeEscuro,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.dinamicaDescricao,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          if (item.anotacoesMonitor.trim().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Anotações: ${item.anotacoesMonitor}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () {
                                  final msg =
                                      WhatsAppService.montarMensagemTemaDoMes(
                                    item,
                                  );
                                  WhatsAppService.abrirConversa(
                                    telefone: '',
                                    mensagem: msg,
                                  );
                                },
                                icon: const Icon(
                                  Icons.share,
                                  size: 18,
                                  color: AppTheme.verdePrincipal,
                                ),
                                label: const Text('Enviar no WhatsApp dos Pais'),
                              ),
                              TextButton.icon(
                                onPressed: () async {
                                  final msg =
                                      WhatsAppService.montarMensagemTemaDoMes(
                                    item,
                                  );
                                  await Clipboard.setData(
                                    ClipboardData(text: msg),
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Mensagem copiada para colar no grupo dos pais!',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.copy, size: 17),
                                label: const Text('Copiar texto'),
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
    );
  }
}
