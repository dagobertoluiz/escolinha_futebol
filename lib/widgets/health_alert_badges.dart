import 'package:flutter/material.dart';

import '../models/aluno.dart';
import '../theme/app_theme.dart';

class HealthAlertBadges extends StatelessWidget {
  final Aluno aluno;
  final bool compacto;

  const HealthAlertBadges({
    super.key,
    required this.aluno,
    this.compacto = false,
  });

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];

    if (aluno.possuiAlertaSaude) {
      chips.add(
        _Badge(
          icon: Icons.medical_services_outlined,
          label: compacto
              ? 'Alerta Saúde'
              : aluno.resumoAlertasSaude.join(' • '),
          color: AppTheme.vermelhoAlerta,
          bgColor: const Color(0xFFFFEBEE),
        ),
      );
    }

    if (!aluno.autorizaFotosVideos) {
      chips.add(
        const _Badge(
          icon: Icons.no_photography_outlined,
          label: 'Sem Foto/Vídeo',
          color: AppTheme.laranjaAlerta,
          bgColor: Color(0xFFFFF3E0),
        ),
      );
    }

    if (!aluno.autorizaTreinosJogos) {
      chips.add(
        const _Badge(
          icon: Icons.warning_amber_rounded,
          label: 'Sem Autoriz. Treino',
          color: AppTheme.vermelhoAlerta,
          bgColor: Color(0xFFFFEBEE),
        ),
      );
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(spacing: 6, runSpacing: 6, children: chips);
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;

  const _Badge({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}
