import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/aluno.dart';
import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';
import '../widgets/foto_atleta_animada.dart';
import 'aluno_form_screen.dart';
import 'carteirinha_screen.dart';

class PortalPaisScreen extends StatelessWidget {
  const PortalPaisScreen({super.key});

  String _formatarAssinatura(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} às $hh:$mm';
  }

  Future<void> _abrirFormulario(BuildContext context, {Aluno? aluno}) async {
    final salvo = await Navigator.of(context).push<Aluno>(
      MaterialPageRoute(
        builder: (_) => AlunoFormScreen(
          alunoExistente: aluno,
          modoResponsavel: true,
        ),
      ),
    );
    if (salvo != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            aluno == null
                ? 'Ficha de ${salvo.nomeCompleto} enviada com sucesso!'
                : 'Ficha de ${salvo.nomeCompleto} atualizada!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final filhos = provider.meusFilhos;
    final treino = provider.proximoTreino;
    final mesAtual = provider.cronogramaDoMes(DateTime.now().month);
    final nomeResp = provider.nomeExibicaoMonitor;
    final emailResp = provider.emailMonitor ?? '';

    return FieldBackground(
      style: FieldStyle.suave,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: AppTheme.verdeEscuro,
          foregroundColor: Colors.white,
          titleSpacing: 12,
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/app_icon.jpg',
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '⚽ FUTEBOL DA CRIANÇADA',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Portal dos Pais • Flor do Ananin',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFD9EBC4),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: provider.sincronizando
                  ? null
                  : () => provider.sincronizarComNuvem(),
              tooltip: 'Atualizar dados',
              icon: provider.sincronizando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.sync),
            ),
            TextButton.icon(
              onPressed: () => provider.sairDaNuvem(),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Sair'),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: RefreshIndicator(
              onRefresh: () => provider.sincronizarComNuvem(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Boas-vindas
                  Card(
                    color: AppTheme.verdePrincipal,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nomeResp.isNotEmpty
                                ? 'Olá, $nomeResp! 👋'
                                : 'Bem-vindo(a) ao Portal dos Pais! 👋',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          if (emailResp.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              emailResp,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFFD9EBC4),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          const Text(
                            'Aqui você preenche a ficha de inscrição e autorização do seu filho(a), atualiza informações de saúde e acompanha o horário dos treinos.',
                            style: TextStyle(
                              color: Colors.white,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () => _abrirFormulario(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.amarelo,
                              foregroundColor: AppTheme.amareloTexto,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                            ),
                            icon: const Icon(Icons.assignment_outlined),
                            label: const Text(
                              'Inscrever Filho / Preencher Autorização',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (provider.ultimoErroNuvem != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.laranjaAlerta.withValues(alpha: 0.4),
                        ),
                      ),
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
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // Próximo Treino + Tema do Mês
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final ladoALado = constraints.maxWidth >= 640;
                      final cardTreino = Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.event_available,
                                    color: AppTheme.verdePrincipal,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Próximo treino',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textoSec,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF4DF),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  treino.dataFormatada,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.verdePrincipal,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                treino.horarioFormatado,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1A2414),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${treino.turmas} · ${treino.local}',
                                style: const TextStyle(
                                  color: AppTheme.textoSec,
                                  fontSize: 13,
                                ),
                              ),
                              if (treino.observacao.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  treino.observacao.trim(),
                                  style: const TextStyle(
                                    color: AppTheme.verdeEscuro,
                                    fontSize: 12.5,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );

                      final cardTema = Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.menu_book_outlined,
                                    color: AppTheme.verdePrincipal,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Tema de ${mesAtual.nomeMes}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textoSec,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                mesAtual.temaGerador,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.verdeEscuro,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                mesAtual.focoEducativo,
                                style: const TextStyle(
                                  color: AppTheme.textoSec,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );

                      if (ladoALado) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: cardTreino),
                            const SizedBox(width: 12),
                            Expanded(child: cardTema),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          cardTreino,
                          const SizedBox(height: 10),
                          cardTema,
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 18),

                  // Meus Filhos
                  Row(
                    children: [
                      const Icon(
                        Icons.family_restroom,
                        color: AppTheme.verdeEscuro,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Meus filhos cadastrados (${filhos.length})',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.verdeEscuro,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (filhos.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.sports_soccer,
                              size: 46,
                              color: AppTheme.verdeClaro,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Nenhuma criança cadastrada ainda nesta conta',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Clique no botão abaixo para preencher a ficha de inscrição, dados de saúde e autorizações do seu filho(a).',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppTheme.textoSec),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: () => _abrirFormulario(context),
                              icon: const Icon(Icons.person_add_alt_1),
                              label: const Text(
                                'Preencher Ficha de Autorização',
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...filhos.map(
                      (filho) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  FotoAtletaAnimada(
                                    fotoBase64: filho.fotoBase64,
                                    estiloCodigo: filho.estiloFoto,
                                    tamanho: 56,
                                    bordaCircular: true,
                                    iniciaisFallback:
                                        filho.nomeCompleto.isNotEmpty
                                            ? filho.nomeCompleto[0]
                                                .toUpperCase()
                                            : 'A',
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          filho.nomeCompleto,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${filho.turma.label} • ${filho.idade} anos${filho.blocoApto.trim().isNotEmpty ? ' • ${filho.blocoApto}' : ''}',
                                          style: const TextStyle(
                                            color: AppTheme.textoSec,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  _BadgeStatus(
                                    label: filho.autorizaTreinosJogos
                                        ? 'Treinos autorizados'
                                        : 'Treinos não autorizados',
                                    cor: filho.autorizaTreinosJogos
                                        ? AppTheme.verdePrincipal
                                        : AppTheme.vermelhoAlerta,
                                    icone: filho.autorizaTreinosJogos
                                        ? Icons.check_circle_outline
                                        : Icons.cancel_outlined,
                                  ),
                                  _BadgeStatus(
                                    label: filho.autorizaFotosVideos
                                        ? 'Fotos/vídeos autorizados'
                                        : 'SEM FOTO',
                                    cor: filho.autorizaFotosVideos
                                        ? AppTheme.verdePrincipal
                                        : AppTheme.laranjaAlerta,
                                    icone: filho.autorizaFotosVideos
                                        ? Icons.photo_camera_outlined
                                        : Icons.no_photography_outlined,
                                  ),
                                  if (filho.possuiAlertaSaude)
                                    const _BadgeStatus(
                                      label: 'Alerta de saúde informado',
                                      cor: AppTheme.vermelhoAlerta,
                                      icone: Icons.medical_services_outlined,
                                    ),
                                ],
                              ),
                              if (filho.autorizacaoAssinadaEm.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Autorização confirmada em ${_formatarAssinatura(filho.autorizacaoAssinadaEm)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textoSec,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _abrirFormulario(
                                      context,
                                      aluno: filho,
                                    ),
                                    icon: const Icon(
                                      Icons.edit_note,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      'Editar Ficha / Autorizações',
                                    ),
                                  ),
                                  FilledButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => CarteirinhaScreen(
                                            alunoId: filho.id,
                                          ),
                                        ),
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.verdePrincipal,
                                    ),
                                    icon: const Icon(Icons.badge_outlined, size: 18),
                                    label: const Text('Ver Carteirinha / QR'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgeStatus extends StatelessWidget {
  final String label;
  final Color cor;
  final IconData icone;

  const _BadgeStatus({
    required this.label,
    required this.cor,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cor.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 14, color: cor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }
}
