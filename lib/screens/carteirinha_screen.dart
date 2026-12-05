import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/escolinha_provider.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';
import '../widgets/carteirinha_widget.dart';
import '../widgets/field_background.dart';
import '../widgets/foto_atleta_animada.dart';

class CarteirinhaScreen extends StatefulWidget {
  final String alunoId;

  const CarteirinhaScreen({super.key, required this.alunoId});

  @override
  State<CarteirinhaScreen> createState() => _CarteirinhaScreenState();
}

class _CarteirinhaScreenState extends State<CarteirinhaScreen> {
  bool _mostrarVerso = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final aluno = provider.buscarAlunoPorId(widget.alunoId);

    if (aluno == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Carteirinha do Atleta')),
        body: const Center(child: Text('Atleta não encontrado.')),
      );
    }

    final totalCartoes = provider.totalCartoesVerdesAluno(aluno.id);
    final estrelas = provider.estrelasParaCarteirinha(aluno);
    final usandoManual = aluno.estrelasCarteirinhaManual >= 0;

    return FieldBackground(
      style: provider.estiloFundo,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Carteirinha do Atleta'),
        actions: [
          IconButton(
            tooltip: _mostrarVerso ? 'Ver Frente' : 'Ver Verso (QR Code)',
            icon: Icon(_mostrarVerso ? Icons.badge : Icons.qr_code_2),
            onPressed: () => setState(() => _mostrarVerso = !_mostrarVerso),
          ),
          IconButton(
            tooltip: 'Imprimir / Salvar PDF (Frente e Verso)',
            icon: const Icon(Icons.print),
            onPressed: () => PdfService.imprimirOuCompartilharCarteirinha(
              aluno: aluno,
              estrelas: estrelas,
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                // Alternador Frente / Verso (QR Code)
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: false,
                      icon: Icon(Icons.badge_outlined),
                      label: Text('Frente'),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      icon: Icon(Icons.qr_code_2),
                      label: Text('Verso (QR Code)'),
                    ),
                  ],
                  selected: {_mostrarVerso},
                  onSelectionChanged: (s) =>
                      setState(() => _mostrarVerso = s.first),
                ),
                const SizedBox(height: 16),

                // Preview oficial da Carteirinha (Frente ou Verso QR)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: Container(
                    key: ValueKey(_mostrarVerso),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: _mostrarVerso
                        ? CarteirinhaVersoWidget(aluno: aluno)
                        : CarteirinhaWidget(aluno: aluno, estrelas: estrelas),
                  ),
                ),
                const SizedBox(height: 20),

                // Controle das 5 estrelas (exclusivo de Monitores)
                if (provider.ehMonitor) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Estrelas da Carteirinha (Atleta da Cooperação)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.verdeEscuro,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            usandoManual
                                ? 'Modo manual: $estrelas de 5 estrelas (Cartões Verdes na chamada: $totalCartoes).'
                                : 'Automático pelos Cartões Verdes da chamada ($totalCartoes conquistados → $estrelas/5 ★).',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (int i = 1; i <= 5; i++)
                                IconButton(
                                  icon: Icon(
                                    i <= estrelas
                                        ? Icons.star
                                        : Icons.star_border,
                                    size: 32,
                                    color: i <= estrelas
                                        ? AppTheme.amarelo
                                        : AppTheme.verdePrincipal,
                                  ),
                                  onPressed: () {
                                    provider.salvarAluno(
                                      aluno.copyWith(
                                        estrelasCarteirinhaManual: i,
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton(
                                onPressed: () => provider.salvarAluno(
                                  aluno.copyWith(estrelasCarteirinhaManual: 0),
                                ),
                                child: const Text('Zerar (0 ★)'),
                              ),
                              TextButton(
                                onPressed: () => provider.salvarAluno(
                                  aluno.copyWith(estrelasCarteirinhaManual: -1),
                                ),
                                child: const Text('Usar Automático'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Trocar estilo animado direto na Carteirinha
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Estilo Animado da Foto (Card Vivo / GIF)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.verdeEscuro,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SeletorEstiloFoto(
                          estiloAtual: aluno.estiloFoto,
                          onSelecionar: (codigo) {
                            provider.salvarAluno(
                              aluno.copyWith(estiloFoto: codigo),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        PdfService.imprimirOuCompartilharCarteirinha(
                      aluno: aluno,
                      estrelas: estrelas,
                    ),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text(
                      'Imprimir / Salvar PDF (Frente + Verso QR)',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
