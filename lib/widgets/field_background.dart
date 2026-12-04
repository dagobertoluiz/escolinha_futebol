import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum FieldStyle {
  suave('suave', 'Campo Suave'),
  gramado('gramado', 'Gramado Vivo'),
  nenhum('nenhum', 'Fundo Liso');

  const FieldStyle(this.codigo, this.label);

  final String codigo;
  final String label;

  static FieldStyle fromCodigo(String? codigo) {
    return FieldStyle.values.firstWhere(
      (s) => s.codigo == codigo,
      orElse: () => FieldStyle.suave,
    );
  }
}

/// Fundo de campo de futebol desenhado com CustomPainter (proporção 105 x 68 m).
/// Em pé (celular) fica na vertical; deitado (desktop/tablet) fica na horizontal.
class FieldBackground extends StatelessWidget {
  const FieldBackground({
    super.key,
    required this.child,
    this.style = FieldStyle.suave,
  });

  final Widget child;
  final FieldStyle style;

  @override
  Widget build(BuildContext context) {
    if (style == FieldStyle.nenhum) {
      return ColoredBox(color: AppTheme.fundo, child: child);
    }

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _FieldPainter(style)),
          ),
        ),
        child,
      ],
    );
  }
}

class _FieldPainter extends CustomPainter {
  _FieldPainter(this.style);
  final FieldStyle style;

  // Medidas oficiais em metros
  static const _comp = 105.0;
  static const _larg = 68.0;

  @override
  void paint(Canvas canvas, Size size) {
    final suave = style == FieldStyle.suave;
    final grama1 = suave ? const Color(0xFFEAF3DE) : const Color(0xFF3B6D11);
    final grama2 = suave ? const Color(0xFFDDEBCB) : const Color(0xFF346210);
    final corLinha = suave
        ? Colors.white
        : const Color(0xFF97C459).withValues(alpha: 0.7);

    // 1. Celular em pé -> gira o canvas 90° e desenha o campo "deitado"
    final emPe = size.height > size.width;
    var s = size;
    canvas.save();
    if (emPe) {
      canvas.translate(size.width, 0);
      canvas.rotate(math.pi / 2);
      s = Size(size.height, size.width);
    }

    // 2. Listras do gramado (cobrem a tela toda)
    const listras = 14;
    final lw = s.width / listras;
    for (var i = 0; i < listras; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * lw, 0, lw + 1, s.height),
        Paint()..color = i.isEven ? grama1 : grama2,
      );
    }

    // 3. Retângulo do campo com margem
    final m = s.shortestSide * 0.06;
    final r = Rect.fromLTRB(m, m, s.width - m, s.height - m);
    double x(double metros) => r.width * metros / _comp;
    double y(double metros) => r.height * metros / _larg;

    final p = Paint()
      ..color = corLinha
      ..style = PaintingStyle.stroke
      ..strokeWidth = suave ? 3 : 2.5;
    final ponto = Paint()..color = corLinha;

    // Linhas externas, meio-campo, círculo central
    canvas.drawRect(r, p);
    canvas.drawLine(
      Offset(r.center.dx, r.top),
      Offset(r.center.dx, r.bottom),
      p,
    );
    canvas.drawCircle(r.center, y(9.15), p);
    canvas.drawCircle(r.center, 4, ponto);

    // 4. As duas metades (esquerda e direita espelhadas)
    for (final lado in [-1, 1]) {
      final linhaGol = lado == -1 ? r.left : r.right;
      final cy = r.center.dy;

      Rect area(double prof, double larg) => Rect.fromLTRB(
            lado == -1 ? linhaGol : linhaGol - x(prof),
            cy - y(larg) / 2,
            lado == -1 ? linhaGol + x(prof) : linhaGol,
            cy + y(larg) / 2,
          );

      canvas.drawRect(area(16.5, 40.3), p); // grande área
      canvas.drawRect(area(5.5, 18.3), p); // pequena área

      // Marca do pênalti
      final penalti = Offset(linhaGol - lado * x(11), cy);
      canvas.drawCircle(penalti, 3.5, ponto);

      // Meia-lua: só a parte do arco fora da grande área
      final raio = y(9.15);
      final dx = x(16.5 - 11);
      final ang = math.acos((dx / raio).clamp(-1.0, 1.0));
      final inicio = lado == -1 ? -ang : math.pi - ang;
      canvas.drawArc(
        Rect.fromCircle(center: penalti, radius: raio),
        inicio,
        ang * 2,
        false,
        p,
      );

      // Gol (fora da linha de fundo)
      final golLarg = y(7.32);
      final golProf = m * 0.45;
      canvas.drawRect(
        Rect.fromLTRB(
          lado == -1 ? linhaGol - golProf : linhaGol,
          cy - golLarg / 2,
          lado == -1 ? linhaGol : linhaGol + golProf,
          cy + golLarg / 2,
        ),
        p,
      );

      // Escanteios (quarto de círculo)
      final rc = y(1.5);
      for (final canto in [r.top, r.bottom]) {
        final c = Offset(linhaGol, canto);
        final start = switch ((lado, canto == r.top)) {
          (-1, true) => 0.0,
          (-1, false) => -math.pi / 2,
          (_, true) => math.pi / 2,
          _ => math.pi,
        };
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: rc),
          start,
          math.pi / 2,
          false,
          p,
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_FieldPainter old) => old.style != style;
}
