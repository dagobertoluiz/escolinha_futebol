import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/aluno.dart';
import '../models/encontro.dart';
import '../models/turma.dart';
import '../providers/escolinha_provider.dart';
import '../services/pdf_service.dart';
import '../services/planilha_service.dart';
import '../services/whatsapp_service.dart';
import '../theme/app_theme.dart';
import '../widgets/health_alert_badges.dart';
import '../widgets/turma_chip_selector.dart';
import 'qr_presenca_screen.dart';

class FrequenciaScreen extends StatefulWidget {
  const FrequenciaScreen({super.key});

  @override
  State<FrequenciaScreen> createState() => _FrequenciaScreenState();
}

class _FrequenciaScreenState extends State<FrequenciaScreen> {
  Turma _turma = Turma.sub7;
  int _mes = DateTime.now().month;
  int _ano = DateTime.now().year;
  String? _encontroSelecionadoId;

  static const _mesesNomes = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  void _mudarMes(int delta) {
    setState(() {
      var novoMes = _mes + delta;
      var novoAno = _ano;
      if (novoMes < 1) {
        novoMes = 12;
        novoAno--;
      } else if (novoMes > 12) {
        novoMes = 1;
        novoAno++;
      }
      _mes = novoMes;
      _ano = novoAno;
      _encontroSelecionadoId = null;
    });
  }

  String _formatarDiaMes(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
  }

  Future<void> _abrirDialogoNovoEncontro(
    BuildContext context, {
    Encontro? existente,
  }) async {
    final provider = context.read<EscolinhaProvider>();
    final temaPadrao = provider.cronogramaDoMes(_mes).temaGerador;

    DateTime data = existente?.data ??
        DateTime(
          _ano,
          _mes,
          DateTime.now().month == _mes && DateTime.now().year == _ano
              ? DateTime.now().day
              : 1,
        );
    final monitoresCtrl = TextEditingController(
      text: existente?.monitores ?? '',
    );
    final temaCtrl = TextEditingController(
      text: existente?.temaPedagogico.isNotEmpty == true
          ? existente!.temaPedagogico
          : temaPadrao,
    );

    final salvo = await showDialog<Encontro>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              title: Text(
                existente == null
                    ? 'Novo Encontro (${_turma.label})'
                    : 'Editar Encontro',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: Text(
                        'Data: ${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}',
                      ),
                      trailing: TextButton(
                        onPressed: () async {
                          final escolhida = await showDatePicker(
                            context: ctx,
                            initialDate: data,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2035),
                            locale: const Locale('pt', 'BR'),
                          );
                          if (escolhida != null) {
                            setModalState(() => data = escolhida);
                          }
                        },
                        child: const Text('Alterar'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: monitoresCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Monitor(es) / Pais Responsáveis',
                        hintText: 'Ex.: Prof. João / Mãe da Sofia',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: temaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tema Pedagógico do Mês',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final enc = Encontro(
                      id: existente?.id ??
                          'enc_${DateTime.now().microsecondsSinceEpoch}',
                      data: data,
                      turma: _turma,
                      monitores: monitoresCtrl.text.trim(),
                      temaPedagogico: temaCtrl.text.trim(),
                    );
                    Navigator.pop(ctx, enc);
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );

    monitoresCtrl.dispose();
    temaCtrl.dispose();

    if (salvo != null && mounted) {
      await provider.criarOuAtualizarEncontro(salvo);
      setState(() {
        _mes = salvo.data.month;
        _ano = salvo.data.year;
        _encontroSelecionadoId = salvo.id;
      });
    }
  }

  Future<void> _editarObservacao(
    BuildContext context,
    Encontro encontro,
    Aluno aluno,
    RegistroFrequencia? atual,
  ) async {
    final provider = context.read<EscolinhaProvider>();
    final ctrl = TextEditingController(text: atual?.observacao ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Observação — ${aluno.nomeCompleto}'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Ex.: Chegou atrasado, ajudou na organização, saiu com o pai...',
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
    if (ok == true) {
      await provider.registrarFrequencia(
        encontroId: encontro.id,
        alunoId: aluno.id,
        status: atual?.status ?? StatusPresenca.presente,
        cartoesVerdes: atual?.cartoesVerdes ?? 0,
        observacao: ctrl.text.trim(),
      );
    }
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final alunosDaTurma = provider.alunosPorTurma(_turma);
    final encontros = provider.encontrosPorMesTurma(
      ano: _ano,
      mes: _mes,
      turma: _turma,
    );
    final cronogramaMes = provider.cronogramaDoMes(_mes);

    Encontro? encontroAtivo;
    if (encontros.isNotEmpty) {
      encontroAtivo = encontros.firstWhere(
        (e) => e.id == _encontroSelecionadoId,
        orElse: () => encontros.last,
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Frequência e Cartões Verdes'),
        actions: [
          IconButton(
            tooltip: 'Escanear QR Code da Carteirinha',
            icon: const Icon(Icons.qr_code_scanner, color: AppTheme.amarelo),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QrPresencaScreen(
                    encontroPreferencial: encontroAtivo,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Exportar Planilha Excel (.csv) com Entrada e Saída',
            icon: const Icon(Icons.table_view_outlined),
            onPressed: () async {
              try {
                final caminho = await PlanilhaService.exportarFrequenciaMensalCsv(
                  ano: _ano,
                  mes: _mes,
                  nomeMes: _mesesNomes[_mes - 1],
                  turma: _turma,
                  alunos: alunosDaTurma,
                  encontros: encontros,
                  provider: provider,
                );
                if (context.mounted && caminho != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Planilha exportada com sucesso: $caminho'),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erro ao exportar planilha: $e')),
                  );
                }
              }
            },
          ),
          IconButton(
            tooltip: 'Exportar Lista Mensal em PDF',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () {
              PdfService.imprimirOuCompartilharFrequenciaMensal(
                ano: _ano,
                mes: _mes,
                nomeMes: _mesesNomes[_mes - 1],
                turma: _turma,
                temaPedagogico: cronogramaMes.temaGerador,
                alunos: alunosDaTurma,
                encontros: encontros,
                provider: provider,
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirDialogoNovoEncontro(context),
        icon: const Icon(Icons.add),
        label: const Text('Novo Encontro'),
      ),
      body: Column(
        children: [
          // Filtros de Mês/Ano e Turma
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _mudarMes(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '${_mesesNomes[_mes - 1]} / $_ano',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.verdeEscuro,
                            ),
                          ),
                          Text(
                            'Tema: ${cronogramaMes.temaGerador}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _mudarMes(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TurmaChipSelector(
                  selecionada: _turma,
                  incluirTodas: false,
                  onChanged: (t) {
                    if (t != null) {
                      setState(() {
                        _turma = t;
                        _encontroSelecionadoId = null;
                      });
                    }
                  },
                ),
                if (encontros.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int i = 0; i < encontros.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              selected: encontros[i].id == encontroAtivo?.id,
                              label: Text(
                                'Enc. ${i + 1} (${_formatarDiaMes(encontros[i].data)})',
                              ),
                              onSelected: (_) => setState(
                                () => _encontroSelecionadoId = encontros[i].id,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Barra de info do encontro ativo
          if (encontroAtivo != null)
            Container(
              width: double.infinity,
              color: AppTheme.verdeClaro,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  Text(
                    encontroAtivo.monitores.isEmpty
                        ? 'Monitores: Não informado'
                        : 'Monitores: ${encontroAtivo.monitores}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.verdeEscuro,
                    ),
                  ),
                  Wrap(
                    spacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: () async {
                          for (final aluno in alunosDaTurma) {
                            final reg = provider.obterFrequencia(
                              encontroAtivo!.id,
                              aluno.id,
                            );
                            if (reg == null) {
                              await provider.registrarFrequencia(
                                encontroId: encontroAtivo.id,
                                alunoId: aluno.id,
                                status: StatusPresenca.presente,
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.done_all, size: 18),
                        label: const Text('Todos P'),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.azulMarinho,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () async {
                          final liberados = await provider.registrarSaidaEmLote(
                            encontroId: encontroAtivo!.id,
                            alunosDaTurma: alunosDaTurma,
                          );
                          if (!context.mounted) return;
                          if (liberados.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Nenhum aluno presente aguardando saída neste encontro.',
                                ),
                              ),
                            );
                            return;
                          }
                          final agora = DateTime.now();
                          final horaFmt =
                              '${agora.hour.toString().padLeft(2, '0')}:${agora.minute.toString().padLeft(2, '0')}';
                          final avisarGrupo = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Saída em Lote Registrada!'),
                              content: Text(
                                'Saída marcada às $horaFmt para ${liberados.length} atleta(s) da turma ${_turma.label}.\n\nDeseja enviar o aviso no grupo de WhatsApp dos pais?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Agora não'),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  icon: const Icon(Icons.chat, size: 18),
                                  label: const Text('Avisar no WhatsApp'),
                                ),
                              ],
                            ),
                          );
                          if (avisarGrupo == true) {
                            final msg =
                                WhatsAppService.montarMensagemSaidaEmLote(
                              turmaLabel: _turma.label,
                              horaSaida: horaFmt,
                              alunos: liberados,
                            );
                            await WhatsAppService.abrirConversa(
                              telefone: '',
                              mensagem: msg,
                            );
                          }
                        },
                        icon: const Icon(Icons.logout, size: 16),
                        label: const Text(
                          'Saída em Lote',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Editar encontro',
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () => _abrirDialogoNovoEncontro(
                          context,
                          existente: encontroAtivo,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Excluir encontro',
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: AppTheme.vermelhoAlerta,
                        ),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Excluir encontro?'),
                              content: const Text(
                                'As presenças e cartões verdes deste dia serão removidos.',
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
                          if (ok == true) {
                            await provider.excluirEncontro(encontroAtivo!.id);
                            setState(() => _encontroSelecionadoId = null);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Conteúdo principal
          Expanded(
            child: alunosDaTurma.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Nenhuma criança cadastrada na turma ${_turma.label}.\nCadastre os alunos na aba "Crianças".',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ),
                  )
                : encontroAtivo == null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.event_note_outlined,
                                size: 56,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Nenhum encontro registrado em ${_mesesNomes[_mes - 1]}/$_ano para ${_turma.label}.\nToque em "Novo Encontro" para iniciar a chamada!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                        itemCount: alunosDaTurma.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final aluno = alunosDaTurma[index];
                          final reg = provider.obterFrequencia(
                            encontroAtivo!.id,
                            aluno.id,
                          );
                          final cartoesNoDia = reg?.cartoesVerdes ?? 0;

                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: AppTheme.verdeClaro,
                                        child: Text(
                                          '${index + 1}'.padLeft(2, '0'),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.verdeEscuro,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              aluno.nomeCompleto,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            if (aluno.blocoApto.isNotEmpty)
                                              Text(
                                                aluno.blocoApto,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Observação do encontro',
                                        icon: Icon(
                                          reg?.observacao.isNotEmpty == true
                                              ? Icons.comment
                                              : Icons.add_comment_outlined,
                                          color: reg?.observacao.isNotEmpty ==
                                                  true
                                              ? AppTheme.azulMarinho
                                              : Colors.grey,
                                        ),
                                        onPressed: () => _editarObservacao(
                                          context,
                                          encontroAtivo!,
                                          aluno,
                                          reg,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (aluno.possuiAlertaSaude ||
                                      !aluno.autorizaFotosVideos) ...[
                                    const SizedBox(height: 6),
                                    HealthAlertBadges(aluno: aluno),
                                  ],
                                  if (aluno.acompanhanteNome
                                      .trim()
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Saída autorizada: ${aluno.acompanhanteNome} (${aluno.acompanhanteParentesco})',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                  if (reg?.observacao.isNotEmpty == true) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Obs.: ${reg!.observacao}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontStyle: FontStyle.italic,
                                        color: AppTheme.azulMarinho,
                                      ),
                                    ),
                                  ],
                                  const Divider(height: 16),
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 12,
                                    runSpacing: 8,
                                    children: [
                                      // Botões P / F / J
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: StatusPresenca.values
                                            .map((st) {
                                          final ativo = reg?.status == st;
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              right: 6,
                                            ),
                                            child: ChoiceChip(
                                              selected: ativo,
                                              selectedColor:
                                                  st.cor.withValues(alpha: 0.2),
                                              label: Text(
                                                '${st.sigla} - ${st.label}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: ativo
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                  color: ativo
                                                      ? st.cor
                                                      : Colors.black87,
                                                ),
                                              ),
                                              onSelected: (_) async {
                                                final salvo = await provider
                                                    .registrarFrequencia(
                                                  encontroId: encontroAtivo!.id,
                                                  alunoId: aluno.id,
                                                  status: st,
                                                );
                                                if (st ==
                                                        StatusPresenca
                                                            .presente &&
                                                    context.mounted) {
                                                  final horaEnt =
                                                      salvo.horaEntradaFormatada ??
                                                          '';
                                                  ScaffoldMessenger.of(context)
                                                      .hideCurrentSnackBar();
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Entrada de ${aluno.nomeCompleto} registrada às $horaEnt!',
                                                      ),
                                                      action: SnackBarAction(
                                                        label: 'AVISAR PAI',
                                                        onPressed: () {
                                                          final msg =
                                                              WhatsAppService
                                                                  .montarMensagemEntrada(
                                                            aluno: aluno,
                                                            horaEntrada:
                                                                horaEnt,
                                                          );
                                                          WhatsAppService
                                                              .abrirConversa(
                                                            telefone:
                                                                aluno.whatsapp,
                                                            mensagem: msg,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                            ),
                                          );
                                        }).toList(),
                                      ),

                                      // Cartões Verdes ★
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.verdeClaro,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.star,
                                              size: 18,
                                              color: AppTheme.verdePrincipal,
                                            ),
                                            const SizedBox(width: 4),
                                            const Text(
                                              'Cartão Verde:',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: AppTheme.verdeEscuro,
                                              ),
                                            ),
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              icon: const Icon(
                                                Icons.remove_circle_outline,
                                                size: 20,
                                              ),
                                              onPressed: cartoesNoDia > 0
                                                  ? () => provider
                                                      .alterarCartoesVerdes(
                                                        encontroId:
                                                            encontroAtivo!.id,
                                                        alunoId: aluno.id,
                                                        delta: -1,
                                                      )
                                                  : null,
                                            ),
                                            Text(
                                              '$cartoesNoDia',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              icon: const Icon(
                                                Icons.add_circle,
                                                size: 20,
                                                color: AppTheme.verdePrincipal,
                                              ),
                                              onPressed: () =>
                                                  provider.alterarCartoesVerdes(
                                                encontroId: encontroAtivo!.id,
                                                alunoId: aluno.id,
                                                delta: 1,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Faixa de Horários (Entrada / Saída Individual) + Aviso WhatsApp aos Pais
                                  if (reg?.status ==
                                      StatusPresenca.presente) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.fundo,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.login,
                                                size: 16,
                                                color: AppTheme.verdePrincipal,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Entrada: ${reg?.horaEntradaFormatada ?? "--:--"}',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.verdeEscuro,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (reg?.horaSaidaFormatada != null)
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.logout,
                                                  size: 16,
                                                  color: AppTheme.azulMarinho,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Saída: ${reg!.horaSaidaFormatada}',
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppTheme.azulMarinho,
                                                  ),
                                                ),
                                              ],
                                            )
                                          else
                                            OutlinedButton.icon(
                                              style: OutlinedButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                visualDensity:
                                                    VisualDensity.compact,
                                              ),
                                              onPressed: () async {
                                                final atualizado = await provider
                                                    .registrarSaidaIndividual(
                                                  encontroId: encontroAtivo!.id,
                                                  alunoId: aluno.id,
                                                );
                                                if (!context.mounted) return;
                                                final horaSai = atualizado
                                                        .horaSaidaFormatada ??
                                                    '';
                                                ScaffoldMessenger.of(context)
                                                    .hideCurrentSnackBar();
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Saída de ${aluno.nomeCompleto} registrada às $horaSai!',
                                                    ),
                                                    action: SnackBarAction(
                                                      label: 'AVISAR PAI',
                                                      onPressed: () {
                                                        final msg = WhatsAppService
                                                            .montarMensagemSaidaIndividual(
                                                          aluno: aluno,
                                                          horaEntrada: atualizado
                                                              .horaEntradaFormatada,
                                                          horaSaida: horaSai,
                                                        );
                                                        WhatsAppService
                                                            .abrirConversa(
                                                          telefone:
                                                              aluno.whatsapp,
                                                          mensagem: msg,
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.logout,
                                                size: 15,
                                              ),
                                              label: const Text(
                                                'Registrar Saída',
                                                style: TextStyle(fontSize: 12),
                                              ),
                                            ),
                                          TextButton.icon(
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            onPressed: () {
                                              final temSaida =
                                                  reg?.horaSaidaFormatada !=
                                                      null;
                                              final msg = temSaida
                                                  ? WhatsAppService
                                                      .montarMensagemSaidaIndividual(
                                                      aluno: aluno,
                                                      horaEntrada: reg
                                                          ?.horaEntradaFormatada,
                                                      horaSaida: reg!
                                                          .horaSaidaFormatada!,
                                                    )
                                                  : WhatsAppService
                                                      .montarMensagemEntrada(
                                                      aluno: aluno,
                                                      horaEntrada: reg
                                                              ?.horaEntradaFormatada ??
                                                          '',
                                                    );
                                              WhatsAppService.abrirConversa(
                                                telefone: aluno.whatsapp,
                                                mensagem: msg,
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.chat,
                                              size: 15,
                                              color: AppTheme.verdePrincipal,
                                            ),
                                            label: Text(
                                              reg?.horaSaidaFormatada != null
                                                  ? 'Avisar Saída'
                                                  : 'Avisar Entrada',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.verdePrincipal,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
