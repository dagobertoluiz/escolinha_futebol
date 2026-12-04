import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/turma.dart';
import '../providers/escolinha_provider.dart';
import '../services/whatsapp_service.dart';
import '../theme/app_theme.dart';
import 'aluno_form_screen.dart';
import 'configuracoes_screen.dart';
import 'qr_presenca_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavegarAba;

  const DashboardScreen({super.key, required this.onNavegarAba});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final ativos = provider.alunosAtivos;
    final mesAtual = provider.cronogramaDoMes(DateTime.now().month);

    final qtdSub7 = ativos.where((a) => a.turma == Turma.sub7).length;
    final qtdSub11 = ativos.where((a) => a.turma == Turma.sub11).length;
    final qtdSub14 = ativos.where((a) => a.turma == Turma.sub14).length;
    final qtdAlertasSaude = ativos.where((a) => a.possuiAlertaSaude).length;
    final qtdSemFoto = ativos.where((a) => !a.autorizaFotosVideos).length;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Futebol Educativo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Condomínio Flor do Ananin',
              style: TextStyle(fontSize: 12, color: AppTheme.amarelo),
            ),
          ],
        ),
        actions: [
          if (provider.nuvemConectada)
            IconButton(
              tooltip: 'Nuvem conectada — toque para sincronizar agora',
              icon: provider.sincronizando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.amarelo,
                      ),
                    )
                  : const Icon(Icons.cloud_done, color: Color(0xFF4ADE80)),
              onPressed: () => provider.sincronizarComNuvem(),
            ),
          IconButton(
            tooltip: 'Nuvem, Backup e Configurações',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ConfiguracoesScreen()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Aviso visível caso haja erro de sincronização com a nuvem
              if (provider.ultimoErroNuvem != null) ...[
                Card(
                  color: const Color(0xFFFFF3E0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppTheme.laranjaAlerta),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          color: AppTheme.laranjaAlerta,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            provider.ultimoErroNuvem!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.laranjaAlerta,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => provider.sincronizarComNuvem(),
                          child: const Text('Sincronizar'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Card do Tema Pedagógico do Mês Atual
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.verdeEscuro, AppTheme.verdePrincipal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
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
                            color: AppTheme.amarelo,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'TEMA DE ${mesAtual.nomeMes.toUpperCase()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.sports_soccer,
                          color: Colors.white70,
                          size: 26,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      mesAtual.temaGerador,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Dinâmica: ${mesAtual.dinamicaTitulo} — ${mesAtual.dinamicaDescricao}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.amarelo,
                            foregroundColor: Colors.black87,
                          ),
                          onPressed: () {
                            final msg = WhatsAppService.montarMensagemTemaDoMes(
                              mesAtual,
                            );
                            WhatsAppService.abrirConversa(
                              telefone: '',
                              mensagem: msg,
                            );
                          },
                          icon: const Icon(Icons.share, size: 18),
                          label: const Text('Enviar no WhatsApp dos Pais'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                          ),
                          onPressed: () => onNavegarAba(4),
                          icon: const Icon(Icons.calendar_month, size: 18),
                          label: const Text('Ver Cronograma'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Resumo por Faixa Etária
              const Text(
                'Atletas por Faixa Etária',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.verdeEscuro,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount:
                    MediaQuery.of(context).size.width > 680 ? 4 : 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.5,
                children: [
                  _ResumoTile(
                    titulo: 'Total Ativos',
                    valor: '${ativos.length}',
                    subtitulo: 'Crianças cadastradas',
                    cor: AppTheme.verdeEscuro,
                    icone: Icons.groups,
                    onTap: () => onNavegarAba(1),
                  ),
                  _ResumoTile(
                    titulo: Turma.sub7.label,
                    valor: '$qtdSub7',
                    subtitulo: Turma.sub7.faixaEtaria,
                    cor: Turma.sub7.cor,
                    icone: Icons.child_care,
                    onTap: () => onNavegarAba(1),
                  ),
                  _ResumoTile(
                    titulo: Turma.sub11.label,
                    valor: '$qtdSub11',
                    subtitulo: Turma.sub11.faixaEtaria,
                    cor: Turma.sub11.cor,
                    icone: Icons.sports_soccer,
                    onTap: () => onNavegarAba(1),
                  ),
                  _ResumoTile(
                    titulo: Turma.sub14.label,
                    valor: '$qtdSub14',
                    subtitulo: Turma.sub14.faixaEtaria,
                    cor: Turma.sub14.cor,
                    icone: Icons.emoji_events,
                    onTap: () => onNavegarAba(1),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Alertas Importantes na Quadra
              if (qtdAlertasSaude > 0 || qtdSemFoto > 0) ...[
                Card(
                  color: const Color(0xFFFFF8F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: AppTheme.vermelhoAlerta.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.health_and_safety,
                              color: AppTheme.vermelhoAlerta,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Atenção na Quadra',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.vermelhoAlerta,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (qtdAlertasSaude > 0)
                          Text(
                            '• $qtdAlertasSaude criança(s) com alerta de saúde / alergia / cuidado especial.',
                          ),
                        if (qtdSemFoto > 0)
                          Text(
                            '• $qtdSemFoto criança(s) SEM autorização para fotos e vídeos.',
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],

              // Atalhos rápidos
              const Text(
                'Ações Rápidas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.verdeEscuro,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AlunoFormScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.person_add),
                    label: const Text('Cadastrar Criança'),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.verdeEscuro,
                      foregroundColor: AppTheme.amarelo,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const QrPresencaScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Presença via QR Code'),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.azulMarinho,
                    ),
                    onPressed: () => onNavegarAba(2),
                    icon: const Icon(Icons.fact_check),
                    label: const Text('Fazer Chamada / Cartões Verdes'),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A1F14),
                      foregroundColor: AppTheme.amarelo,
                    ),
                    onPressed: () => onNavegarAba(3),
                    icon: const Icon(Icons.timer),
                    label: const Text('Cronômetro da Partida'),
                  ),
                  if (ativos.isEmpty)
                    OutlinedButton.icon(
                      onPressed: () async {
                        await provider.carregarDadosDemonstracao();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                '3 alunos de demonstração carregados (Sub-7, Sub-11 e Sub-14)!',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.auto_fix_high),
                      label: const Text('Carregar Alunos de Exemplo'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResumoTile extends StatelessWidget {
  final String titulo;
  final String valor;
  final String subtitulo;
  final Color cor;
  final IconData icone;
  final VoidCallback onTap;

  const _ResumoTile({
    required this.titulo,
    required this.valor,
    required this.subtitulo,
    required this.cor,
    required this.icone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icone, color: cor, size: 22),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      titulo,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: cor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Text(
                valor,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: cor,
                ),
              ),
              Text(
                subtitulo,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
