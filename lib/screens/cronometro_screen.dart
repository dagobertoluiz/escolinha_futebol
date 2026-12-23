import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/turma.dart';
import '../theme/app_theme.dart';

class CronometroScreen extends StatefulWidget {
  const CronometroScreen({super.key});

  @override
  State<CronometroScreen> createState() => _CronometroScreenState();
}

class _CronometroScreenState extends State<CronometroScreen>
    with SingleTickerProviderStateMixin {
  static const List<int> _presetsMinutos = [5, 10, 15];

  Duration _duracaoTotal = const Duration(minutes: 10);
  Duration _restante = const Duration(minutes: 10);
  bool _rodando = false;
  bool _finalizado = false;

  DateTime? _fimPrevisto;
  Timer? _ticker;

  // Placar e contexto da partida
  Turma _turma = Turma.sub7;
  int _periodo = 1; // 1º ou 2º tempo
  String _nomeTimeA = 'Time Verde';
  String _nomeTimeB = 'Time Amarelo';
  int _golsTimeA = 0;
  int _golsTimeB = 0;

  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  double get _progresso {
    final totalMs = _duracaoTotal.inMilliseconds;
    if (totalMs <= 0) return 0;
    return (_restante.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  Color get _corAtiva {
    if (_finalizado) return const Color(0xFFEF4444);
    if (_restante.inSeconds <= 10 && _rodando) return const Color(0xFFEF4444);
    if (_restante.inSeconds <= 60 && _duracaoTotal.inSeconds > 60) {
      return AppTheme.amarelo;
    }
    return const Color(0xFF22C55E);
  }

  String _formatarTempo(Duration d) {
    final totalSeg = (d.inMilliseconds / 1000).ceil();
    final minutos = (totalSeg ~/ 60).toString().padLeft(2, '0');
    final segundos = (totalSeg % 60).toString().padLeft(2, '0');
    return '$minutos:$segundos';
  }

  void _selecionarPreset(int minutos) {
    _pausar(silencioso: true);
    setState(() {
      _duracaoTotal = Duration(minutes: minutos);
      _restante = _duracaoTotal;
      _finalizado = false;
    });
    _pulseController.stop();
    _pulseController.reset();
    HapticFeedback.selectionClick();
  }

  void _alternarIniciarPausar() {
    if (_rodando) {
      _pausar();
    } else {
      _iniciar();
    }
  }

  void _iniciar() {
    if (_restante.inMilliseconds <= 0) {
      _restante = _duracaoTotal;
    }
    _fimPrevisto = DateTime.now().add(_restante);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 50), _onTick);

    setState(() {
      _rodando = true;
      _finalizado = false;
    });
    _pulseController.stop();
    _pulseController.reset();
    HapticFeedback.mediumImpact();
  }

  void _pausar({bool silencioso = false}) {
    _ticker?.cancel();
    _ticker = null;
    if (_fimPrevisto != null && _rodando) {
      final diff = _fimPrevisto!.difference(DateTime.now());
      _restante = diff.isNegative ? Duration.zero : diff;
    }
    _fimPrevisto = null;
    if (mounted) {
      setState(() => _rodando = false);
    }
    if (!silencioso) {
      HapticFeedback.lightImpact();
    }
  }

  void _reiniciarTempo() {
    _pausar(silencioso: true);
    setState(() {
      _restante = _duracaoTotal;
      _finalizado = false;
    });
    _pulseController.stop();
    _pulseController.reset();
    HapticFeedback.lightImpact();
  }

  void _adicionarAcrescimo(int minutos) {
    final extra = Duration(minutes: minutos);
    setState(() {
      _duracaoTotal += extra;
      _restante += extra;
      if (_rodando && _fimPrevisto != null) {
        _fimPrevisto = _fimPrevisto!.add(extra);
      }
      _finalizado = false;
    });
    _pulseController.stop();
    _pulseController.reset();
    HapticFeedback.selectionClick();
  }

  void _onTick(Timer timer) {
    final fim = _fimPrevisto;
    if (fim == null) return;
    final diff = fim.difference(DateTime.now());

    if (diff.inMilliseconds <= 0) {
      timer.cancel();
      _ticker = null;
      _fimPrevisto = null;
      if (!mounted) return;
      setState(() {
        _restante = Duration.zero;
        _rodando = false;
        _finalizado = true;
      });
      _pulseController.repeat(reverse: true);
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
      return;
    }

    if (mounted) {
      setState(() => _restante = diff);
    }
  }

  Future<void> _abrirTempoManual() async {
    final minInicial = _duracaoTotal.inMinutes;
    final segInicial = _duracaoTotal.inSeconds % 60;

    final minCtrl = TextEditingController(text: '$minInicial');
    final segCtrl = TextEditingController(text: '$segInicial');

    final resultado = await showDialog<Duration>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Row(
            children: [
              Icon(Icons.tune, color: AppTheme.verdeEscuro),
              SizedBox(width: 8),
              Text('Tempo Manual da Partida'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Defina exatamente quantos minutos e segundos terá a partida:',
                style: TextStyle(fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: minCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Minutos',
                        hintText: '10',
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      ':',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: segCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Segundos',
                        hintText: '00',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [3, 7, 12, 20].map((m) {
                  return ActionChip(
                    label: Text('$m min'),
                    onPressed: () {
                      minCtrl.text = '$m';
                      segCtrl.text = '0';
                    },
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                final m = int.tryParse(minCtrl.text.trim()) ?? 0;
                final s = (int.tryParse(segCtrl.text.trim()) ?? 0).clamp(0, 59);
                final totalSeg = m * 60 + s;
                if (totalSeg <= 0) return;
                Navigator.pop(ctx, Duration(seconds: totalSeg));
              },
              icon: const Icon(Icons.check),
              label: const Text('Aplicar'),
            ),
          ],
        );
      },
    );

    minCtrl.dispose();
    segCtrl.dispose();

    if (resultado != null && mounted) {
      _pausar(silencioso: true);
      setState(() {
        _duracaoTotal = resultado;
        _restante = resultado;
        _finalizado = false;
      });
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  Future<void> _editarNomesTimes() async {
    final ctrlA = TextEditingController(text: _nomeTimeA);
    final ctrlB = TextEditingController(text: _nomeTimeB);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nomes das Equipes'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrlA,
              decoration: const InputDecoration(labelText: 'Equipe A'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrlB,
              decoration: const InputDecoration(labelText: 'Equipe B'),
            ),
          ],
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
    if (ok == true && mounted) {
      setState(() {
        if (ctrlA.text.trim().isNotEmpty) _nomeTimeA = ctrlA.text.trim();
        if (ctrlB.text.trim().isNotEmpty) _nomeTimeB = ctrlB.text.trim();
      });
    }
    ctrlA.dispose();
    ctrlB.dispose();
  }

  void _novaPartida() {
    _pausar(silencioso: true);
    setState(() {
      _restante = _duracaoTotal;
      _finalizado = false;
      _golsTimeA = 0;
      _golsTimeB = 0;
      _periodo = 1;
    });
    _pulseController.stop();
    _pulseController.reset();
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final cor = _corAtiva;
    final presetAtualMin =
        _duracaoTotal.inSeconds % 60 == 0 ? _duracaoTotal.inMinutes : -1;

    return Scaffold(
      backgroundColor: const Color(0xFF0A1F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1F14),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.timer, color: AppTheme.amarelo),
            SizedBox(width: 8),
            Text(
              'Cronômetro da Partida',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Nova Partida (zerar placar e tempo)',
            icon: const Icon(Icons.restart_alt),
            onPressed: _novaPartida,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              children: [
                // Faixa superior: Turma + 1º/2º Tempo
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Wrap(
                        spacing: 6,
                        children: Turma.values.map((t) {
                          final sel = _turma == t;
                          return GestureDetector(
                            onTap: () => setState(() => _turma = t),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: sel
                                    ? AppTheme.amarelo
                                    : Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                t.label,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: sel ? Colors.black87 : Colors.white70,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [1, 2].map((p) {
                            final sel = _periodo == p;
                            return GestureDetector(
                              onTap: () => setState(() => _periodo = p),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? AppTheme.verdePrincipal
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '$pº Tempo',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: sel ? Colors.white : Colors.white60,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Alerta de Fim de Partida
                if (_finalizado)
                  FadeTransition(
                    opacity: Tween<double>(begin: 0.45, end: 1.0)
                        .animate(_pulseController),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.sports_soccer, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'FIM DE TEMPO! APITO FINAL!',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Dial Circular Moderno com Glow e Marcadores
                SizedBox(
                  width: 278,
                  height: 278,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(278, 278),
                        painter: _CronometroRingPainter(
                          progresso: _progresso,
                          corAtiva: cor,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: cor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: cor.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              _finalizado
                                  ? 'ENCERRADO'
                                  : (_rodando ? 'EM JOGO' : 'PAUSADO'),
                              style: TextStyle(
                                color: cor,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _formatarTempo(_restante),
                            style: const TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.0,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Total: ${_formatarTempo(_duracaoTotal)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.65),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Presets 5, 10, 15 min + Botão Manual
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ..._presetsMinutos.map((min) {
                      final selecionado = presetAtualMin == min;
                      return _BotaoPreset(
                        label: '$min min',
                        selecionado: selecionado,
                        onTap: () => _selecionarPreset(min),
                      );
                    }),
                    _BotaoPreset(
                      label: 'Manual',
                      icone: Icons.edit_outlined,
                      selecionado: !_presetsMinutos.contains(presetAtualMin),
                      onTap: _abrirTempoManual,
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Botões Principais de Controle (Reiniciar | Play/Pause | +1 min)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _BotaoRedondoSecundario(
                      icone: Icons.replay,
                      label: 'Reiniciar',
                      onTap: _reiniciarTempo,
                    ),
                    const SizedBox(width: 22),
                    GestureDetector(
                      onTap: _alternarIniciarPausar,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: _rodando
                                ? [const Color(0xFFF59E0B), const Color(0xFFD97706)]
                                : [const Color(0xFF22C55E), AppTheme.verdeEscuro],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_rodando
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFF22C55E))
                                  .withValues(alpha: 0.45),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(
                          _rodando
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 46,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 22),
                    _BotaoRedondoSecundario(
                      icone: Icons.more_time,
                      label: '+1 min',
                      onTap: () => _adicionarAcrescimo(1),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Placar Integrado da Partida
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.scoreboard_outlined,
                            color: AppTheme.amarelo,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'PLACAR DA PARTIDA',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: _editarNomesTimes,
                            icon: const Icon(
                              Icons.edit,
                              size: 15,
                              color: Colors.white70,
                            ),
                            label: const Text(
                              'Times',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _PlacarTimeCard(
                              nome: _nomeTimeA,
                              gols: _golsTimeA,
                              corDestaque: const Color(0xFF22C55E),
                              onMais: () {
                                setState(() => _golsTimeA++);
                                HapticFeedback.selectionClick();
                              },
                              onMenos: _golsTimeA > 0
                                  ? () => setState(() => _golsTimeA--)
                                  : null,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'X',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _PlacarTimeCard(
                              nome: _nomeTimeB,
                              gols: _golsTimeB,
                              corDestaque: AppTheme.amarelo,
                              onMais: () {
                                setState(() => _golsTimeB++);
                                HapticFeedback.selectionClick();
                              },
                              onMenos: _golsTimeB > 0
                                  ? () => setState(() => _golsTimeB--)
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _BotaoPreset extends StatelessWidget {
  final String label;
  final IconData? icone;
  final bool selecionado;
  final VoidCallback onTap;

  const _BotaoPreset({
    required this.label,
    this.icone,
    required this.selecionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selecionado
              ? AppTheme.verdePrincipal
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selecionado
                ? const Color(0xFF4ADE80)
                : Colors.white.withValues(alpha: 0.16),
            width: selecionado ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icone != null) ...[
              Icon(
                icone,
                size: 16,
                color: selecionado ? Colors.white : Colors.white70,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selecionado ? Colors.white : Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BotaoRedondoSecundario extends StatelessWidget {
  final IconData icone;
  final String label;
  final VoidCallback onTap;

  const _BotaoRedondoSecundario({
    required this.icone,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Icon(icone, color: Colors.white, size: 26),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PlacarTimeCard extends StatelessWidget {
  final String nome;
  final int gols;
  final Color corDestaque;
  final VoidCallback onMais;
  final VoidCallback? onMenos;

  const _PlacarTimeCard({
    required this.nome,
    required this.gols,
    required this.corDestaque,
    required this.onMais,
    required this.onMenos,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: corDestaque.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            nome,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: corDestaque,
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$gols',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w900,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onMenos,
                icon: Icon(
                  Icons.remove_circle_outline,
                  color: onMenos != null ? Colors.white70 : Colors.white24,
                ),
              ),
              IconButton(
                onPressed: onMais,
                icon: Icon(Icons.add_circle, color: corDestaque, size: 30),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CronometroRingPainter extends CustomPainter {
  final double progresso;
  final Color corAtiva;

  const _CronometroRingPainter({
    required this.progresso,
    required this.corAtiva,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;

    // Fundo escuro interno do dial
    final bgFill = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 6, bgFill);

    // Marcadores sutis (60 ticks estilo relógio esportivo)
    for (int i = 0; i < 60; i++) {
      final angle = -math.pi / 2 + (i / 60) * 2 * math.pi;
      final ehPrincipal = i % 5 == 0;
      final rExterno = radius - 14;
      final rInterno = rExterno - (ehPrincipal ? 8 : 4);
      final p1 = Offset(
        center.dx + rInterno * math.cos(angle),
        center.dy + rInterno * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + rExterno * math.cos(angle),
        center.dy + rExterno * math.sin(angle),
      );
      final tickPaint = Paint()
        ..color = Colors.white.withValues(alpha: ehPrincipal ? 0.25 : 0.1)
        ..strokeWidth = ehPrincipal ? 2 : 1
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Trilha de fundo do anel
    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progresso <= 0) return;

    final sweepAngle = 2 * math.pi * progresso;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Efeito glow externo
    final glowPaint = Paint()
      ..color = corAtiva.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, glowPaint);

    // Arco principal brilhante
    final progressPaint = Paint()
      ..color = corAtiva
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, progressPaint);

    // Ponteiro luminoso na ponta do arco
    final endAngle = -math.pi / 2 + sweepAngle;
    final knobCenter = Offset(
      center.dx + radius * math.cos(endAngle),
      center.dy + radius * math.sin(endAngle),
    );
    canvas.drawCircle(knobCenter, 7, Paint()..color = Colors.white);
    canvas.drawCircle(knobCenter, 4, Paint()..color = corAtiva);
  }

  @override
  bool shouldRepaint(covariant _CronometroRingPainter oldDelegate) {
    return oldDelegate.progresso != progresso ||
        oldDelegate.corAtiva != corAtiva;
  }
}
