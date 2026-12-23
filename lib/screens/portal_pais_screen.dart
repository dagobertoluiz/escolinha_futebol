import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../marca.dart';
import '../models/aluno.dart';
import '../models/encontro.dart';
import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';
import '../widgets/foto_atleta_animada.dart';
import '../widgets/proximo_treino_card.dart';
import 'aluno_form_screen.dart';
import 'carteirinha_screen.dart';
import 'home_shell.dart' show voltarAoSiteDaDemo;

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
      style: FieldStyle.jogoSuave,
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
                  Marca.icone,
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sports_soccer,
                          size: 18,
                          color: Colors.white,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            Marca.nomeCaps,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      Marca.responsaveis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textoNoEscuro,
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
              onPressed: () => Marca.wr
                  ? voltarAoSiteDaDemo()
                  : provider.sairDaNuvem(),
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
                                ? 'Olá, $nomeResp!'
                                : 'Bem-vindo(a) à Área dos Responsáveis!',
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
                                color: AppTheme.textoNoEscuro,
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

                  // Próximo Treino (com cronômetro ao vivo) + Tema do Mês
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final ladoALado = constraints.maxWidth >= 640;
                      final cardTreino = ProximoTreinoCard(
                        treino: treino,
                        modoMonitor: false,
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
                                    width: 56,
                                    height: 56,
                                    circular: true,
                                    mostrarTag: false,
                                    iniciais: filho.nomeCompleto.isNotEmpty
                                        ? filho.nomeCompleto[0].toUpperCase()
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
                  const SizedBox(height: 18),

                  // Frequência do filho — dados reais da chamada.
                  // Não há "avisos" como dado separado no app: os avisos
                  // abaixo vêm da observação do próximo treino.
                  const Row(
                    children: [
                      Icon(
                        Icons.fact_check_outlined,
                        color: AppTheme.verdeEscuro,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Frequência',
                          style: TextStyle(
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
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'A frequência do seu filho aparece aqui depois que a ficha for preenchida e a primeira chamada for registrada.',
                          style: TextStyle(color: AppTheme.textoSec),
                        ),
                      ),
                    )
                  else
                    ...filhos.map((filho) {
                      final encontrosPorId = {
                        for (final e in provider.encontros) e.id: e,
                      };
                      final registrosRecentes = provider.frequencias
                          .where((f) => f.alunoId == filho.id)
                          .toList()
                        ..sort((a, b) {
                          final da = encontrosPorId[a.encontroId]?.data;
                          final db = encontrosPorId[b.encontroId]?.data;
                          if (da == null || db == null) return 0;
                          return db.compareTo(da);
                        });
                      return _FrequenciaFilhoCard(
                        filho: filho,
                        presentes: provider.totalPresencasAluno(filho.id),
                        faltas: provider.totalFaltasAluno(filho.id),
                        cartoesVerdes:
                            provider.totalCartoesVerdesAluno(filho.id),
                        registrosRecentes:
                            registrosRecentes.take(3).toList(),
                        encontrosPorId: encontrosPorId,
                      );
                    }),

                  const SizedBox(height: 18),

                  // Avisos — observação do próximo treino, quando houver.
                  const Row(
                    children: [
                      Icon(
                        Icons.campaign_outlined,
                        color: AppTheme.verdeEscuro,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Avisos',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.verdeEscuro,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (treino.observacao.trim().isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Nenhum aviso no momento. Os avisos dos monitores e as observações do próximo treino aparecem aqui.',
                          style: TextStyle(color: AppTheme.textoSec),
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.campaign_outlined,
                                  color: AppTheme.verdePrincipal,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Próximo treino: ${treino.dataFormatada} • ${treino.horarioFormatado}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.verdeEscuro,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              treino.observacao,
                              style: const TextStyle(height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 18),

                  // Rateio e uniforme — tamanho informado na ficha.
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.checkroom_outlined,
                                color: AppTheme.verdePrincipal,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Rateio e uniforme',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: AppTheme.verdeEscuro,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Uniformes e todo o material são comprados em grupo pelo custo e divididos igualmente entre os pais. Não há venda nem lucro — o foco é a diversão das crianças.',
                            style: TextStyle(
                              color: AppTheme.textoSec,
                              height: 1.4,
                            ),
                          ),
                          if (filhos.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final filho in filhos)
                                  Chip(
                                    avatar: const Icon(
                                      Icons.checkroom_outlined,
                                      size: 16,
                                      color: AppTheme.verdePrincipal,
                                    ),
                                    label: Text(
                                      '${filho.nomeCompleto.split(' ').first}: camisa ${filho.tamanhoCamisa.isEmpty ? 'a confirmar' : filho.tamanhoCamisa}',
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Para mudar o tamanho, edite a ficha do atleta.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textoSec,
                              ),
                            ),
                          ],
                        ],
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

/// Frequência de um filho, com dados reais da chamada.
///
/// Quando ainda não há nenhum registro, mostra zeros acompanhados de um
/// texto explicativo — nunca inventa presença ou falta.
class _FrequenciaFilhoCard extends StatelessWidget {
  const _FrequenciaFilhoCard({
    required this.filho,
    required this.presentes,
    required this.faltas,
    required this.cartoesVerdes,
    required this.registrosRecentes,
    required this.encontrosPorId,
  });

  final Aluno filho;
  final int presentes;
  final int faltas;
  final int cartoesVerdes;
  final List<RegistroFrequencia> registrosRecentes;
  final Map<String, Encontro> encontrosPorId;

  static String _formatarData(DateTime d) {
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    return '$dia/$mes/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final semRegistros = presentes + faltas == 0 && registrosRecentes.isEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              filho.nomeCompleto,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _ContadorFrequencia(
                  label: 'Presenças',
                  valor: presentes,
                  cor: AppTheme.verdePrincipal,
                ),
                _ContadorFrequencia(
                  label: 'Faltas',
                  valor: faltas,
                  cor: AppTheme.vermelhoAlerta,
                ),
                _ContadorFrequencia(
                  label: 'Cartões verdes',
                  valor: cartoesVerdes,
                  cor: AppTheme.dourado,
                ),
              ],
            ),
            if (semRegistros) ...[
              const SizedBox(height: 8),
              const Text(
                'Ainda não há registros de chamada para este atleta.',
                style: TextStyle(fontSize: 12.5, color: AppTheme.textoSec),
              ),
            ] else ...[
              const SizedBox(height: 8),
              for (final reg in registrosRecentes)
                _LinhaRegistroFrequencia(
                  registro: reg,
                  encontro: encontrosPorId[reg.encontroId],
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContadorFrequencia extends StatelessWidget {
  const _ContadorFrequencia({
    required this.label,
    required this.valor,
    required this.cor,
  });

  final String label;
  final int valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$valor',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: cor,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppTheme.textoSec),
          ),
        ],
      ),
    );
  }
}

class _LinhaRegistroFrequencia extends StatelessWidget {
  const _LinhaRegistroFrequencia({required this.registro, this.encontro});

  final RegistroFrequencia registro;
  final Encontro? encontro;

  @override
  Widget build(BuildContext context) {
    final data = encontro == null
        ? 'Data a confirmar'
        : _FrequenciaFilhoCard._formatarData(encontro!.data);
    final status = registro.status;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(
            status == StatusPresenca.presente
                ? Icons.check_circle_outline
                : status == StatusPresenca.falta
                    ? Icons.cancel_outlined
                    : Icons.schedule_outlined,
            size: 18,
            color: status.cor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$data • ${status.label}'
              '${registro.observacao.trim().isNotEmpty ? ' — ${registro.observacao.trim()}' : ''}',
              style: const TextStyle(fontSize: 13),
            ),
          ),
          if (registro.cartoesVerdes > 0)
            Text(
              '★ ${registro.cartoesVerdes}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.dourado,
              ),
            ),
        ],
      ),
    );
  }
}
