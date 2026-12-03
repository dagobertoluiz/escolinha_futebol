import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/aluno.dart';
import '../models/turma.dart';
import '../services/qr_presenca_service.dart';
import '../theme/app_theme.dart';
import 'foto_atleta_animada.dart';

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

                // Foto / GIF animado da criança (sobre o quadro FOTO / DESENHO)
                if (aluno.fotoBase64 != null)
                  Positioned(
                    left: w * 0.126,
                    top: h * 0.332,
                    width: w * 0.336,
                    height: h * 0.273,
                    child: FotoAtletaAnimada(
                      fotoBase64: aluno.fotoBase64,
                      estiloCodigo: aluno.estiloFoto,
                      width: w * 0.336,
                      height: h * 0.273,
                      borderRadius: w * 0.025,
                      corFallback: aluno.turma.cor,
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

/// Verso oficial da Carteirinha com QR Code de presença automática e dados de emergência.
class CarteirinhaVersoWidget extends StatelessWidget {
  final Aluno aluno;

  const CarteirinhaVersoWidget({super.key, required this.aluno});

  @override
  Widget build(BuildContext context) {
    final qrData = QrPresencaService.gerarPayload(aluno);

    return AspectRatio(
      aspectRatio: CarteirinhaWidget.aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;

          return ClipRRect(
            borderRadius: BorderRadius.circular(w * 0.04),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppTheme.verdeEscuro, width: w * 0.03),
                borderRadius: BorderRadius.circular(w * 0.04),
              ),
              padding: EdgeInsets.all(w * 0.065),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      vertical: w * 0.028,
                      horizontal: w * 0.03,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.verdeEscuro,
                      borderRadius: BorderRadius.circular(w * 0.025),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'PRESENÇA AUTOMÁTICA',
                          style: TextStyle(
                            color: AppTheme.amarelo,
                            fontWeight: FontWeight.w900,
                            fontSize: w * 0.042,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          'CONDOMÍNIO FLOR DO ANANIN',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: w * 0.031,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: w * 0.05),
                  Text(
                    'Apresente este QR Code ao monitor\npara registrar presença na quadra',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: w * 0.034,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: w * 0.04),
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.all(w * 0.03),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(w * 0.035),
                          border: Border.all(
                            color: AppTheme.verdePrincipal,
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 8),
                          ],
                        ),
                        child: QrImageView(
                          data: qrData,
                          version: QrVersions.auto,
                          backgroundColor: Colors.white,
                          eyeStyle: const QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: AppTheme.verdeEscuro,
                          ),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: Color(0xFF0A1F14),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: w * 0.04),
                  Text(
                    aluno.nomeCompleto.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: w * 0.042,
                      color: AppTheme.azulMarinho,
                    ),
                  ),
                  Text(
                    '${aluno.turma.label} • ${aluno.blocoApto}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: w * 0.034,
                      color: AppTheme.verdeEscuro,
                    ),
                  ),
                  SizedBox(height: w * 0.035),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(w * 0.03),
                    decoration: BoxDecoration(
                      color: AppTheme.fundo,
                      borderRadius: BorderRadius.circular(w * 0.025),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Responsável: ${aluno.responsavelNome.isEmpty ? "Não informado" : aluno.responsavelNome}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: w * 0.031),
                        ),
                        Text(
                          'Emergência: ${aluno.emergenciaTelefone.isEmpty ? aluno.whatsapp : "${aluno.emergenciaNome} ${aluno.emergenciaTelefone}"}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: w * 0.031,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.vermelhoAlerta,
                          ),
                        ),
                        if (aluno.possuiAlertaSaude)
                          Text(
                            'Saúde: ${aluno.resumoAlertasSaude.join(", ")}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: w * 0.029,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.vermelhoAlerta,
                            ),
                          ),
                      ],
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
