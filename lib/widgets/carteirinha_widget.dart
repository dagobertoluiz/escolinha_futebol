import 'dart:convert';
import 'package:flutter/material.dart';

import '../models/aluno.dart';
import '../models/turma.dart';
import '../theme/app_theme.dart';

/// Renderiza a Carteirinha do Atleta fielmente sobre a arte oficial (848x1264).
class CarteirinhaWidget extends StatelessWidget {
  final Aluno aluno;
  final int estrelas; // 0 a 5

  const CarteirinhaWidget({
    super.key,
    required this.aluno,
    required this.estrelas,
  });

  static const double aspectRatio = 848 / 1264;

  @override
  Widget build(BuildContext context) {
    final estrelasClamped = estrelas.clamp(0, 5);

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          return ClipRRect(
            borderRadius: BorderRadius.circular(w * 0.04),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Arte oficial de fundo
                Image.asset(
                  'assets/images/carteirinha_template.jpeg',
                  fit: BoxFit.fill,
                ),

                // Foto da criança (sobre o quadro FOTO / DESENHO)
                if (aluno.fotoBase64 != null)
                  Positioned(
                    left: w * 0.126,
                    top: h * 0.332,
                    width: w * 0.336,
                    height: h * 0.273,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(w * 0.025),
                      child: Container(
                        color: Colors.white,
                        child: Image.memory(
                          base64Decode(aluno.fotoBase64!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),

                // Campo NOME
                Positioned(
                  left: w * 0.515,
                  top: h * 0.369,
                  width: w * 0.355,
                  height: h * 0.032,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        aluno.nomeCompleto.toUpperCase(),
                        style: TextStyle(
                          fontSize: w * 0.035,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.azulMarinho,
                        ),
                      ),
                    ),
                  ),
                ),

                // Campo IDADE
                Positioned(
                  left: w * 0.515,
                  top: h * 0.443,
                  width: w * 0.355,
                  height: h * 0.027,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${aluno.idade} ANOS',
                        style: TextStyle(
                          fontSize: w * 0.034,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.azulMarinho,
                        ),
                      ),
                    ),
                  ),
                ),

                // Campo BLOCO / APTO
                Positioned(
                  left: w * 0.515,
                  top: h * 0.516,
                  width: w * 0.355,
                  height: h * 0.032,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        aluno.blocoApto.toUpperCase(),
                        style: TextStyle(
                          fontSize: w * 0.034,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.azulMarinho,
                        ),
                      ),
                    ),
                  ),
                ),

                // Marcação SUB-7
                if (aluno.turma == Turma.sub7)
                  Positioned(
                    left: w * 0.506,
                    top: h * 0.566,
                    width: w * 0.052,
                    height: h * 0.034,
                    child: Center(
                      child: Text(
                        'X',
                        style: TextStyle(
                          fontSize: w * 0.044,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.verdeEscuro,
                        ),
                      ),
                    ),
                  ),

                // Marcação SUB-14
                if (aluno.turma == Turma.sub14)
                  Positioned(
                    left: w * 0.706,
                    top: h * 0.566,
                    width: w * 0.052,
                    height: h * 0.034,
                    child: Center(
                      child: Text(
                        'X',
                        style: TextStyle(
                          fontSize: w * 0.044,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.verdeEscuro,
                        ),
                      ),
                    ),
                  ),

                // Marcação SUB-11
                if (aluno.turma == Turma.sub11)
                  Positioned(
                    left: w * 0.506,
                    top: h * 0.600,
                    width: w * 0.052,
                    height: h * 0.034,
                    child: Center(
                      child: Text(
                        'X',
                        style: TextStyle(
                          fontSize: w * 0.044,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.verdeEscuro,
                        ),
                      ),
                    ),
                  ),

                // 5 Estrelas (preenche conforme Cartões Verdes / ajuste manual)
                for (int i = 0; i < estrelasClamped; i++)
                  Positioned(
                    left: w * (0.264 + i * 0.0985),
                    top: h * 0.799,
                    width: w * 0.080,
                    height: w * 0.080,
                    child: Icon(
                      Icons.star,
                      size: w * 0.075,
                      color: AppTheme.amarelo,
                      shadows: const [
                        Shadow(color: AppTheme.verdeEscuro, blurRadius: 2),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
