import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_theme.dart';

enum FieldStyle {
  jogoSuave('jogo_suave', 'Jogo ao Vivo (Suave)', animar: true, escuro: false),
  jogoGramado(
    'jogo_gramado',
    'Jogo ao Vivo (Gramado)',
    animar: true,
    escuro: true,
  ),
  suave('suave', 'Campo Suave (Parado)', animar: false, escuro: false),
  gramado('gramado', 'Gramado (Parado)', animar: false, escuro: true),
  nenhum('nenhum', 'Fundo Liso', animar: false, escuro: false);

  const FieldStyle(
    this.codigo,
    this.label, {
    required this.animar,
    required this.escuro,
  });

  final String codigo;
  final String label;
  final bool animar;
  final bool escuro;

  static FieldStyle fromCodigo(String? codigo) {
    return FieldStyle.values.firstWhere(
      (s) => s.codigo == codigo,
      orElse: () => FieldStyle.jogoSuave,
    );
  }
}

/// Fundo de campo de futebol desenhado com CustomPainter (proporção 105 x 68 m),
/// com opção de partida animada 5x5 rodando ao vivo (leve e 100% vetorial).
/// Em pé (celular) fica na vertical; deitado (desktop/tablet) fica na horizontal.
class FieldBackground extends StatelessWidget {
  const FieldBackground({
    super.key,
    required this.child,
    this.style = FieldStyle.jogoSuave,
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
        // Camada 1: Gramado + linhas estáticas em RepaintBoundary próprio
        // (desenhado uma única vez — não repinta a cada frame dos jogadores!)
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _FieldPainter(style)),
          ),
        ),
        // Camada 2: Jogadores + bola animados em RepaintBoundary isolado
        if (style.animar)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: _LiveMatchLayer(escuro: style.escuro),
              ),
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
    final suave = !style.escuro;
    final grama1 = suave ? const Color(0xFFEAF3DE) : const Color(0xFF3B6D11);
    final grama2 = suave ? const Color(0xFFDDEBCB) : const Color(0xFF346210);
    final corLinha = suave
        ? Colors.white
        : const Color(0xFF97C459).withValues(alpha: 0.72);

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

// ── Simulação leve de partida 5x5 (10 bonequinhos + bola) ────────────────────

class _LiveMatchLayer extends StatefulWidget {
  const _LiveMatchLayer({required this.escuro});
  final bool escuro;

  @override
  State<_LiveMatchLayer> createState() => _LiveMatchLayerState();
}

class _LiveMatchLayerState extends State<_LiveMatchLayer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final _MatchEngine _engine;
  Duration _ultimoTick = Duration.zero;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    _engine = _MatchEngine();
    _ticker = createTicker(_onTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduzirMovimento = MediaQuery.disableAnimationsOf(context);
    if (reduzirMovimento) {
      if (_ticker.isActive) _ticker.stop();
    } else {
      if (!_ticker.isActive) {
        _ultimoTick = Duration.zero;
        _ticker.start();
      }
    }
  }

  void _onTick(Duration elapsed) {
    final dtSeg = _ultimoTick == Duration.zero
        ? 0.016
        : ((elapsed - _ultimoTick).inMicroseconds / 1000000.0).clamp(0.0, 0.05);
    _ultimoTick = elapsed;
    _engine.step(dtSeg);
    _frame++;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MatchPainter(
        engine: _engine,
        escuro: widget.escuro,
        frame: _frame,
      ),
    );
  }
}

enum _MatchPhase { dribbling, passing, shooting, goalCelebration }

class _SimPlayer {
  _SimPlayer({
    required this.team,
    required this.isGk,
    required this.homeX,
    required this.homeY,
    required this.skinColor,
    required this.hairColor,
  })  : x = homeX,
        y = homeY,
        facing = team == 0 ? 0.0 : math.pi;

  final int team; // 0 = Verde/Amarelo (ataca direita), 1 = Azul/Branco (ataca esquerda)
  final bool isGk;
  final double homeX;
  final double homeY;
  final Color skinColor;
  final Color hairColor;

  double x;
  double y;
  double vx = 0;
  double vy = 0;
  double facing;
  double stridePhase = 0;
}

double _hypot(double dx, double dy) => math.sqrt(dx * dx + dy * dy);

class _MatchEngine {
  _MatchEngine() {
    _initPlayers();
    _resetKickoff(team: 0);
  }

  static const double pitchW = 105.0;
  static const double pitchH = 68.0;

  final math.Random _rng = math.Random(42);
  final List<_SimPlayer> players = [];

  double ballX = 52.5;
  double ballY = 34.0;
  double ballVx = 0;
  double ballVy = 0;
  double ballHeight = 0;
  final List<Offset> ballTrail = [];

  _MatchPhase phase = _MatchPhase.dribbling;
  int carrierIndex = 4;
  int targetIndex = 2;
  double phaseTimer = 0;
  double dribbleHoldLimit = 1.6;
  int goalScoringTeam = 0;
  double goalEffectTimer = 0;
  double matchClock = 0;

  void _initPlayers() {
    const skins = [
      Color(0xFFF3C6A5),
      Color(0xFFD99B6C),
      Color(0xFF9C6644),
      Color(0xFFE8B490),
      Color(0xFFC68642),
    ];
    const hairs = [
      Color(0xFF1F1B18),
      Color(0xFF3E2723),
      Color(0xFF1A1A1A),
      Color(0xFF4E342E),
      Color(0xFF212121),
    ];

    // Time 0: Verde/Amarelo (Flor do Ananin) — defende esquerda, ataca direita
    const team0Homes = [
      (4.5, 34.0, true), // Goleiro
      (25.0, 34.0, false), // Fixo
      (44.0, 15.0, false), // Ala Esq
      (44.0, 53.0, false), // Ala Dir
      (63.0, 34.0, false), // Pivô
    ];
    // Time 1: Azul/Branco — defende direita, ataca esquerda
    const team1Homes = [
      (100.5, 34.0, true), // Goleiro
      (80.0, 34.0, false), // Fixo
      (61.0, 15.0, false), // Ala Esq
      (61.0, 53.0, false), // Ala Dir
      (42.0, 34.0, false), // Pivô
    ];

    for (var i = 0; i < team0Homes.length; i++) {
      final (hx, hy, gk) = team0Homes[i];
      players.add(
        _SimPlayer(
          team: 0,
          isGk: gk,
          homeX: hx,
          homeY: hy,
          skinColor: skins[i % skins.length],
          hairColor: hairs[i % hairs.length],
        ),
      );
    }
    for (var i = 0; i < team1Homes.length; i++) {
      final (hx, hy, gk) = team1Homes[i];
      players.add(
        _SimPlayer(
          team: 1,
          isGk: gk,
          homeX: hx,
          homeY: hy,
          skinColor: skins[(i + 2) % skins.length],
          hairColor: hairs[(i + 1) % hairs.length],
        ),
      );
    }
  }

  void _resetKickoff({required int team}) {
    for (final p in players) {
      p.x = p.homeX + (_rng.nextDouble() - 0.5) * 2.0;
      p.y = p.homeY + (_rng.nextDouble() - 0.5) * 2.0;
      p.vx = 0;
      p.vy = 0;
    }
    carrierIndex = team == 0 ? 4 : 9;
    players[carrierIndex].x = team == 0 ? 50.8 : 54.2;
    players[carrierIndex].y = 34.0;
    ballX = 52.5;
    ballY = 34.0;
    ballVx = 0;
    ballVy = 0;
    ballHeight = 0;
    ballTrail.clear();
    phase = _MatchPhase.dribbling;
    phaseTimer = 0;
    dribbleHoldLimit = 1.2 + _rng.nextDouble() * 1.0;
  }

  void step(double dt) {
    matchClock += dt;
    phaseTimer += dt;
    if (goalEffectTimer > 0) {
      goalEffectTimer = math.max(0, goalEffectTimer - dt);
    }

    switch (phase) {
      case _MatchPhase.dribbling:
        _stepDribbling(dt);
      case _MatchPhase.passing:
        _stepPassing(dt);
      case _MatchPhase.shooting:
        _stepShooting(dt);
      case _MatchPhase.goalCelebration:
        _stepCelebration(dt);
    }

    // Rastro suave da bola
    final speed = _hypot(ballVx, ballVy);
    if (speed > 8.0) {
      ballTrail.add(Offset(ballX, ballY));
      if (ballTrail.length > 7) {
        ballTrail.removeAt(0);
      }
    } else if (ballTrail.isNotEmpty) {
      ballTrail.removeAt(0);
    }
  }

  void _stepDribbling(double dt) {
    final carrier = players[carrierIndex];
    final dir = carrier.team == 0 ? 1.0 : -1.0;
    final goalX = carrier.team == 0 ? pitchW - 5.0 : 5.0;

    // Alvo de condução: avança para o gol com leve zigue-zague natural
    final weaveY = math.sin(matchClock * 1.9 + carrierIndex) * 10.0;
    final targetX = (carrier.x + dir * 16.0).clamp(12.0, pitchW - 12.0);
    final targetY = (34.0 + weaveY).clamp(10.0, pitchH - 10.0);

    _movePlayerTowards(carrier, targetX, targetY, 10.5, dt);

    // Bola acompanha o pé do portador
    ballX = carrier.x + math.cos(carrier.facing) * 1.8;
    ballY = carrier.y + math.sin(carrier.facing) * 1.8;
    ballVx = carrier.vx;
    ballVy = carrier.vy;
    ballHeight = 0;

    _updateSupportingPlayers(dt, attackingTeam: carrier.team);

    // Verifica se está perto da área para chutar ao gol
    final distGol = (goalX - carrier.x).abs();
    if (!carrier.isGk && distGol < 28.0 && phaseTimer > 0.7) {
      _launchShot(carrier);
      return;
    }

    // Verifica pressão adversária ou tempo de condução para passar a bola
    final nearestOppDist = _nearestOpponentDistance(carrier);
    if (phaseTimer >= dribbleHoldLimit ||
        carrier.isGk && phaseTimer > 0.65 ||
        (nearestOppDist < 4.5 && phaseTimer > 0.55)) {
      // Pequena chance de desarme bonito pelo marcador
      if (!carrier.isGk && nearestOppDist < 3.6 && _rng.nextDouble() < 0.32) {
        final stealer = _nearestOpponentIndex(carrier);
        if (stealer >= 0) {
          carrierIndex = stealer;
          phaseTimer = 0;
          dribbleHoldLimit = 1.1 + _rng.nextDouble() * 1.0;
          return;
        }
      }
      _launchPass(carrier);
    }
  }

  void _launchPass(_SimPlayer carrier) {
    final teammates = <int>[];
    for (var i = 0; i < players.length; i++) {
      if (i != carrierIndex &&
          players[i].team == carrier.team &&
          !players[i].isGk) {
        teammates.add(i);
      }
    }
    if (teammates.isEmpty) return;

    // Prefere companheiros mais avançados na direção do ataque
    final dir = carrier.team == 0 ? 1.0 : -1.0;
    teammates.sort((a, b) {
      final scoreA = (players[a].x - carrier.x) * dir + _rng.nextDouble() * 16;
      final scoreB = (players[b].x - carrier.x) * dir + _rng.nextDouble() * 16;
      return scoreB.compareTo(scoreA);
    });

    targetIndex = teammates.first;
    final dest = players[targetIndex];
    final dx = dest.x - ballX;
    final dy = dest.y - ballY;
    final dist = math.max(1.0, _hypot(dx, dy));
    final speed = (dist * 1.25).clamp(22.0, 34.0);

    ballVx = (dx / dist) * speed;
    ballVy = (dy / dist) * speed;
    ballHeight = 0.25;
    carrier.facing = math.atan2(dy, dx);
    phase = _MatchPhase.passing;
    phaseTimer = 0;
  }

  void _stepPassing(double dt) {
    ballX += ballVx * dt;
    ballY += ballVy * dt;
    ballVx *= math.pow(0.45, dt).toDouble();
    ballVy *= math.pow(0.45, dt).toDouble();
    ballHeight = math.max(0, ballHeight - dt * 0.4);

    // Mantém dentro das linhas
    if (ballX < 2 || ballX > pitchW - 2) {
      ballX = ballX.clamp(2.0, pitchW - 2.0);
      ballVx = -ballVx * 0.5;
    }
    if (ballY < 2 || ballY > pitchH - 2) {
      ballY = ballY.clamp(2.0, pitchH - 2.0);
      ballVy = -ballVy * 0.5;
    }

    final dest = players[targetIndex];
    _movePlayerTowards(dest, ballX, ballY, 12.0, dt);
    _updateSupportingPlayers(
      dt,
      attackingTeam: dest.team,
      skipIndex: targetIndex,
    );

    // Checa interceptação adversária
    for (var i = 0; i < players.length; i++) {
      final p = players[i];
      if (p.team != dest.team && !p.isGk) {
        final d = _hypot(p.x - ballX, p.y - ballY);
        if (d < 2.2 && phaseTimer > 0.2) {
          carrierIndex = i;
          phase = _MatchPhase.dribbling;
          phaseTimer = 0;
          dribbleHoldLimit = 1.1 + _rng.nextDouble() * 1.1;
          return;
        }
      }
    }

    // Checa domínio pelo destinatário
    final distDest = _hypot(dest.x - ballX, dest.y - ballY);
    if (distDest < 2.6 || phaseTimer > 1.8) {
      carrierIndex = targetIndex;
      phase = _MatchPhase.dribbling;
      phaseTimer = 0;
      dribbleHoldLimit = 1.0 + _rng.nextDouble() * 1.2;
    }
  }

  void _launchShot(_SimPlayer shooter) {
    final targetGoalX = shooter.team == 0 ? pitchW + 1.5 : -1.5;
    final targetGoalY = 34.0 + (_rng.nextDouble() - 0.5) * 6.0;
    final dx = targetGoalX - ballX;
    final dy = targetGoalY - ballY;
    final dist = math.max(1.0, _hypot(dx, dy));
    const shotSpeed = 42.0;

    ballVx = (dx / dist) * shotSpeed;
    ballVy = (dy / dist) * shotSpeed;
    ballHeight = 0.65;
    shooter.facing = math.atan2(dy, dx);
    phase = _MatchPhase.shooting;
    phaseTimer = 0;
  }

  void _stepShooting(double dt) {
    final attackingTeam = players[carrierIndex].team;
    final defGkIndex = attackingTeam == 0 ? 5 : 0;
    final gk = players[defGkIndex];

    ballX += ballVx * dt;
    ballY += ballVy * dt;
    ballVx *= math.pow(0.62, dt).toDouble();
    ballVy *= math.pow(0.62, dt).toDouble();
    ballHeight = math.max(0, ballHeight - dt * 0.55);

    // Goleiro pula/desliza tentando defender
    _movePlayerTowards(
      gk,
      gk.homeX,
      ballY.clamp(27.0, 41.0),
      13.5,
      dt,
    );
    _updateSupportingPlayers(
      dt,
      attackingTeam: attackingTeam,
      skipIndex: defGkIndex,
    );

    // Defesa do goleiro
    final distGk = _hypot(gk.x - ballX, gk.y - ballY);
    if (distGk < 3.0) {
      carrierIndex = defGkIndex;
      phase = _MatchPhase.dribbling;
      phaseTimer = 0;
      dribbleHoldLimit = 0.7;
      ballHeight = 0;
      return;
    }

    // Gol!
    final entrouDireita = ballX >= pitchW - 0.5 && (ballY - 34.0).abs() < 5.0;
    final entrouEsquerda = ballX <= 0.5 && (ballY - 34.0).abs() < 5.0;
    if (entrouDireita || entrouEsquerda) {
      goalScoringTeam = entrouDireita ? 0 : 1;
      goalEffectTimer = 2.0;
      ballX = entrouDireita ? pitchW + 1.2 : -1.2;
      ballVx = 0;
      ballVy = 0;
      ballHeight = 0;
      phase = _MatchPhase.goalCelebration;
      phaseTimer = 0;
      return;
    }

    // Saiu pela linha de fundo ou demorou demais -> tiro de meta do goleiro
    if (ballX < -2 || ballX > pitchW + 2 || ballY < 0 || ballY > pitchH || phaseTimer > 2.2) {
      carrierIndex = defGkIndex;
      ballX = gk.x;
      ballY = gk.y;
      phase = _MatchPhase.dribbling;
      phaseTimer = 0;
      dribbleHoldLimit = 0.6;
    }
  }

  void _stepCelebration(double dt) {
    // Time que marcou corre dando voltinha feliz
    for (var i = 0; i < players.length; i++) {
      final p = players[i];
      if (p.team == goalScoringTeam && !p.isGk) {
        final ang = matchClock * 4.0 + i;
        _movePlayerTowards(
          p,
          (p.x + math.cos(ang) * 4).clamp(10.0, pitchW - 10.0),
          (p.y + math.sin(ang) * 4).clamp(10.0, pitchH - 10.0),
          9.0,
          dt,
        );
      } else {
        _movePlayerTowards(p, p.homeX, p.homeY, 6.0, dt);
      }
    }

    if (phaseTimer >= 2.0) {
      _resetKickoff(team: 1 - goalScoringTeam);
    }
  }

  void _updateSupportingPlayers(
    double dt, {
    required int attackingTeam,
    int? skipIndex,
  }) {
    final ballShiftX = (ballX - 52.5) * 0.42;
    final ballShiftY = (ballY - 34.0) * 0.25;

    // Encontra o marcador mais próximo da bola para pressionar
    int presserIndex = -1;
    double bestDist = 999;
    for (var i = 0; i < players.length; i++) {
      final p = players[i];
      if (p.team != attackingTeam && !p.isGk && i != skipIndex) {
        final d = _hypot(p.x - ballX, p.y - ballY);
        if (d < bestDist) {
          bestDist = d;
          presserIndex = i;
        }
      }
    }

    for (var i = 0; i < players.length; i++) {
      if (i == carrierIndex && phase == _MatchPhase.dribbling) continue;
      if (i == skipIndex) continue;
      final p = players[i];

      if (p.isGk) {
        final gkY = (34.0 + (ballY - 34.0) * 0.26).clamp(26.5, 41.5);
        _movePlayerTowards(p, p.homeX, gkY, 8.0, dt);
        continue;
      }

      if (i == presserIndex) {
        _movePlayerTowards(p, ballX, ballY, 9.6, dt);
        continue;
      }

      final isAttacking = p.team == attackingTeam;
      final dir = p.team == 0 ? 1.0 : -1.0;
      final push = isAttacking ? dir * 9.0 : -dir * 5.0;
      final driftX = math.sin(matchClock * 1.1 + i * 1.7) * 3.5;
      final driftY = math.cos(matchClock * 1.3 + i * 2.1) * 4.5;

      final tx = (p.homeX + ballShiftX + push + driftX).clamp(11.0, pitchW - 11.0);
      final ty = (p.homeY + ballShiftY + driftY).clamp(7.0, pitchH - 7.0);
      _movePlayerTowards(p, tx, ty, isAttacking ? 8.8 : 7.8, dt);
    }
  }

  void _movePlayerTowards(
    _SimPlayer p,
    double tx,
    double ty,
    double maxSpeed,
    double dt,
  ) {
    final dx = tx - p.x;
    final dy = ty - p.y;
    final dist = _hypot(dx, dy);
    if (dist < 0.25) {
      p.vx = 0;
      p.vy = 0;
      return;
    }
    final speed = math.min(maxSpeed, dist * 3.2);
    p.vx = (dx / dist) * speed;
    p.vy = (dy / dist) * speed;
    p.x = (p.x + p.vx * dt).clamp(2.0, pitchW - 2.0);
    p.y = (p.y + p.vy * dt).clamp(2.5, pitchH - 2.5);
    p.facing = math.atan2(p.vy, p.vx);
    p.stridePhase += speed * dt * 1.35;
  }

  double _nearestOpponentDistance(_SimPlayer carrier) {
    double best = 999;
    for (final p in players) {
      if (p.team != carrier.team && !p.isGk) {
        final d = _hypot(p.x - carrier.x, p.y - carrier.y);
        if (d < best) best = d;
      }
    }
    return best;
  }

  int _nearestOpponentIndex(_SimPlayer carrier) {
    int bestIdx = -1;
    double best = 999;
    for (var i = 0; i < players.length; i++) {
      final p = players[i];
      if (p.team != carrier.team && !p.isGk) {
        final d = _hypot(p.x - carrier.x, p.y - carrier.y);
        if (d < best) {
          best = d;
          bestIdx = i;
        }
      }
    }
    return bestIdx;
  }
}

class _MatchPainter extends CustomPainter {
  _MatchPainter({
    required this.engine,
    required this.escuro,
    required this.frame,
  });

  final _MatchEngine engine;
  final bool escuro;
  final int frame;

  @override
  void paint(Canvas canvas, Size size) {
    final emPe = size.height > size.width;
    var s = size;
    canvas.save();
    if (emPe) {
      canvas.translate(size.width, 0);
      canvas.rotate(math.pi / 2);
      s = Size(size.height, size.width);
    }

    final m = s.shortestSide * 0.06;
    final r = Rect.fromLTRB(m, m, s.width - m, s.height - m);
    double px(double mx) => r.left + r.width * mx / _MatchEngine.pitchW;
    double py(double my) => r.top + r.height * my / _MatchEngine.pitchH;

    // Opacidade suave no modo claro para manter 100% da leitura dos cards
    final alphaGeral = escuro ? 0.92 : 0.62;
    final scale = (s.shortestSide / 420.0).clamp(0.75, 1.35);

    // 1. Efeito de onda dourada quando sai gol!
    if (engine.goalEffectTimer > 0) {
      final t = 1.0 - (engine.goalEffectTimer / 2.0).clamp(0.0, 1.0);
      final gx = px(engine.goalScoringTeam == 0 ? _MatchEngine.pitchW : 0);
      final gy = py(34.0);
      final ripple = Paint()
        ..color = AppTheme.amarelo.withValues(alpha: (1.0 - t) * 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0 * scale;
      canvas.drawCircle(Offset(gx, gy), (18 + t * 95) * scale, ripple);
    }

    // 2. Rastro suave da bola em passes e chutes
    for (var i = 0; i < engine.ballTrail.length; i++) {
      final pt = engine.ballTrail[i];
      final ratio = (i + 1) / (engine.ballTrail.length + 1);
      canvas.drawCircle(
        Offset(px(pt.dx), py(pt.dy)),
        (2.4 + ratio * 2.0) * scale,
        Paint()..color = Colors.white.withValues(alpha: ratio * 0.35 * alphaGeral),
      );
    }

    // 3. Desenho dos 10 bonequinhos (visto de cima)
    for (final p in engine.players) {
      final cx = px(p.x);
      final cy = py(p.y);
      final speed = _hypot(p.vx, p.vy);
      final stride = speed > 0.5 ? math.sin(p.stridePhase) : 0.0;

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(p.facing);

      // Sombra no gramado
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-1.5 * scale, 2.5 * scale),
          width: 17 * scale,
          height: 12 * scale,
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.16 * alphaGeral),
      );

      // Chuteiras (alternando frente/trás enquanto corre)
      final bootPaint = Paint()
        ..color = const Color(0xFF1F2937).withValues(alpha: alphaGeral);
      canvas.drawCircle(
        Offset(stride * 5.2 * scale, -3.5 * scale),
        2.3 * scale,
        bootPaint,
      );
      canvas.drawCircle(
        Offset(-stride * 5.2 * scale, 3.5 * scale),
        2.3 * scale,
        bootPaint,
      );

      // Corpo / ombros com camisa do time
      final jerseyColor = p.isGk
          ? (p.team == 0
              ? const Color(0xFFF59E0B)
              : const Color(0xFFEA580C))
          : (p.team == 0
              ? const Color(0xFF1E7E34)
              : const Color(0xFF1D4ED8));
      final accentColor = p.team == 0 ? AppTheme.amarelo : Colors.white;

      final bodyRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: 9.5 * scale,
          height: 15.5 * scale,
        ),
        Radius.circular(5 * scale),
      );
      canvas.drawRRect(
        bodyRect,
        Paint()..color = jerseyColor.withValues(alpha: alphaGeral),
      );

      // Faixa/detalhe nos ombros
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(-0.6 * scale, 0),
            width: 3.2 * scale,
            height: 13.0 * scale,
          ),
          Radius.circular(2 * scale),
        ),
        Paint()..color = accentColor.withValues(alpha: 0.85 * alphaGeral),
      );

      // Contorno sutil para destacar no gramado
      canvas.drawRRect(
        bodyRect,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.22 * alphaGeral)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9 * scale,
      );

      // Cabeça + cabelo
      canvas.drawCircle(
        Offset(1.4 * scale, 0),
        4.6 * scale,
        Paint()..color = p.skinColor.withValues(alpha: alphaGeral),
      );
      canvas.drawArc(
        Rect.fromCircle(center: Offset(0.8 * scale, 0), radius: 4.5 * scale),
        math.pi * 0.55,
        math.pi * 0.9,
        true,
        Paint()..color = p.hairColor.withValues(alpha: alphaGeral),
      );

      canvas.restore();
    }

    // 4. Bola de futebol com sombra e efeito de altura no chute
    final bx = px(engine.ballX);
    final by = py(engine.ballY);
    final lift = engine.ballHeight * 4.5 * scale;
    final ballR = (4.0 + engine.ballHeight * 1.4) * scale;

    canvas.drawCircle(
      Offset(bx - 1.2 * scale, by + (2.0 + lift * 0.4) * scale),
      ballR * 0.85,
      Paint()..color = Colors.black.withValues(alpha: 0.22 * alphaGeral),
    );
    canvas.drawCircle(
      Offset(bx, by - lift * 0.3),
      ballR,
      Paint()..color = Colors.white.withValues(alpha: math.min(1.0, alphaGeral + 0.15)),
    );
    canvas.drawCircle(
      Offset(bx, by - lift * 0.3),
      ballR * 0.42,
      Paint()..color = const Color(0xFF1F2937).withValues(alpha: alphaGeral),
    );
    canvas.drawCircle(
      Offset(bx, by - lift * 0.3),
      ballR,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45 * alphaGeral)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9 * scale,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_MatchPainter old) =>
      old.frame != frame || old.escuro != escuro;
}
