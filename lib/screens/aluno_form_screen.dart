import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/aluno.dart';
import '../models/turma.dart';
import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';
import '../widgets/foto_atleta_animada.dart';

class AlunoFormScreen extends StatefulWidget {
  final Aluno? alunoExistente;
  final bool modoResponsavel;

  const AlunoFormScreen({
    super.key,
    this.alunoExistente,
    this.modoResponsavel = false,
  });

  @override
  State<AlunoFormScreen> createState() => _AlunoFormScreenState();
}

class _AlunoFormScreenState extends State<AlunoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // 1. Dados da criança
  late final TextEditingController _nomeCtrl;
  late DateTime _dataNascimento;
  late Turma _turma;
  late final TextEditingController _blocoAptoCtrl;
  late final TextEditingController _escolaCtrl;
  late final TextEditingController _serieTurnoCtrl;
  late String _tamanhoCamisa;
  late bool _jogouOutraEscolinha;
  late final TextEditingController _ondeJogouCtrl;
  String? _fotoBase64;
  late String _estiloFoto;

  // 2. Responsável
  late final TextEditingController _respNomeCtrl;
  late String _respParentesco;
  late final TextEditingController _respParentescoOutroCtrl;
  late final TextEditingController _whatsappCtrl;
  late final TextEditingController _outroTelCtrl;
  late final TextEditingController _enderecoCtrl;
  late final TextEditingController _bairroCtrl;

  // 3. Saúde
  late bool _temDoenca;
  late final TextEditingController _qualDoencaCtrl;
  late bool _temAlergia;
  late final TextEditingController _qualAlergiaCtrl;
  late bool _tomaRemedio;
  late final TextEditingController _qualRemedioCtrl;
  late bool _temAsma;
  late final TextEditingController _qualAsmaCtrl;
  late bool _autistaTdah;
  late final TextEditingController _qualAutistaCtrl;
  late final TextEditingController _cuidadoEspecialCtrl;
  late final TextEditingController _tipoSanguineoCtrl;

  // 4. Acompanhante, Autorizações e Emergência
  late final TextEditingController _acompNomeCtrl;
  late final TextEditingController _acompParentescoCtrl;
  late bool _autorizaTreinos;
  late bool _autorizaFotos;
  late final TextEditingController _emergNomeCtrl;
  late final TextEditingController _emergTelCtrl;
  late bool _ativo;
  late bool _termoAceito;

  bool _salvando = false;

  static const _tamanhos = ['PP', 'P', 'M', 'G', 'GG'];
  static const _parentescos = ['Mãe', 'Pai', 'Avó/Avô', 'Outro'];

  @override
  void initState() {
    super.initState();
    final a = widget.alunoExistente;

    _nomeCtrl = TextEditingController(text: a?.nomeCompleto ?? '');
    _dataNascimento = a?.dataNascimento ?? DateTime(DateTime.now().year - 8, 1, 1);
    _turma = a?.turma ?? Turma.sugerirPorIdade(_calcularIdade(_dataNascimento));
    _blocoAptoCtrl = TextEditingController(text: a?.blocoApto ?? '');
    _escolaCtrl = TextEditingController(text: a?.escola ?? '');
    _serieTurnoCtrl = TextEditingController(text: a?.serieTurno ?? '');
    _tamanhoCamisa = a?.tamanhoCamisa ?? 'M';
    _jogouOutraEscolinha = a?.jogouOutraEscolinha ?? false;
    _ondeJogouCtrl = TextEditingController(text: a?.ondeJogou ?? '');
    _fotoBase64 = a?.fotoBase64;
    _estiloFoto = a?.estiloFoto ?? 'normal';

    _respNomeCtrl = TextEditingController(text: a?.responsavelNome ?? '');
    _respParentesco = _parentescos.contains(a?.responsavelParentesco)
        ? a!.responsavelParentesco
        : 'Mãe';
    _respParentescoOutroCtrl =
        TextEditingController(text: a?.responsavelParentescoOutro ?? '');
    _whatsappCtrl = TextEditingController(text: a?.whatsapp ?? '');
    _outroTelCtrl = TextEditingController(text: a?.outroTelefone ?? '');
    _enderecoCtrl = TextEditingController(
      text: a?.endereco ?? 'Condomínio Flor do Ananin',
    );
    _bairroCtrl = TextEditingController(text: a?.bairro ?? 'Ananindeua');

    _temDoenca = a?.temDoenca ?? false;
    _qualDoencaCtrl = TextEditingController(text: a?.qualDoenca ?? '');
    _temAlergia = a?.temAlergia ?? false;
    _qualAlergiaCtrl = TextEditingController(text: a?.qualAlergia ?? '');
    _tomaRemedio = a?.tomaRemedio ?? false;
    _qualRemedioCtrl = TextEditingController(text: a?.qualRemedio ?? '');
    _temAsma = a?.temAsmaCoracaoConvulsao ?? false;
    _qualAsmaCtrl = TextEditingController(text: a?.qualAsmaCoracaoConvulsao ?? '');
    _autistaTdah = a?.autistaTdahDeficiencia ?? false;
    _qualAutistaCtrl =
        TextEditingController(text: a?.qualAutistaTdahDeficiencia ?? '');
    _cuidadoEspecialCtrl = TextEditingController(text: a?.cuidadoEspecial ?? '');
    _tipoSanguineoCtrl = TextEditingController(text: a?.tipoSanguineo ?? '');

    _acompNomeCtrl = TextEditingController(text: a?.acompanhanteNome ?? '');
    _acompParentescoCtrl =
        TextEditingController(text: a?.acompanhanteParentesco ?? '');
    _autorizaTreinos = a?.autorizaTreinosJogos ?? true;
    _autorizaFotos = a?.autorizaFotosVideos ?? true;
    _emergNomeCtrl = TextEditingController(text: a?.emergenciaNome ?? '');
    _emergTelCtrl = TextEditingController(text: a?.emergenciaTelefone ?? '');
    _ativo = a?.ativo ?? true;
    _termoAceito = a != null && a.autorizacaoAssinadaEm.isNotEmpty;

    if (widget.modoResponsavel && _respNomeCtrl.text.trim().isEmpty) {
      final nomeLogado = context.read<EscolinhaProvider>().nomeExibicaoMonitor;
      if (nomeLogado.isNotEmpty) {
        _respNomeCtrl.text = nomeLogado;
      }
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _blocoAptoCtrl.dispose();
    _escolaCtrl.dispose();
    _serieTurnoCtrl.dispose();
    _ondeJogouCtrl.dispose();
    _respNomeCtrl.dispose();
    _respParentescoOutroCtrl.dispose();
    _whatsappCtrl.dispose();
    _outroTelCtrl.dispose();
    _enderecoCtrl.dispose();
    _bairroCtrl.dispose();
    _qualDoencaCtrl.dispose();
    _qualAlergiaCtrl.dispose();
    _qualRemedioCtrl.dispose();
    _qualAsmaCtrl.dispose();
    _qualAutistaCtrl.dispose();
    _cuidadoEspecialCtrl.dispose();
    _tipoSanguineoCtrl.dispose();
    _acompNomeCtrl.dispose();
    _acompParentescoCtrl.dispose();
    _emergNomeCtrl.dispose();
    _emergTelCtrl.dispose();
    super.dispose();
  }

  int _calcularIdade(DateTime nascimento) {
    final hoje = DateTime.now();
    int anos = hoje.year - nascimento.year;
    if (hoje.month < nascimento.month ||
        (hoje.month == nascimento.month && hoje.day < nascimento.day)) {
      anos--;
    }
    return anos < 0 ? 0 : anos;
  }

  String _formatarData(DateTime d) {
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    return '$dia/$mes/${d.year}';
  }

  Future<void> _selecionarFoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 480,
        maxHeight: 480,
        imageQuality: 78,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      setState(() {
        _fotoBase64 = base64Encode(bytes);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível carregar a foto: $e')),
      );
    }
  }

  /// Importa arquivo .gif animado (ou PNG/JPG/WebP) preservando todos os quadros.
  Future<void> _importarGifOuImagem() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['gif', 'png', 'jpg', 'jpeg', 'webp'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final bytes = result.files.first.bytes;
      if (bytes == null) return;
      if (bytes.length > 4 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'O arquivo é muito grande (máx. 4 MB). Escolha um GIF ou foto mais leve.',
            ),
          ),
        );
        return;
      }
      setState(() {
        _fotoBase64 = base64Encode(bytes);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível importar o GIF/imagem: $e')),
      );
    }
  }

  Future<void> _escolherDataNascimento() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _dataNascimento,
      firstDate: DateTime(2005),
      lastDate: DateTime.now(),
      locale: const Locale('pt', 'BR'),
    );
    if (escolhida == null) return;
    setState(() {
      _dataNascimento = escolhida;
      _turma = Turma.sugerirPorIdade(_calcularIdade(escolhida));
    });
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.modoResponsavel && !_termoAceito) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Marque o Termo de Autorização e Ciência antes de enviar a ficha.',
          ),
        ),
      );
      return;
    }
    setState(() => _salvando = true);

    try {
      final provider = context.read<EscolinhaProvider>();
      final existente = widget.alunoExistente;

      final aluno = Aluno(
        id: existente?.id ?? 'aluno_${DateTime.now().microsecondsSinceEpoch}',
        nomeCompleto: _nomeCtrl.text.trim(),
        dataNascimento: _dataNascimento,
        turma: _turma,
        blocoApto: _blocoAptoCtrl.text.trim(),
        escola: _escolaCtrl.text.trim(),
        serieTurno: _serieTurnoCtrl.text.trim(),
        tamanhoCamisa: _tamanhoCamisa,
        jogouOutraEscolinha: _jogouOutraEscolinha,
        ondeJogou: _jogouOutraEscolinha ? _ondeJogouCtrl.text.trim() : '',
        fotoBase64: _fotoBase64,
        estiloFoto: _estiloFoto,
        responsavelNome: _respNomeCtrl.text.trim(),
        responsavelParentesco: _respParentesco,
        responsavelParentescoOutro: _respParentesco == 'Outro'
            ? _respParentescoOutroCtrl.text.trim()
            : '',
        whatsapp: _whatsappCtrl.text.trim(),
        outroTelefone: _outroTelCtrl.text.trim(),
        endereco: _enderecoCtrl.text.trim(),
        bairro: _bairroCtrl.text.trim(),
        temDoenca: _temDoenca,
        qualDoenca: _temDoenca ? _qualDoencaCtrl.text.trim() : '',
        temAlergia: _temAlergia,
        qualAlergia: _temAlergia ? _qualAlergiaCtrl.text.trim() : '',
        tomaRemedio: _tomaRemedio,
        qualRemedio: _tomaRemedio ? _qualRemedioCtrl.text.trim() : '',
        temAsmaCoracaoConvulsao: _temAsma,
        qualAsmaCoracaoConvulsao: _temAsma ? _qualAsmaCtrl.text.trim() : '',
        autistaTdahDeficiencia: _autistaTdah,
        qualAutistaTdahDeficiencia:
            _autistaTdah ? _qualAutistaCtrl.text.trim() : '',
        cuidadoEspecial: _cuidadoEspecialCtrl.text.trim(),
        tipoSanguineo: _tipoSanguineoCtrl.text.trim().toUpperCase(),
        acompanhanteNome: _acompNomeCtrl.text.trim(),
        acompanhanteParentesco: _acompParentescoCtrl.text.trim(),
        autorizaTreinosJogos: _autorizaTreinos,
        autorizaFotosVideos: _autorizaFotos,
        emergenciaNome: _emergNomeCtrl.text.trim(),
        emergenciaTelefone: _emergTelCtrl.text.trim(),
        estrelasCarteirinhaManual: existente?.estrelasCarteirinhaManual ?? -1,
        ativo: widget.modoResponsavel ? true : _ativo,
        criadoEm: existente?.criadoEm ?? DateTime.now(),
        responsavelUserId: existente?.responsavelUserId ??
            (widget.modoResponsavel ? provider.usuarioId : null),
        autorizacaoAssinadaEm: widget.modoResponsavel
            ? DateTime.now().toIso8601String()
            : (existente?.autorizacaoAssinadaEm ?? ''),
      );

      await provider.salvarAluno(aluno);
      if (!mounted) return;
      Navigator.of(context).pop(aluno);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível salvar a ficha agora: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.alunoExistente != null;
    final idade = _calcularIdade(_dataNascimento);
    final estiloFundo = context.select<EscolinhaProvider, FieldStyle>(
      (p) => p.estiloFundo,
    );

    return FieldBackground(
      style: estiloFundo,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
        title: Text(
          widget.modoResponsavel
              ? (editando
                  ? 'Editar Ficha de Autorização'
                  : 'Ficha de Inscrição e Autorização')
              : (editando ? 'Editar Ficha do Aluno' : 'Nova Ficha de Cadastro'),
        ),
        actions: [
          TextButton.icon(
            onPressed: _salvando ? null : _salvar,
            icon: const Icon(Icons.check, color: Colors.white),
            label: const Text(
              'SALVAR',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // FOTO / GIF ANIMADO DO ATLETA
                _SecaoCard(
                  titulo: 'Foto / GIF Animado para Carteirinha',
                  icone: Icons.auto_awesome,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          FotoAtletaAnimada(
                            fotoBase64: _fotoBase64,
                            estiloCodigo: _estiloFoto,
                            width: 102,
                            height: 120,
                            borderRadius: 14,
                            corFallback: AppTheme.verdeEscuro,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      _selecionarFoto(ImageSource.gallery),
                                  icon: const Icon(Icons.photo_library_outlined),
                                  label: const Text('Foto Galeria'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      _selecionarFoto(ImageSource.camera),
                                  icon: const Icon(Icons.camera_alt_outlined),
                                  label: const Text('Câmera'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _importarGifOuImagem,
                                  icon: const Icon(Icons.gif_box_outlined),
                                  label: const Text('Importar GIF'),
                                ),
                                if (_fotoBase64 != null)
                                  TextButton.icon(
                                    onPressed: () =>
                                        setState(() => _fotoBase64 = null),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppTheme.vermelhoAlerta,
                                    ),
                                    label: const Text(
                                      'Remover',
                                      style: TextStyle(
                                        color: AppTheme.vermelhoAlerta,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Estilo Animado na Foto (Free Fire, GTA 6, Meninas e outros):',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SeletorEstiloFoto(
                        estiloAtual: _estiloFoto,
                        onSelecionar: (codigo) =>
                            setState(() => _estiloFoto = codigo),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 1. DADOS DA CRIANÇA
                _SecaoCard(
                  titulo: '1. Dados da Criança',
                  icone: Icons.sports_soccer,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _nomeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nome completo *',
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Informe o nome da criança'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: _escolherDataNascimento,
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Data de Nascimento *',
                                  suffixIcon: Icon(Icons.calendar_today),
                                ),
                                child: Text(
                                  '${_formatarData(_dataNascimento)} ($idade anos)',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _blocoAptoCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Bloco / Apto *',
                                hintText: 'Ex.: Bloco B / Apto 204',
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Informe o Bloco / Apto'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Turma (sugerida pela idade, mas ajustável):',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: Turma.values.map((t) {
                          return ChoiceChip(
                            selected: _turma == t,
                            label: Text('${t.label} (${t.faixaEtaria})'),
                            selectedColor: t.cor.withValues(alpha: 0.2),
                            onSelected: (_) => setState(() => _turma = t),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _escolaCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Escola',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _serieTurnoCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Série / Turno',
                                hintText: '3º Ano / Manhã',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Tamanho da camisa:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: _tamanhos.map((tam) {
                          return ChoiceChip(
                            selected: _tamanhoCamisa == tam,
                            label: Text(tam),
                            onSelected: (_) =>
                                setState(() => _tamanhoCamisa = tam),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Já jogou em outra escolinha?'),
                        value: _jogouOutraEscolinha,
                        onChanged: (v) =>
                            setState(() => _jogouOutraEscolinha = v),
                      ),
                      if (_jogouOutraEscolinha)
                        TextFormField(
                          controller: _ondeJogouCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Onde jogou?',
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. DADOS DO RESPONSÁVEL
                _SecaoCard(
                  titulo: '2. Dados do Responsável',
                  icone: Icons.family_restroom,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _respNomeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nome do Responsável *',
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe o nome do responsável'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Parentesco:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: _parentescos.map((p) {
                          return ChoiceChip(
                            selected: _respParentesco == p,
                            label: Text(p),
                            onSelected: (_) =>
                                setState(() => _respParentesco = p),
                          );
                        }).toList(),
                      ),
                      if (_respParentesco == 'Outro') ...[
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _respParentescoOutroCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Qual parentesco?',
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _whatsappCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'WhatsApp *',
                                hintText: '(91) 99999-9999',
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Informe o WhatsApp'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _outroTelCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Outro telefone',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _enderecoCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Endereço',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _bairroCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Bairro',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 3. SAÚDE
                _SecaoCard(
                  titulo: '3. Saúde (Alertas exibidos na chamada)',
                  icone: Icons.medical_information_outlined,
                  corCabecalho: AppTheme.vermelhoAlerta,
                  child: Column(
                    children: [
                      _CampoSimNao(
                        pergunta: 'Tem alguma doença?',
                        valor: _temDoenca,
                        onChanged: (v) => setState(() => _temDoenca = v),
                        controllerDetalhe: _qualDoencaCtrl,
                        labelDetalhe: 'Qual doença?',
                      ),
                      _CampoSimNao(
                        pergunta: 'Tem alergia?',
                        valor: _temAlergia,
                        onChanged: (v) => setState(() => _temAlergia = v),
                        controllerDetalhe: _qualAlergiaCtrl,
                        labelDetalhe: 'Qual alergia?',
                      ),
                      _CampoSimNao(
                        pergunta: 'Toma remédio controlado/contínuo?',
                        valor: _tomaRemedio,
                        onChanged: (v) => setState(() => _tomaRemedio = v),
                        controllerDetalhe: _qualRemedioCtrl,
                        labelDetalhe: 'Qual remédio?',
                      ),
                      _CampoSimNao(
                        pergunta: 'Tem asma / problema cardíaco / convulsão?',
                        valor: _temAsma,
                        onChanged: (v) => setState(() => _temAsma = v),
                        controllerDetalhe: _qualAsmaCtrl,
                        labelDetalhe: 'Qual condição / orientação?',
                      ),
                      _CampoSimNao(
                        pergunta: 'É autista / TDAH / possui deficiência?',
                        valor: _autistaTdah,
                        onChanged: (v) => setState(() => _autistaTdah = v),
                        controllerDetalhe: _qualAutistaCtrl,
                        labelDetalhe: 'Qual especificação / apoio?',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _cuidadoEspecialCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Precisa de cuidado especial?',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _tipoSanguineoCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Tipo sanguíneo',
                                hintText: 'Ex.: O+',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 4. ACOMPANHANTE, AUTORIZAÇÕES E EMERGÊNCIA
                _SecaoCard(
                  titulo: '4. Acompanhante, Autorizações e Emergência',
                  icone: Icons.verified_user_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quem pode acompanhar / retirar a criança?',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _acompNomeCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Nome(s) autorizado(s)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _acompParentescoCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Parentesco',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Autorizo meu filho(a) a participar dos treinos e jogos',
                        ),
                        value: _autorizaTreinos,
                        onChanged: (v) =>
                            setState(() => _autorizaTreinos = v ?? true),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Autorizo fotos e vídeos nas redes da escolinha',
                        ),
                        subtitle: Text(
                          _autorizaFotos
                              ? 'Permitido registrar fotos/vídeos'
                              : 'ATENÇÃO: NÃO autorizado — alerta será exibido na chamada',
                          style: TextStyle(
                            color: _autorizaFotos
                                ? AppTheme.verdeEscuro
                                : AppTheme.laranjaAlerta,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        value: _autorizaFotos,
                        onChanged: (v) =>
                            setState(() => _autorizaFotos = v ?? false),
                      ),
                      const Divider(),
                      const SizedBox(height: 8),
                      const Text(
                        'Contato de Emergência:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _emergNomeCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Nome (Emergência)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _emergTelCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Telefone (Emergência)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (editando && !widget.modoResponsavel) ...[
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Aluno ativo na escolinha'),
                          value: _ativo,
                          onChanged: (v) => setState(() => _ativo = v),
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.modoResponsavel) ...[
                  const SizedBox(height: 14),
                  _SecaoCard(
                    titulo: '5. Termo de Autorização e Ciência',
                    icone: Icons.fact_check_outlined,
                    corCabecalho: AppTheme.verdePrincipal,
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _termoAceito,
                      onChanged: (v) =>
                          setState(() => _termoAceito = v ?? false),
                      title: const Text(
                        'Declaro que sou responsável legal pela criança e confirmo todas as informações acima.',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'Autorizo a participação nas atividades do Futebol da Criançada — Condomínio Flor do Ananin conforme as opções de treinos, saúde e fotos/vídeos assinaladas nesta ficha.',
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _salvando ? null : _salvar,
                    icon: const Icon(Icons.save),
                    label: Text(
                      widget.modoResponsavel
                          ? (editando
                              ? 'Atualizar Ficha e Autorização'
                              : 'Enviar Ficha e Autorização')
                          : (editando
                              ? 'Salvar Alterações da Ficha'
                              : 'Cadastrar Criança na Escolinha'),
                      style: const TextStyle(fontSize: 16),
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

class _SecaoCard extends StatelessWidget {
  final String titulo;
  final IconData icone;
  final Widget child;
  final Color? corCabecalho;

  const _SecaoCard({
    required this.titulo,
    required this.icone,
    required this.child,
    this.corCabecalho,
  });

  @override
  Widget build(BuildContext context) {
    final cor = corCabecalho ?? AppTheme.verdeEscuro;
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
                Expanded(
                  child: Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: cor,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            child,
          ],
        ),
      ),
    );
  }
}

class _CampoSimNao extends StatelessWidget {
  final String pergunta;
  final bool valor;
  final ValueChanged<bool> onChanged;
  final TextEditingController controllerDetalhe;
  final String labelDetalhe;

  const _CampoSimNao({
    required this.pergunta,
    required this.valor,
    required this.onChanged,
    required this.controllerDetalhe,
    required this.labelDetalhe,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(pergunta),
          value: valor,
          onChanged: onChanged,
        ),
        if (valor)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextFormField(
              controller: controllerDetalhe,
              decoration: InputDecoration(labelText: labelDetalhe),
            ),
          ),
      ],
    );
  }
}
