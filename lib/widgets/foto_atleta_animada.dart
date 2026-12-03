import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/estilo_foto.dart';
import '../theme/app_theme.dart';

/// Renderiza a foto (estática ou GIF animado) da criança com efeitos animados
/// estilo Card Vivo / GIF (Free Fire, GTA 6, Estrela Pop, Heroína, Princesa, etc.).
class FotoAtletaAnimada extends StatefulWidget {
  final String? fotoBase64;
  final String estiloCodigo;
  final double width;
  final double height;
  final bool circular;
  final double borderRadius;
  final String? iniciais;
  final Color? corFallback;
  final bool mostrarTag;

  const FotoAtletaAnimada({
    super.key,
    required this.fotoBase64,
    this.estiloCodigo = 'normal',
    this.width = 96,
    this.height = 112,
    this.circular = false,
    this.borderRadius = 14,
    this.iniciais,
    this.corFallback,
    this.mostrarTag = true,
  });

  @override
  State<FotoAtletaAnimada> createState() => _FotoAtletaAnimadaState();
}

class _FotoAtletaAnimadaState extends State<FotoAtletaAnimada>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Uint8List? _bytesCache;

  EstiloFoto get _estilo => EstiloFoto.fromCodigo(widget.estiloCodigo);

  @override
  void initState() {
    super.initState();
    _decodificarBytes();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _atualizarAnimacao();
  }

  @override
  void didUpdateWidget(covariant FotoAtletaAnimada oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fotoBase64 != widget.fotoBase64) {
      _decodificarBytes();
    }
    if (oldWidget.estiloCodigo != widget.estiloCodigo) {
      _atualizarAnimacao();
    }
  }

  void _decodificarBytes() {
    final b64 = widget.fotoBase64;
    if (b64 == null || b64.isEmpty) {
      _bytesCache = null;
      return;
    }
    try {
      _bytesCache = base64Decode(b64);
    } catch (_) {
      _bytesCache = null;
    }
  }

  void _atualizarAnimacao() {
    if (_estilo == EstiloFoto.normal) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ColorFilter? _colorFilterPara(EstiloFoto estilo) {
    switch (estilo) {
      case EstiloFoto.normal:
        return null;
      case EstiloFoto.freeFire:
        // Contraste dramático quente estilo ação/fogo
        return const ColorFilter.matrix([
          1.18, 0.06, 0.0, 0, 8,
          0.02, 1.04, 0.0, 0, 2,
          0.0, 0.0, 0.88, 0, -6,
          0, 0, 0, 1, 0,
        ]);
      case EstiloFoto.gta6:
        // Saturação neon Vice City (rosa/roxo/ciano vibrante)
        return const ColorFilter.matrix([
          1.16, 0.0, 0.12, 0, 10,
          0.0, 0.98, 0.08, 0, 0,
          0.12, 0.04, 1.18, 0, 12,
          0, 0, 0, 1, 0,
        ]);
      case EstiloFoto.craqueOuro:
        // Brilho quente dourado
        return const ColorFilter.matrix([
          1.12, 0.08, 0.0, 0, 6,
          0.04, 1.08, 0.0, 0, 4,
          0.0, 0.0, 0.90, 0, -4,
          0, 0, 0, 1, 0,
        ]);
      case EstiloFoto.estrelaPop:
        // Tom luminoso rosado vibrante
        return const ColorFilter.matrix([
          1.14, 0.04, 0.06, 0, 10,
          0.02, 1.02, 0.06, 0, 4,
          0.08, 0.02, 1.10, 0, 10,
          0, 0, 0, 1, 0,
        ]);
      case EstiloFoto.heroinaGalaxia:
        // Contraste cósmico roxo-ciano
        return const ColorFilter.matrix([
          1.08, 0.0, 0.10, 0, 4,
          0.0, 1.04, 0.10, 0, 4,
          0.10, 0.06, 1.20, 0, 12,
          0, 0, 0, 1, 0,
        ]);
      case EstiloFoto.princesaGuerreira:
        // Ouro rosê suave e vibrante
        return const ColorFilter.matrix([
          1.15, 0.05, 0.02, 0, 8,
          0.03, 1.04, 0.02, 0, 4,
          0.05, 0.0, 1.02, 0, 4,
          0, 0, 0, 1, 0,
        ]);
      case EstiloFoto.cyberGamer:
        // Neon azul/ciano futurista
        return const ColorFilter.matrix([
          0.95, 0.0, 0.05, 0, -4,
          0.0, 1.10, 0.08, 0, 4,
          0.04, 0.08, 1.18, 0, 10,
          0, 0, 0, 1, 0,
        ]);
    }
  }

  Widget _buildConteudoBase(EstiloFoto estilo) {
    final bytes = _bytesCache;
    if (bytes == null) {
      final cor = widget.corFallback ?? estilo.corDestaque;
      return Container(
        color: cor.withValues(alpha: 0.16),
        alignment: Alignment.center,
        child: widget.iniciais != null && widget.iniciais!.isNotEmpty
            ? Text(
                widget.iniciais!,
                style: TextStyle(
                  fontSize: math.min(widget.width, widget.height) * 0.36,
                  fontWeight: FontWeight.bold,
                  color: cor,
                ),
              )
            : Icon(
                Icons.person_outline,
                size: math.min(widget.width, widget.height) * 0.48,
                color: cor,
              ),
      );
    }

    final img = Image.memory(
      bytes,
      fit: BoxFit.cover,
      gaplessPlayback: true,
    );

    final filtro = _colorFilterPara(estilo);
    if (filtro == null) return img;
    return ColorFiltered(colorFilter: filtro, child: img);
  }

  @override
  Widget build(BuildContext context) {
    final estilo = _estilo;
    final espessuraBorda = estilo == EstiloFoto.normal
        ? 0.0
        : (math.min(widget.width, widget.height) < 64 ? 2.6 : 3.5);

    final conteudoImagem = _buildConteudoBase(estilo);

    if (estilo == EstiloFoto.normal) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: widget.circular
            ? ClipOval(child: conteudoImagem)
            : ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: conteudoImagem,
              ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final angulo = t * 2 * math.pi;

        final bordaDecoracao = BoxDecoration(
          shape: widget.circular ? BoxShape.circle : BoxShape.rectangle,
          borderRadius:
              widget.circular ? null : BorderRadius.circular(widget.borderRadius),
          gradient: SweepGradient(
            colors: [...estilo.coresGradiente, estilo.coresGradiente.first],
            transform: GradientRotation(angulo),
          ),
          boxShadow: [
            BoxShadow(
              color: estilo.corDestaque.withValues(
                alpha: 0.25 + 0.22 * (0.5 + 0.5 * math.sin(angulo)),
              ),
              blurRadius: widget.width < 64 ? 6 : 12,
              spreadRadius: 0.5,
            ),
          ],
        );

        final innerRadius = math.max(0.0, widget.borderRadius - espessuraBorda);

        final innerStack = Stack(
          fit: StackFit.expand,
          children: [
            child!,
            // Camada de partículas / brilho animado estilo GIF
            IgnorePointer(
              child: CustomPaint(
                painter: _EfeitoFotoPainter(estilo: estilo, t: t),
              ),
            ),
            // Tag discreta no canto inferior (apenas em fotos maiores)
            if (widget.mostrarTag &&
                estilo.tag.isNotEmpty &&
                widget.width >= 76)
              Positioned(
                right: 5,
                bottom: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: estilo.coresGradiente),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(color: Colors.black38, blurRadius: 4),
                    ],
                  ),
                  child: Text(
                    estilo.tag,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
          ],
        );

        return Container(
          width: widget.width,
          height: widget.height,
          padding: EdgeInsets.all(espessuraBorda),
          decoration: bordaDecoracao,
          child: widget.circular
              ? ClipOval(child: innerStack)
              : ClipRRect(
                  borderRadius: BorderRadius.circular(innerRadius),
                  child: innerStack,
                ),
        );
      },
      child: conteudoImagem,
    );
  }
}

class _EfeitoFotoPainter extends CustomPainter {
  final EstiloFoto estilo;
  final double t;

  const _EfeitoFotoPainter({required this.estilo, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Vinheta / brilho sutil temático nas bordas
    final gradientOverlay = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        estilo.coresGradiente.first.withValues(alpha: 0.16),
        Colors.transparent,
        estilo.coresGradiente.last.withValues(alpha: 0.24),
      ],
    );
    canvas.drawRect(rect, Paint()..shader = gradientOverlay.createShader(rect));

    // 2. Reflexo holográfico diagonal passando (efeito Card Vivo / GIF)
    final sweepPos = -0.6 + t * 2.2;
    final shimmerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(sweepPos - 0.35, -1.0),
        end: Alignment(sweepPos + 0.35, 1.0),
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.24),
          Colors.transparent,
        ],
      ).createShader(rect);
    canvas.drawRect(rect, shimmerPaint);

    // 3. Partículas animadas específicas por estilo
    switch (estilo) {
      case EstiloFoto.freeFire:
        // Faíscas e brasas subindo da base
        for (int i = 0; i < 8; i++) {
          final seed = (i * 0.173) % 1.0;
          final progress = (t + seed) % 1.0;
          final x = size.width * (0.12 + ((i * 0.23) % 0.78)) +
              math.sin(progress * 6 + i) * 4;
          final y = size.height * (1.05 - progress * 0.95);
          final alpha = (1.0 - progress).clamp(0.0, 1.0);
          final r = 1.8 + (i % 3) * 1.1;
          canvas.drawCircle(
            Offset(x, y),
            r,
            Paint()
              ..color = (i.isEven
                      ? const Color(0xFFFFD600)
                      : const Color(0xFFFF5722))
                  .withValues(alpha: alpha * 0.9),
          );
        }
      case EstiloFoto.gta6:
        // Linhas neon horizontais pulsantes na base (estilo Vice City)
        for (int i = 0; i < 3; i++) {
          final y = size.height * (0.80 + i * 0.065);
          final pulse = 0.35 + 0.35 * math.sin(t * 2 * math.pi + i);
          canvas.drawLine(
            Offset(0, y),
            Offset(size.width, y),
            Paint()
              ..color = (i == 0
                      ? const Color(0xFF00F5D4)
                      : const Color(0xFFFF2E93))
                  .withValues(alpha: pulse)
              ..strokeWidth = 1.6,
          );
        }
      case EstiloFoto.estrelaPop:
      case EstiloFoto.princesaGuerreira:
      case EstiloFoto.heroinaGalaxia:
      case EstiloFoto.craqueOuro:
        // Estrelinhas / brilhos cintilantes ao redor da foto
        const coords = [
          Offset(0.16, 0.18),
          Offset(0.84, 0.20),
          Offset(0.20, 0.78),
          Offset(0.80, 0.72),
          Offset(0.50, 0.12),
        ];
        for (int i = 0; i < coords.length; i++) {
          final phase = (t * 2 * math.pi) + i * 1.3;
          final scale = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(phase));
          final center = Offset(
            size.width * coords[i].dx,
            size.height * coords[i].dy,
          );
          final raio = (size.width * 0.065).clamp(3.0, 8.0) * scale;
          final corBrilho = i.isEven ? Colors.white : estilo.coresGradiente.first;
          _desenharBrilhoEstrela(
            canvas,
            center,
            raio,
            corBrilho.withValues(alpha: 0.9 * scale),
          );
        }
      case EstiloFoto.cyberGamer:
        // Linha scanner ciano descendo na tela
        final scanY = size.height * t;
        canvas.drawLine(
          Offset(0, scanY),
          Offset(size.width, scanY),
          Paint()
            ..color = const Color(0xFF00F5D4).withValues(alpha: 0.65)
            ..strokeWidth = 2,
        );
      case EstiloFoto.normal:
        break;
    }
  }

  void _desenharBrilhoEstrela(
    Canvas canvas,
    Offset center,
    double raio,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(center.dx - raio, center.dy),
      Offset(center.dx + raio, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - raio),
      Offset(center.dx, center.dy + raio),
      paint,
    );
    canvas.drawCircle(center, raio * 0.28, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _EfeitoFotoPainter oldDelegate) {
    return oldDelegate.t != t || oldDelegate.estilo != estilo;
  }
}

/// Seletor visual horizontal de estilos animados (Free Fire, GTA 6, Meninas, etc.)
class SeletorEstiloFoto extends StatelessWidget {
  final String estiloAtual;
  final ValueChanged<String> onSelecionar;

  const SeletorEstiloFoto({
    super.key,
    required this.estiloAtual,
    required this.onSelecionar,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 82,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: EstiloFoto.values.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final estilo = EstiloFoto.values[index];
          final selecionado = estilo.codigo == estiloAtual;

          return GestureDetector(
            onTap: () => onSelecionar(estilo.codigo),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 96,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: selecionado
                    ? LinearGradient(
                        colors: estilo.coresGradiente,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: selecionado ? null : AppTheme.fundo,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selecionado
                      ? Colors.black12
                      : estilo.corDestaque.withValues(alpha: 0.35),
                  width: selecionado ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    estilo.icone,
                    size: 22,
                    color: selecionado ? Colors.white : estilo.corDestaque,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    estilo.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: selecionado ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    estilo.subtitulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      color: selecionado
                          ? Colors.white.withValues(alpha: 0.9)
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
