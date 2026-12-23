import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/aluno.dart';
import '../models/encontro.dart';
import '../models/turma.dart';
import '../models/visitante_treino.dart';
import '../providers/escolinha_provider.dart';
import '../services/whatsapp_service.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';
import '../widgets/foto_atleta_animada.dart';
import '../widgets/health_alert_badges.dart';
import 'qr_presenca_screen.dart';

/// Tela de presença rápida aberta a partir do card "Próximo treino":
/// - Lista todas as crianças cadastradas no site com botão de marcar presença
///   manualmente OU abrir o leitor de QR Code ao lado.
/// - Permite registrar crianças visitantes (ainda não cadastradas) que estão
///   fazendo o treino do dia.
/// - Dispara avisos prontos no WhatsApp do grupo e/ou no privado dos pais
///   informando que a criança deu entrada no treino.
class PresencaTreinoScreen extends StatefulWidget {
  const PresencaTreinoScreen({super.key});

  @override
  State<PresencaTreinoScreen> createState() => _PresencaTreinoScreenState();
}

class _PresencaTreinoScreenState extends State<PresencaTreinoScreen> {
  final _buscaCtrl = TextEditingController();
  final _visitanteNomeCtrl = TextEditingController();
  final _visitanteRespCtrl = TextEditingController();
  final _visitanteTelCtrl = TextEditingController();

  Turma? _filtroTurma;
  Turma _turmaVisitante = Turma.sub7;
  bool _salvandoVisitante = false;

  @override
  void dispose() {
    _buscaCtrl.dispose();
    _visitanteNomeCtrl.dispose();
    _visitanteRespCtrl.dispose();
    _visitanteTelCtrl.dispose();
    super.dispose();
  }

  DateTime _dataTreinoHoje() {
    final hoje = DateTime.now();
    return DateTime(hoje.year, hoje.month, hoje.day);
  }

  String _horaAtualFormatada() {
    final agora = DateTime.now();
    final hh = agora.hour.toString().padLeft(2, '0');
    final mm = agora.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _abrirLeitorQr() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const QrPresencaScreen()),
    );
  }

  void _enviarWhatsAppGrupo({
    required String nomeCrianca,
    required String turmaLabel,
    required String horaEntrada,
    required String local,
    bool ehVisitante = false,
  }) {
    final msg = WhatsAppService.montarMensagemEntradaGrupo(
      nomeCrianca: nomeCrianca,
      turmaLabel: turmaLabel,
      horaEntrada: horaEntrada,
      ehVisitante: ehVisitante,
      local: local,
    );
    WhatsAppService.abrirConversa(telefone: '', mensagem: msg);
  }

  void _enviarWhatsAppPaisAluno({
    required Aluno aluno,
    required String horaEntrada,
  }) {
    final msg = WhatsAppService.montarMensagemEntrada(
      aluno: aluno,
      horaEntrada: horaEntrada,
    );
    WhatsAppService.abrirConversa(telefone: aluno.whatsapp, mensagem: msg);
  }

  void _enviarWhatsAppPaisVisitante(VisitanteTreino visitante) {
    final msg = WhatsAppService.montarMensagemEntradaResponsavelLivre(
      nomeCrianca: visitante.nome,
      turmaLabel: visitante.turma.label,
      horaEntrada: visitante.horaEntrada,
      responsavelNome: visitante.responsavelNome,
    );
    WhatsAppService.abrirConversa(
      telefone: visitante.whatsapp,
      mensagem: msg,
    );
  }

  Future<void> _mostrarDialogoAvisosEntrada({
    required String nomeCrianca,
    required String turmaLabel,
    required String horaEntrada,
    required String local,
    required bool ehVisitante,
    required VoidCallback onAvisarPais,
    String? infoTelefonePais,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.verdePrincipal),
            SizedBox(width: 8),
            Expanded(child: Text('Entrada registrada!')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$nomeCrianca ($turmaLabel) deu entrada às $horaEntrada.',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Escolha abaixo para disparar o aviso no WhatsApp do grupo e/ou diretamente para os pais:',
              style: TextStyle(fontSize: 13.5),
            ),
            if (infoTelefonePais != null && infoTelefonePais.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'WhatsApp cadastrado do responsável: $infoTelefonePais',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textoSec,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  _enviarWhatsAppGrupo(
                    nomeCrianca: nomeCrianca,
                    turmaLabel: turmaLabel,
                    horaEntrada: horaEntrada,
                    local: local,
                    ehVisitante: ehVisitante,
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.verdePrincipal,
                ),
                icon: const Icon(Icons.groups, size: 19),
                label: const Text('Avisar no Grupo do WhatsApp'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAvisarPais,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.amarelo,
                  foregroundColor: AppTheme.amareloTexto,
                ),
                icon: const Icon(Icons.chat_outlined, size: 18),
                label: const Text(
                  'Avisar no WhatsApp dos Pais',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Concluir'),
          ),
        ],
      ),
    );
  }

  Future<void> _marcarPresencaAluno(Aluno aluno) async {
    final provider = context.read<EscolinhaProvider>();
    final data = _dataTreinoHoje();
    final reg = await provider.marcarEntradaManual(aluno: aluno, data: data);
    if (!mounted) return;

    final hora = reg.horaEntradaFormatada ?? _horaAtualFormatada();
    await _mostrarDialogoAvisosEntrada(
      nomeCrianca: aluno.nomeCompleto,
      turmaLabel: aluno.turma.label,
      horaEntrada: hora,
      local: provider.proximoTreino.local,
      ehVisitante: false,
      infoTelefonePais: aluno.whatsapp.trim(),
      onAvisarPais: () => _enviarWhatsAppPaisAluno(
        aluno: aluno,
        horaEntrada: hora,
      ),
    );
  }

  Future<void> _registrarVisitante() async {
    final nome = _visitanteNomeCtrl.text.trim();
    if (nome.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe o nome da criança visitante para registrar.'),
        ),
      );
      return;
    }

    setState(() => _salvandoVisitante = true);
    try {
      final provider = context.read<EscolinhaProvider>();
      final visitante = await provider.adicionarVisitanteTreino(
        nome: nome,
        turma: _turmaVisitante,
        responsavelNome: _visitanteRespCtrl.text.trim(),
        whatsapp: _visitanteTelCtrl.text.trim(),
        data: _dataTreinoHoje(),
      );
      if (!mounted) return;

      _visitanteNomeCtrl.clear();
      _visitanteRespCtrl.clear();
      _visitanteTelCtrl.clear();

      await _mostrarDialogoAvisosEntrada(
        nomeCrianca: visitante.nome,
        turmaLabel: visitante.turma.label,
        horaEntrada: visitante.horaEntrada,
        local: provider.proximoTreino.local,
        ehVisitante: true,
        infoTelefonePais: visitante.whatsapp,
        onAvisarPais: () => _enviarWhatsAppPaisVisitante(visitante),
      );
    } finally {
      if (mounted) setState(() => _salvandoVisitante = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final dataHoje = _dataTreinoHoje();
    final treino = provider.proximoTreino;
    final fundoEscuro = provider.estiloFundo.escuro;
    final corTituloSecao = fundoEscuro ? Colors.white : AppTheme.verdeEscuro;

    final termo = _buscaCtrl.text.trim().toLowerCase();
    final alunosFiltrados = provider.alunosAtivos.where((a) {
      if (_filtroTurma != null && a.turma != _filtroTurma) return false;
      if (termo.isNotEmpty &&
          !a.nomeCompleto.toLowerCase().contains(termo) &&
          !a.responsavelNome.toLowerCase().contains(termo)) {
        return false;
      }
      return true;
    }).toList();

    final visitantesHoje = provider.visitantesDoDia(dataHoje);

    int totalCadastradosPresentes = 0;
    for (final a in provider.alunosAtivos) {
      final reg = provider.obterFrequenciaDoDia(aluno: a, data: dataHoje);
      if (reg != null && reg.status == StatusPresenca.presente) {
        totalCadastradosPresentes++;
      }
    }
    final totalEmQuadra = totalCadastradosPresentes + visitantesHoje.length;

    return FieldBackground(
      style: provider.estiloFundo,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Presença do Treino'),
          actions: [
            TextButton.icon(
              onPressed: _abrirLeitorQr,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.qr_code_scanner, size: 20),
              label: const Text('Via QR Code'),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Cabeçalho resumo + botão rápido de QR Code
                Card(
                  color: Colors.white.withValues(alpha: 0.94),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${treino.dataFormatada} • ${treino.horarioFormatado}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: AppTheme.verdeEscuro,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$totalEmQuadra em quadra ($totalCadastradosPresentes cadastrados + ${visitantesHoje.length} visitantes)',
                              style: const TextStyle(
                                color: AppTheme.textoSec,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                        FilledButton.icon(
                          onPressed: _abrirLeitorQr,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.verdePrincipal,
                          ),
                          icon: const Icon(Icons.qr_code_scanner, size: 19),
                          label: const Text('Fazer presença via QR Code'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Criança ainda não cadastrada (visitante no treino)
                Card(
                  color: Colors.white.withValues(alpha: 0.94),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.person_add_alt_1,
                              color: AppTheme.verdePrincipal,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Criança ainda não cadastrada (Visitante)',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.verdeEscuro,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Se chegou alguma criança nova para treinar hoje sem cadastro no site, anote aqui para registrar a entrada e avisar no WhatsApp.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textoSec,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _visitanteNomeCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Nome da criança visitante *',
                            hintText: 'Ex.: João Miguel',
                            prefixIcon: Icon(Icons.child_care),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Turma:',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            for (final t in Turma.values)
                              ChoiceChip(
                                label: Text(t.label),
                                selected: _turmaVisitante == t,
                                onSelected: (_) =>
                                    setState(() => _turmaVisitante = t),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _visitanteRespCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Responsável (opcional)',
                                  hintText: 'Ex.: Maria',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _visitanteTelCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'WhatsApp pais (opcional)',
                                  hintText: '(91) 99999-9999',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed:
                                _salvandoVisitante ? null : _registrarVisitante,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.amarelo,
                              foregroundColor: AppTheme.amareloTexto,
                            ),
                            icon: const Icon(Icons.how_to_reg),
                            label: Text(
                              _salvandoVisitante
                                  ? 'Registrando...'
                                  : 'Registrar entrada e avisar no WhatsApp',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        if (visitantesHoje.isNotEmpty) ...[
                          const Divider(height: 24),
                          Text(
                            'Visitantes no treino hoje (${visitantesHoje.length})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.verdeEscuro,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final v in visitantesHoje)
                            Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF6FAF2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.borda),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${v.nome} (${v.turma.label})',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAF4DF),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          v.horaSaida != null
                                              ? 'Entrada ${v.horaEntrada} • Saída ${v.horaSaida}'
                                              : 'Entrada às ${v.horaEntrada}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.verdePrincipal,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Remover visitante',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => provider
                                            .removerVisitanteTreino(v.id),
                                        icon: const Icon(
                                          Icons.close,
                                          size: 18,
                                          color: AppTheme.textoSec,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () => _enviarWhatsAppGrupo(
                                          nomeCrianca: v.nome,
                                          turmaLabel: v.turma.label,
                                          horaEntrada: v.horaEntrada,
                                          local: treino.local,
                                          ehVisitante: true,
                                        ),
                                        icon: const Icon(Icons.groups, size: 16),
                                        label: const Text('Avisar Grupo'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () =>
                                            _enviarWhatsAppPaisVisitante(v),
                                        icon: const Icon(
                                          Icons.chat_outlined,
                                          size: 16,
                                        ),
                                        label: const Text('Avisar Pais'),
                                      ),
                                      if (v.horaSaida == null)
                                        TextButton.icon(
                                          onPressed: () => provider
                                              .registrarSaidaVisitante(v.id),
                                          icon: const Icon(
                                            Icons.logout,
                                            size: 16,
                                          ),
                                          label: const Text('Marcar saída'),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // 3. Lista de crianças cadastradas no site
                Row(
                  children: [
                    Icon(Icons.groups, color: corTituloSecao),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Crianças cadastradas (${alunosFiltrados.length})',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: corTituloSecao,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Busca + filtro por turma
                Card(
                  color: Colors.white.withValues(alpha: 0.94),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _buscaCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Buscar criança ou responsável...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _buscaCtrl.text.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _buscaCtrl.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.clear),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ChoiceChip(
                              label: const Text('Todas'),
                              selected: _filtroTurma == null,
                              onSelected: (_) =>
                                  setState(() => _filtroTurma = null),
                            ),
                            for (final t in Turma.values)
                              ChoiceChip(
                                label: Text(t.label),
                                selected: _filtroTurma == t,
                                onSelected: (_) =>
                                    setState(() => _filtroTurma = t),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                if (alunosFiltrados.isEmpty)
                  Card(
                    color: Colors.white.withValues(alpha: 0.94),
                    child: const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Nenhuma criança cadastrada encontrada com este filtro.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textoSec),
                      ),
                    ),
                  )
                else
                  ...alunosFiltrados.map((aluno) {
                    final reg = provider.obterFrequenciaDoDia(
                      aluno: aluno,
                      data: dataHoje,
                    );
                    final presente =
                        reg != null && reg.status == StatusPresenca.presente;
                    final horaEntrada =
                        reg?.horaEntradaFormatada ?? _horaAtualFormatada();
                    final horaSaida = reg?.horaSaidaFormatada;

                    return Card(
                      color: Colors.white.withValues(alpha: 0.95),
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: presente
                              ? AppTheme.verdePrincipal
                              : AppTheme.borda,
                          width: presente ? 1.5 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FotoAtletaAnimada(
                                  fotoBase64: aluno.fotoBase64,
                                  estiloCodigo: aluno.estiloFoto,
                                  width: 48,
                                  height: 48,
                                  circular: true,
                                  mostrarTag: false,
                                  iniciais: aluno.nomeCompleto.isNotEmpty
                                      ? aluno.nomeCompleto[0].toUpperCase()
                                      : 'A',
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        aluno.nomeCompleto,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${aluno.turma.label} • ${aluno.idade} anos${aluno.responsavelNome.trim().isNotEmpty ? ' • Resp.: ${aluno.responsavelNome.trim()}' : ''}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppTheme.textoSec,
                                        ),
                                      ),
                                      if (aluno.possuiAlertaSaude ||
                                          !aluno.autorizaFotosVideos) ...[
                                        const SizedBox(height: 6),
                                        HealthAlertBadges(
                                          aluno: aluno,
                                          compacto: true,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (presente)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEAF4DF),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      horaSaida != null
                                          ? 'Saída $horaSaida'
                                          : 'Entrada $horaEntrada',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.verdePrincipal,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (!presente)
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _marcarPresencaAluno(aluno),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.verdePrincipal,
                                    ),
                                    icon: const Icon(
                                      Icons.check_circle_outline,
                                      size: 18,
                                    ),
                                    label: const Text('Marcar presença'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _abrirLeitorQr,
                                    icon: const Icon(
                                      Icons.qr_code_scanner,
                                      size: 18,
                                    ),
                                    label: const Text('Via QR Code'),
                                  ),
                                ],
                              )
                            else
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _enviarWhatsAppGrupo(
                                      nomeCrianca: aluno.nomeCompleto,
                                      turmaLabel: aluno.turma.label,
                                      horaEntrada: horaEntrada,
                                      local: treino.local,
                                    ),
                                    icon: const Icon(Icons.groups, size: 17),
                                    label: const Text('Avisar Grupo'),
                                  ),
                                  FilledButton.icon(
                                    onPressed: () => _enviarWhatsAppPaisAluno(
                                      aluno: aluno,
                                      horaEntrada: horaEntrada,
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.amarelo,
                                      foregroundColor: AppTheme.amareloTexto,
                                    ),
                                    icon: const Icon(
                                      Icons.chat_outlined,
                                      size: 17,
                                    ),
                                    label: const Text(
                                      'Avisar Pais',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (horaSaida == null)
                                    TextButton.icon(
                                      onPressed: () =>
                                          provider.marcarSaidaManual(
                                        aluno: aluno,
                                        data: dataHoje,
                                      ),
                                      icon: const Icon(Icons.logout, size: 17),
                                      label: const Text('Marcar saída'),
                                    ),
                                  IconButton(
                                    tooltip: 'Abrir leitor QR Code',
                                    onPressed: _abrirLeitorQr,
                                    icon: const Icon(
                                      Icons.qr_code_scanner,
                                      size: 20,
                                      color: AppTheme.textoSec,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
