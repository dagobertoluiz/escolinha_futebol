import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../marca.dart';
import '../models/encontro.dart';
import '../providers/escolinha_provider.dart';
import '../services/whatsapp_service.dart';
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
  bool _modoSaida = false;
  bool _avisarPaiAutomatico = false;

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

  Future<void> _enviarAvisoWhatsApp(ResultadoQrPresenca res) async {
    final aluno = res.aluno;
    if (aluno == null) return;
    final reg = res.registro;

    final String msg;
    if (res.ehSaida) {
      msg = WhatsAppService.montarMensagemSaidaIndividual(
        aluno: aluno,
        horaEntrada: reg?.horaEntradaFormatada,
        horaSaida: reg?.horaSaidaFormatada ?? '',
      );
    } else {
      msg = WhatsAppService.montarMensagemEntrada(
        aluno: aluno,
        horaEntrada: reg?.horaEntradaFormatada ?? '',
      );
    }

    await WhatsAppService.abrirConversa(
      telefone: aluno.whatsapp,
      mensagem: msg,
    );
  }

  Future<void> _processarCodigo(String raw) async {
    final limpo = raw.trim();
    if (limpo.isEmpty || _processando) return;

    final chaveCooldown = '${_modoSaida ? "S" : "E"}::$limpo';
    final agora = DateTime.now();
    final ultima = _ultimasLeituras[chaveCooldown];
    if (ultima != null && agora.difference(ultima).inSeconds < 3) {
      return;
    }
    _ultimasLeituras[chaveCooldown] = agora;

    setState(() => _processando = true);
    try {
      final provider = context.read<EscolinhaProvider>();
      final res = await provider.registrarPresencaViaQr(
        limpo,
        encontroPreferencial: widget.encontroPreferencial,
        modoSaida: _modoSaida,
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

      if (_avisarPaiAutomatico &&
          res.sucesso &&
          !res.jaPresente &&
          res.aluno != null) {
        await _enviarAvisoWhatsApp(res);
      }
    } finally {
      if (mounted) setState(() => _processando = false);
    }
  }

  Future<void> _abrirDialogoCodigoManual() async {
    _codigoManualCtrl.clear();
    final codigo = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _modoSaida
              ? 'Registrar Saída (Código / Leitor USB)'
              : 'Registrar Entrada (Código / Leitor USB)',
        ),
        content: TextField(
          controller: _codigoManualCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Código do QR Code',
            hintText: '${Marca.prefixoQr}...',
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
            child: Text(_modoSaida ? 'Confirmar Saída' : 'Confirmar Entrada'),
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
      backgroundColor: AppTheme.fundoNoite,
      appBar: AppBar(
        backgroundColor: AppTheme.fundoNoite,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _modoSaida ? 'Saída por QR Code' : 'Entrada por QR Code',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              _avisarPaiAutomatico
                  ? 'Aviso WhatsApp automático ATIVADO'
                  : 'Toque no sino para avisar pais automaticamente',
              style: const TextStyle(fontSize: 11.5, color: AppTheme.amarelo),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _avisarPaiAutomatico
                ? 'Desativar WhatsApp automático ao ler QR'
                : 'Ativar WhatsApp automático ao ler QR',
            icon: Icon(
              _avisarPaiAutomatico
                  ? Icons.notifications_active
                  : Icons.notifications_off_outlined,
              color: _avisarPaiAutomatico ? AppTheme.amarelo : Colors.white70,
            ),
            onPressed: () {
              setState(() => _avisarPaiAutomatico = !_avisarPaiAutomatico);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _avisarPaiAutomatico
                        ? 'WhatsApp automático ATIVADO: ao ler o QR, abre a mensagem pronta para o pai!'
                        : 'WhatsApp automático desativado (você ainda pode clicar em "Avisar Pai" na tela).',
                  ),
                ),
              );
            },
          ),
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
          // Seletor rápido de modo: Entrada vs Saída
          Container(
            color: AppTheme.fundoNoiteCard,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SegmentedButton<bool>(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return _modoSaida
                            ? AppTheme.azulMarinho
                            : AppTheme.verdePrincipal;
                      }
                      return Colors.white10;
                    }),
                    foregroundColor: WidgetStateProperty.all(Colors.white),
                  ),
                  segments: const [
                    ButtonSegment<bool>(
                      value: false,
                      icon: Icon(Icons.login, size: 18),
                      label: Text('Modo Entrada'),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      icon: Icon(Icons.logout, size: 18),
                      label: Text('Modo Saída'),
                    ),
                  ],
                  selected: {_modoSaida},
                  onSelectionChanged: (s) =>
                      setState(() => _modoSaida = s.first),
                ),
              ],
            ),
          ),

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
                      Center(
                        child: Container(
                          width: 230,
                          height: 230,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: _modoSaida
                                  ? const Color(0xFF60A5FA)
                                  : AppTheme.amarelo,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (_modoSaida
                                        ? AppTheme.azulMarinho
                                        : const Color(0xFF22C55E))
                                    .withValues(alpha: 0.35),
                                blurRadius: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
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
                              '${_modoSaida ? "Lendo SAÍDA" : "Lendo ENTRADA"} • ${_historicoSessao.length} registro(s)',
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

          // Painel inferior com feedback + botão Avisar Pai no WhatsApp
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
                  _CartaoFeedbackQr(
                    resultado: ultimo,
                    onAvisarPai: ultimo.sucesso && ultimo.aluno != null
                        ? () => _enviarAvisoWhatsApp(ultimo)
                        : null,
                  )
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
                          _modoSaida
                              ? 'Aguardando QR Code para registrar horário de SAÍDA individual e avisar o responsável.'
                              : 'Aguardando QR Code para registrar horário de ENTRADA na planilha e avisar o responsável.',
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
                        final hora = item.ehSaida
                            ? (item.registro?.horaSaidaFormatada ?? '')
                            : (item.registro?.horaEntradaFormatada ?? '');
                        return ActionChip(
                          avatar: Icon(
                            item.ehSaida ? Icons.logout : Icons.login,
                            size: 15,
                            color: item.ehSaida
                                ? AppTheme.azulMarinho
                                : AppTheme.verdePrincipal,
                          ),
                          label: Text(
                            '${aluno.nomeCompleto.split(' ').first} $hora',
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: AppTheme.verdeClaro,
                          onPressed: () => _enviarAvisoWhatsApp(item),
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
                Icon(
                  _modoSaida ? Icons.logout : Icons.qr_code_scanner,
                  size: 54,
                  color: _modoSaida
                      ? AppTheme.azulMarinho
                      : AppTheme.verdeEscuro,
                ),
                const SizedBox(height: 10),
                Text(
                  _modoSaida
                      ? 'Saída via Leitor QR USB / Código'
                      : 'Entrada via Leitor QR USB / Código',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.verdeEscuro,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'No Windows, deixe o cursor abaixo e bipe o QR Code da carteirinha para registrar o horário na hora.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _codigoManualCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Código da Carteirinha',
                    hintText: 'Bipe o QR Code ou digite e aperte Enter',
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
                    label: Text(
                      _modoSaida ? 'Registrar Saída' : 'Registrar Entrada',
                    ),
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
  final VoidCallback? onAvisarPai;

  const _CartaoFeedbackQr({
    required this.resultado,
    this.onAvisarPai,
  });

  @override
  Widget build(BuildContext context) {
    final aluno = resultado.aluno;
    final cor = !resultado.sucesso
        ? AppTheme.vermelhoAlerta
        : (resultado.ehSaida
            ? AppTheme.azulMarinho
            : (resultado.jaPresente
                ? AppTheme.dourado
                : AppTheme.verdePrincipal));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                      aluno != null
                          ? aluno.nomeCompleto
                          : 'Leitura não reconhecida',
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
                        (aluno.possuiAlertaSaude ||
                            !aluno.autorizaFotosVideos)) ...[
                      const SizedBox(height: 6),
                      HealthAlertBadges(aluno: aluno),
                    ],
                  ],
                ),
              ),
              Icon(
                resultado.sucesso ? Icons.check_circle : Icons.cancel,
                color: cor,
                size: 28,
              ),
            ],
          ),
          if (onAvisarPai != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.verdePrincipal,
                ),
                onPressed: onAvisarPai,
                icon: const Icon(Icons.chat, size: 18),
                label: Text(
                  resultado.ehSaida
                      ? 'Avisar Saída ao Pai no WhatsApp'
                      : 'Avisar Entrada ao Pai no WhatsApp',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
