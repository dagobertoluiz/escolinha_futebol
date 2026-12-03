import 'package:flutter/material.dart';

import '../models/turma.dart';

class TurmaChipSelector extends StatelessWidget {
  final Turma? selecionada;
  final ValueChanged<Turma?> onChanged;
  final bool incluirTodas;
  final Map<Turma, int>? contadores;

  const TurmaChipSelector({
    super.key,
    required this.selecionada,
    required this.onChanged,
    this.incluirTodas = true,
    this.contadores,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (incluirTodas)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: selecionada == null,
                label: Text(
                  contadores != null
                      ? 'Todas (${contadores!.values.fold<int>(0, (a, b) => a + b)})'
                      : 'Todas',
                ),
                onSelected: (_) => onChanged(null),
              ),
            ),
          ...Turma.values.map((turma) {
            final count = contadores?[turma];
            final texto = count != null ? '${turma.label} ($count)' : turma.label;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: selecionada == turma,
                selectedColor: turma.cor.withValues(alpha: 0.18),
                checkmarkColor: turma.cor,
                side: BorderSide(
                  color: selecionada == turma
                      ? turma.cor
                      : Colors.grey.shade300,
                ),
                label: Text(
                  texto,
                  style: TextStyle(
                    fontWeight:
                        selecionada == turma ? FontWeight.bold : FontWeight.w500,
                    color: selecionada == turma ? turma.cor : Colors.black87,
                  ),
                ),
                onSelected: (_) => onChanged(turma),
              ),
            );
          }),
        ],
      ),
    );
  }
}
