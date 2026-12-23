import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../marca.dart';
import '../models/aluno.dart';
import '../providers/escolinha_provider.dart';
import '../services/pdf_service.dart';
import '../services/whatsapp_service.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';
import '../widgets/foto_atleta_animada.dart';
import '../widgets/health_alert_badges.dart';
import 'aluno_form_screen.dart';
import 'carteirinha_screen.dart';

class AlunoDetailScreen extends StatelessWidget {
  final String alunoId;

  const AlunoDetailScreen({super.key, required this.alunoId});

  String _formatarData(DateTime d) {
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    return '$dia/$mes/${d.year}';
  }

  Future<void> _confirmarExclusao(BuildContext context, Aluno aluno) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir cadastro?'),
        content: Text(
          'Deseja remover ${aluno.nomeCompleto} e todo o histórico de frequência dele(a)?',
        ),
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
    if (ok == true && context.mounted) {
      await context.read<EscolinhaProvider>().excluirAluno(aluno.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final aluno = provider.buscarAlunoPorId(alunoId);

    if (aluno == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Perfil do Atleta')),
        body: const Center(child: Text('Cadastro não encontrado.')),
      );
    }

    final totalCartoes = provider.totalCartoesVerdesAluno(aluno.id);
    final totalPresencas = provider.totalPresencasAluno(aluno.id);
    final totalFaltas = provider.totalFaltasAluno(aluno.id);

    return FieldBackground(
      style: provider.estiloFundo,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(aluno.nomeCompleto),
        actions: [
          IconButton(
            tooltip: 'Editar Ficha',
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AlunoFormScreen(alunoExistente: aluno),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Excluir Cadastro',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmarExclusao(context, aluno),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Cabeçalho do Atleta
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          FotoAtletaAnimada(
                            fotoBase64: aluno.fotoBase64,
                            estiloCodigo: aluno.estiloFoto,
                            width: 82,
                            height: 82,
                            circular: true,
                            mostrarTag: false,
                            corFallback: aluno.turma.cor,
                            iniciais: aluno.nomeCompleto.isNotEmpty
                                ? aluno.nomeCompleto[0].toUpperCase()
                                : '?',
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  aluno.nomeCompleto,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${aluno.turma.label} • ${aluno.idade} anos • ${aluno.blocoApto}',
                                  style: TextStyle(color: Colors.grey.shade700),
                                ),
                                const SizedBox(height: 6),
                                HealthAlertBadges(aluno: aluno),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _MiniStat(
                            label: 'Presenças',
                            valor: '$totalPresencas',
                            cor: AppTheme.verdePrincipal,
                          ),
                          const SizedBox(width: 8),
                          _MiniStat(
                            label: 'Faltas',
                            valor: '$totalFaltas',
                            cor: AppTheme.vermelhoAlerta,
                          ),
                          const SizedBox(width: 8),
                          _MiniStat(
                            label: 'Cartões Verdes ★',
                            valor: '$totalCartoes',
                            cor: AppTheme.azulMarinho,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CarteirinhaScreen(alunoId: aluno.id),
                                ),
                              );
                            },
                            icon: const Icon(Icons.badge),
                            label: const Text('Ver Carteirinha'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                PdfService.imprimirOuCompartilharFicha(aluno),
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text('Ficha em PDF'),
                          ),
                          if (aluno.whatsapp.trim().isNotEmpty)
                            OutlinedButton.icon(
                              onPressed: () => WhatsAppService.abrirConversa(
                                telefone: aluno.whatsapp,
                                mensagem:
                                    'Olá ${aluno.responsavelNome}, aqui é ${Marca.saudacao}!',
                              ),
                              icon: const Icon(
                                Icons.chat,
                                color: AppTheme.verdePrincipal,
                              ),
                              label: const Text('WhatsApp Resp.'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 1. Dados da Criança
              _InfoCard(
                titulo: '1. Dados da Criança',
                icone: Icons.sports_soccer,
                linhas: [
                  _Linha('Nascimento',
                      '${_formatarData(aluno.dataNascimento)} (${aluno.idade} anos)'),
                  _Linha('Turma', '${aluno.turma.label} (${aluno.turma.faixaEtaria})'),
                  _Linha(Marca.rotuloBloco, aluno.blocoApto),
                  _Linha('Escola', aluno.escola),
                  _Linha('Série / Turno', aluno.serieTurno),
                  _Linha('Tamanho da camisa', aluno.tamanhoCamisa),
                  _Linha(
                    'Já jogou em outra escolinha?',
                    aluno.jogouOutraEscolinha
                        ? 'Sim (${aluno.ondeJogou})'
                        : 'Não',
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 2. Responsável
              _InfoCard(
                titulo: '2. Dados do Responsável',
                icone: Icons.family_restroom,
                linhas: [
                  _Linha('Nome', aluno.responsavelNome),
                  _Linha('Parentesco', aluno.parentescoExibicao),
                  _Linha('WhatsApp', aluno.whatsapp),
                  _Linha('Outro telefone', aluno.outroTelefone),
                  _Linha('Endereço', aluno.endereco),
                  _Linha('Bairro', aluno.bairro),
                ],
              ),
              const SizedBox(height: 12),

              // 3. Saúde
              _InfoCard(
                titulo: '3. Saúde',
                icone: Icons.medical_information_outlined,
                corTitulo: aluno.possuiAlertaSaude
                    ? AppTheme.vermelhoAlerta
                    : AppTheme.verdeEscuro,
                linhas: [
                  _Linha(
                    'Doença',
                    aluno.temDoenca ? 'Sim — ${aluno.qualDoenca}' : 'Não',
                  ),
                  _Linha(
                    'Alergia',
                    aluno.temAlergia ? 'Sim — ${aluno.qualAlergia}' : 'Não',
                  ),
                  _Linha(
                    'Toma remédio',
                    aluno.tomaRemedio ? 'Sim — ${aluno.qualRemedio}' : 'Não',
                  ),
                  _Linha(
                    'Asma / Coração / Convulsão',
                    aluno.temAsmaCoracaoConvulsao
                        ? 'Sim — ${aluno.qualAsmaCoracaoConvulsao}'
                        : 'Não',
                  ),
                  _Linha(
                    'Autismo / TDAH / Deficiência',
                    aluno.autistaTdahDeficiencia
                        ? 'Sim — ${aluno.qualAutistaTdahDeficiencia}'
                        : 'Não',
                  ),
                  _Linha('Cuidado especial', aluno.cuidadoEspecial),
                  _Linha('Tipo sanguíneo', aluno.tipoSanguineo),
                ],
              ),
              const SizedBox(height: 12),

              // 4. Acompanhante, Autorizações e Emergência
              _InfoCard(
                titulo: '4. Acompanhante, Autorizações e Emergência',
                icone: Icons.verified_user_outlined,
                linhas: [
                  _Linha(
                    'Quem pode acompanhar/retirar',
                    aluno.acompanhanteNome.isEmpty
                        ? ''
                        : '${aluno.acompanhanteNome} (${aluno.acompanhanteParentesco})',
                  ),
                  _Linha(
                    'Autoriza treinos e jogos',
                    aluno.autorizaTreinosJogos ? 'Sim' : 'NÃO AUTORIZADO',
                  ),
                  _Linha(
                    'Autoriza fotos e vídeos',
                    aluno.autorizaFotosVideos
                        ? 'Sim, autorizado'
                        : 'NÃO AUTORIZADO',
                  ),
                  _Linha(
                    'Emergência',
                    aluno.emergenciaNome.isEmpty &&
                            aluno.emergenciaTelefone.isEmpty
                        ? ''
                        : '${aluno.emergenciaNome} — ${aluno.emergenciaTelefone}',
                  ),
                ],
                rodape: aluno.emergenciaTelefone.trim().isNotEmpty
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => WhatsAppService.ligarTelefone(
                            aluno.emergenciaTelefone,
                          ),
                          icon: const Icon(
                            Icons.phone_in_talk,
                            color: AppTheme.vermelhoAlerta,
                          ),
                          label: Text(
                            'Ligar para Emergência (${aluno.emergenciaTelefone})',
                            style: const TextStyle(
                              color: AppTheme.vermelhoAlerta,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String valor;
  final Color cor;

  const _MiniStat({
    required this.label,
    required this.valor,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: cor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              valor,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: cor,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _Linha {
  final String titulo;
  final String valor;
  const _Linha(this.titulo, this.valor);
}

class _InfoCard extends StatelessWidget {
  final String titulo;
  final IconData icone;
  final List<_Linha> linhas;
  final Color? corTitulo;
  final Widget? rodape;

  const _InfoCard({
    required this.titulo,
    required this.icone,
    required this.linhas,
    this.corTitulo,
    this.rodape,
  });

  @override
  Widget build(BuildContext context) {
    final cor = corTitulo ?? AppTheme.verdeEscuro;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, color: cor),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: cor,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...linhas.map(
              (l) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 170,
                      child: Text(
                        '${l.titulo}:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l.valor.trim().isEmpty ? 'Não informado' : l.valor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (rodape != null) rodape!,
          ],
        ),
      ),
    );
  }
}
