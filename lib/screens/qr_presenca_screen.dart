import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../models/encontro.dart';
import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/foto_atleta_animada.dart';
import '../widgets/health_alert_badges.dart';

class QrPresencaScreen extends StatefulWidget {
  final Encontro? encontroPreferencial;

  const QrPresencaScreen({super.key, this.encontroPreferencial});

  @override
  State<QrPresencaScreen> createState() => _QrPresencaScreenState();
}

class _QrPresencaScreenState extends State<QrPresencaScreen> {
  MobileScannerController? _scannerController;
  bool _lanternaLigada = false;
  bool _processando = false;

  final Map<String, DateTime> _ultimasLeituras = {};
  final List<ResultadoQrPresenca> _historicoSessao = [];
  ResultadoQrPresenca? _ultimoResultado;

  final TextEditingController _codigoManualCtrl = TextEditingController();

  bool get _suportaCamera =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void initState() {
    super.initState();
    if (_suportaCamera) {
      _scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        facing: CameraFacing.back,
      );
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    _codigoManualCtrl.dispose();
    super.dispose();
  }

  Future<void> _processarCodigo(String raw) async {
    final limpo = raw.trim();
    if (limpo.isEmpty || _processando) return;

    // Cooldown de 3 segundos por código para evitar leitura repetida imediata
    final agora = DateTime.now();
    final ultima = _ultimasLeituras[limpo];
    if (ultima != null && agora.difference(ultima).inSeconds < 3) {
      return;
    }
    _ultimasLeituras[limpo] = agora;

    setState(() => _processando = true);
    try {
      final provider = context.read<EscolinhaProvider>();
      final res = await provider.registrarPresencaViaQr(
        limpo,
        encontroPreferencial: widget.encontroPreferencial,
      );

      if (!mounted) return;
      if (res.sucesso) {
        HapticFeedback.heavyImpact();
        SystemSound.play(SystemSoundType.click);
      } else {
        HapticFeedback.vibrate();
      }

      setState(() {
        _ultimoResultado = res;
        if (res.sucesso && res.aluno != null) {
          _historicoSessao.removeWhere((h) => h.aluno?.id == res.aluno?.id);
          _historicoSessao.insert(0, res);
        }
      });
    } finally {
      if (mounted) setState(() => _processando = false);
    }
  }

  Future<void> _abrirDialogoCodigoManual() async {
    _codigoManualCtrl.clear();
    final codigo = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Inserir Código / Leitor USB'),
        content: TextField(
          controller: _codigoManualCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Código do QR Code',
            hintText: 'FLOR_ANANIN_ATLETA:...',
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, _codigoManualCtrl.text),
            child: const Text('Confirmar Presença'),
          ),
        ],
      ),
    );
    if (codigo != null && codigo.trim().isNotEmpty && mounted) {
      await _processarCodigo(codigo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ultimo = _ultimoResultado;

    return Scaffold(
      backgroundColor: const Color(0xFF0A1F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1F14),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Presença por QR Code',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.encontroPreferencial != null
                  ? 'Turma ${widget.encontroPreferencial!.turma.label} (ou cria encontro da turma do atleta)'
                  : 'Cria ou usa o encontro de hoje automaticamente',
              style: const TextStyle(fontSize: 11.5, color: AppTheme.amarelo),
            ),
          ],
        ),
        actions: [
          if (_suportaCamera && _scannerController != null) ...[
            IconButton(
              tooltip: _lanternaLigada ? 'Desligar lanterna' : 'Ligar lanterna',
              icon: Icon(
                _lanternaLigada ? Icons.flash_on : Icons.flash_off,
                color: _lanternaLigada ? AppTheme.amarelo : Colors.white70,
              ),
              onPressed: () {
                _scannerController?.toggleTorch();
                setState(() => _lanternaLigada = !_lanternaLigada);
              },
            ),
            IconButton(
              tooltip: 'Trocar câmera',
              icon: const Icon(Icons.cameraswitch_outlined),
              onPressed: () => _scannerController?.switchCamera(),
            ),
          ],
          IconButton(
            tooltip: 'Digitar código / Leitor USB',
            icon: const Icon(Icons.keyboard_outlined),
            onPressed: _abrirDialogoCodigoManual,
          ),
        ],
      ),
      body: Column(
        children: [
          // Área principal da câmera (Android/Web) ou Leitor USB (Windows)
          Expanded(
            flex: 5,
            child: _suportaCamera && _scannerController != null
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      MobileScanner(
                        controller: _scannerController!,
                        onDetect: (BarcodeCapture capture) {
                          for (final barcode in capture.barcodes) {
                            final raw = barcode.rawValue;
                            if (raw != null && raw.trim().isNotEmpty) {
                              _processarCodigo(raw);
                              break;
                            }
                          }
                        },
                        errorBuilder: (context, error) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.videocam_off,
                                    color: AppTheme.amarelo,
                                    size: 52,
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Não foi possível acessar a câmera.\nVerifique a permissão de câmera ou use o botão de teclado acima.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    onPressed: _abrirDialogoCodigoManual,
                                    icon: const Icon(Icons.keyboard),
                                    label: const Text('Digitar / Leitor USB'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      // Mira moderna de leitura
                      Center(
                        child: Container(
                          width: 235,
                          height: 235,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppTheme.amarelo,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF22C55E)
                                    .withValues(alpha: 0.35),
                                blurRadius: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        left: 16,
                        right: 16,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Aponte para o QR Code no verso da carteirinha • ${_historicoSessao.length} presente(s)',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : _buildModoDesktopUsb(),
          ),

          // Painel inferior com feedback imediato + fila de atletas registrados
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ultimo != null)
                  _CartaoFeedbackQr(resultado: ultimo)
                else
                  Row(
                    children: [
                      const Icon(
                        Icons.qr_code_scanner,
                        color: AppTheme.verdeEscuro,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Aguardando leitura da carteirinha...\nAssim que ler o QR Code, a presença é lançada automaticamente na folha da turma.',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (_historicoSessao.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Registrados agora (${_historicoSessao.length}):',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.verdeEscuro,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _historicoSessao.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final item = _historicoSessao[index];
                        final aluno = item.aluno!;
                        return Chip(
                          avatar: const Icon(
                            Icons.check_circle,
                            size: 16,
                            color: AppTheme.verdePrincipal,
                          ),
                          label: Text(
                            '${aluno.nomeCompleto.split(' ').first} (${aluno.turma.label})',
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: AppTheme.verdeClaro,
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModoDesktopUsb() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Card(
          margin: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.qr_code_scanner,
                  size: 56,
                  color: AppTheme.verdeEscuro,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Modo Leitor QR USB / Código Manual',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.verdeEscuro,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'No Windows, basta deixar o cursor abaixo e bipar o QR Code com um leitor USB (ou colar o código) para dar presença na hora.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _codigoManualCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Código da Carteirinha',
                    hintText: 'Bipe o QR Code ou digite o código e aperte Enter',
                    prefixIcon: Icon(Icons.qr_code_2),
                  ),
                  onSubmitted: (valor) async {
                    await _processarCodigo(valor);
                    _codigoManualCtrl.clear();
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await _processarCodigo(_codigoManualCtrl.text);
                      _codigoManualCtrl.clear();
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Registrar Presença'),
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

class _CartaoFeedbackQr extends StatelessWidget {
  final ResultadoQrPresenca resultado;

  const _CartaoFeedbackQr({required this.resultado});

  @override
  Widget build(BuildContext context) {
    final aluno = resultado.aluno;
    final cor = !resultado.sucesso
        ? AppTheme.vermelhoAlerta
        : (resultado.jaPresente
            ? AppTheme.azulMarinho
            : AppTheme.verdePrincipal);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cor, width: 1.5),
      ),
      child: Row(
        children: [
          if (aluno != null)
            FotoAtletaAnimada(
              fotoBase64: aluno.fotoBase64,
              estiloCodigo: aluno.estiloFoto,
              width: 54,
              height: 54,
              circular: true,
              mostrarTag: false,
              corFallback: aluno.turma.cor,
              iniciais: aluno.nomeCompleto.isNotEmpty
                  ? aluno.nomeCompleto[0].toUpperCase()
                  : '?',
            )
          else
            Icon(Icons.error_outline, color: cor, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  aluno != null ? aluno.nomeCompleto : 'Leitura não reconhecida',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.5,
                    color: cor,
                  ),
                ),
                Text(
                  resultado.mensagem,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (aluno != null &&
                    (aluno.possuiAlertaSaude || !aluno.autorizaFotosVideos)) ...[
                  const SizedBox(height: 6),
                  HealthAlertBadges(aluno: aluno),
                ],
              ],
            ),
          ),
          Icon(
            resultado.sucesso ? Icons.check_circle : Icons.cancel,
            color: cor,
            size: 30,
          ),
        ],
      ),
    );
  }
}
