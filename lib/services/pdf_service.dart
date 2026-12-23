import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../marca.dart';
import '../models/aluno.dart';
import '../models/encontro.dart';
import '../models/estilo_foto.dart';
import '../models/turma.dart';
import '../providers/escolinha_provider.dart';
import 'qr_presenca_service.dart';

class PdfService {
  static final _verdeEscuro = PdfColor.fromHex(Marca.wr ? '#052F7A' : '#146C2E');
  static final _verdeClaro = PdfColor.fromHex(Marca.wr ? '#E3F0FC' : '#E8F5E9');
  static final _azulMarinho = PdfColor.fromHex(Marca.wr ? '#0B3A86' : '#0F4C75');
  static final _amarelo = PdfColor.fromHex(Marca.wr ? '#8AD4FC' : '#F6C90E');

  static String _fmtData(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  static String _fmtDiaMes(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
  }

  /// Converte GIF/WebP para PNG (1º quadro) para compatibilidade garantida no PDF.
  static Future<pw.MemoryImage?> _prepararFotoPdf(String? fotoBase64) async {
    if (fotoBase64 == null || fotoBase64.isEmpty) return null;
    try {
      final bytes = base64Decode(fotoBase64);
      final ehJpeg =
          bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xD8;
      final ehPng = bytes.length >= 4 &&
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47;
      if (ehJpeg || ehPng) {
        return pw.MemoryImage(bytes);
      }

      // Decodifica 1º quadro de GIF animado / WebP para PNG
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      frame.image.dispose();
      codec.dispose();
      if (data == null) return null;
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  /// 1. Exportar / Imprimir Carteirinha do Atleta (com a arte oficial de fundo)
  static Future<void> imprimirOuCompartilharCarteirinha({
    required Aluno aluno,
    required int estrelas,
  }) async {
    final doc = pw.Document();
    final templateBytes = (await rootBundle.load(
      Marca.carteirinha,
    ))
        .buffer
        .asUint8List();
    final templateImage = pw.MemoryImage(templateBytes);
    final fotoImage = await _prepararFotoPdf(aluno.fotoBase64);
    final estilo = EstiloFoto.fromCodigo(aluno.estiloFoto);
    final corBordaEstilo = PdfColor.fromInt(estilo.corDestaque.toARGB32());

    // Tamanho ideal para imprimir Frente e Verso lado a lado em A4 paisagem (dobrar e plastificar)
    const double cardW = 268;
    const double cardH = cardW * (1264 / 848);
    final estrelasClamped = estrelas.clamp(0, 5);
    final qrPayload = QrPresencaService.gerarPayload(aluno);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          final frente = pw.Container(
            width: cardW,
            height: cardH,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
            ),
            child: pw.Stack(
              children: [
                pw.Positioned.fill(
                  child: pw.Image(templateImage, fit: pw.BoxFit.fill),
                ),
                if (fotoImage != null)
                  pw.Positioned(
                    left: cardW * 0.126,
                    top: cardH * 0.332,
                    child: pw.Container(
                      width: cardW * 0.336,
                      height: cardH * 0.273,
                      padding: estilo == EstiloFoto.normal
                          ? pw.EdgeInsets.zero
                          : const pw.EdgeInsets.all(2.2),
                      decoration: pw.BoxDecoration(
                        color: estilo == EstiloFoto.normal
                            ? PdfColors.white
                            : corBordaEstilo,
                        borderRadius: pw.BorderRadius.circular(7),
                      ),
                      child: pw.ClipRRect(
                        horizontalRadius: 6,
                        verticalRadius: 6,
                        child: pw.Image(fotoImage, fit: pw.BoxFit.cover),
                      ),
                    ),
                  ),
                // NOME
                pw.Positioned(
                  left: cardW * 0.515,
                  top: cardH * 0.372,
                  child: pw.Container(
                    width: cardW * 0.355,
                    child: pw.Text(
                      aluno.nomeCompleto.toUpperCase(),
                      maxLines: 1,
                      style: pw.TextStyle(
                        fontSize: 8.2,
                        fontWeight: pw.FontWeight.bold,
                        color: _azulMarinho,
                      ),
                    ),
                  ),
                ),
                // IDADE
                pw.Positioned(
                  left: cardW * 0.515,
                  top: cardH * 0.445,
                  child: pw.Text(
                    '${aluno.idade} ANOS',
                    style: pw.TextStyle(
                      fontSize: 8.2,
                      fontWeight: pw.FontWeight.bold,
                      color: _azulMarinho,
                    ),
                  ),
                ),
                // BLOCO / APTO
                pw.Positioned(
                  left: cardW * 0.515,
                  top: cardH * 0.519,
                  child: pw.Container(
                    width: cardW * 0.355,
                    child: pw.Text(
                      aluno.blocoApto.toUpperCase(),
                      maxLines: 1,
                      style: pw.TextStyle(
                        fontSize: 8.2,
                        fontWeight: pw.FontWeight.bold,
                        color: _azulMarinho,
                      ),
                    ),
                  ),
                ),
                // Checkbox turma
                if (aluno.turma == Turma.sub7)
                  pw.Positioned(
                    left: cardW * 0.520,
                    top: cardH * 0.571,
                    child: pw.Text(
                      'X',
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _verdeEscuro,
                      ),
                    ),
                  ),
                if (aluno.turma == Turma.sub14)
                  pw.Positioned(
                    left: cardW * 0.720,
                    top: cardH * 0.571,
                    child: pw.Text(
                      'X',
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _verdeEscuro,
                      ),
                    ),
                  ),
                if (aluno.turma == Turma.sub11)
                  pw.Positioned(
                    left: cardW * 0.520,
                    top: cardH * 0.605,
                    child: pw.Text(
                      'X',
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _verdeEscuro,
                      ),
                    ),
                  ),
                // Estrelas preenchidas
                for (int i = 0; i < estrelasClamped; i++)
                  pw.Positioned(
                    left: cardW * (0.281 + i * 0.0985),
                    top: cardH * 0.811,
                    child: pw.Container(
                      width: 12,
                      height: 12,
                      decoration: pw.BoxDecoration(
                        color: _amarelo,
                        shape: pw.BoxShape.circle,
                        border: pw.Border.all(
                          color: _verdeEscuro,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );

          final verso = pw.Container(
            width: cardW,
            height: cardH,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              border: pw.Border.all(color: _verdeEscuro, width: 4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(
                    vertical: 7,
                    horizontal: 8,
                  ),
                  decoration: pw.BoxDecoration(
                    color: _verdeEscuro,
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'PRESENÇA AUTOMÁTICA',
                        style: pw.TextStyle(
                          color: _amarelo,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                      pw.Text(
                        Marca.localCaps,
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 8,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Escaneie este QR Code na entrada da quadra',
                  style: const pw.TextStyle(
                    fontSize: 8.5,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _verdeEscuro, width: 1.5),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.BarcodeWidget(
                    barcode: pw.Barcode.qrCode(),
                    data: qrPayload,
                    width: 142,
                    height: 142,
                    color: PdfColors.black,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  aluno.nomeCompleto.toUpperCase(),
                  maxLines: 1,
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                    color: _azulMarinho,
                  ),
                ),
                pw.Text(
                  '${aluno.turma.label} | ${aluno.blocoApto}',
                  style: pw.TextStyle(
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _verdeEscuro,
                  ),
                ),
                pw.Spacer(),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(7),
                  decoration: pw.BoxDecoration(
                    color: _verdeClaro,
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Responsável: ${aluno.responsavelNome.isEmpty ? "-" : aluno.responsavelNome}',
                        maxLines: 1,
                        style: const pw.TextStyle(fontSize: 8),
                      ),
                      pw.Text(
                        'Emergência: ${aluno.emergenciaTelefone.isEmpty ? aluno.whatsapp : "${aluno.emergenciaNome} ${aluno.emergenciaTelefone}"}',
                        maxLines: 1,
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.red800,
                        ),
                      ),
                      if (aluno.possuiAlertaSaude)
                        pw.Text(
                          'Saúde: ${aluno.resumoAlertasSaude.join(", ")}',
                          maxLines: 2,
                          style: pw.TextStyle(
                            fontSize: 7.5,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.red800,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );

          return pw.Center(
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Text(
                  'Carteirinha do Atleta (Frente e Verso com QR Code) - Recorte, dobre ao meio e plastifique',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.SizedBox(height: 14),
                pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    frente,
                    pw.SizedBox(width: 14),
                    verso,
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      name: 'Carteirinha_${aluno.nomeCompleto.replaceAll(' ', '_')}.pdf',
      onLayout: (_) async => doc.save(),
    );
  }

  /// 2. Exportar / Imprimir Ficha de Cadastro (padrão FUT DA CRIANÇADA FLOR DO ANANIN)
  static Future<void> imprimirOuCompartilharFicha(Aluno aluno) async {
    final doc = pw.Document();

    pw.Widget linha(String rotulo, String valor) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 5),
        child: pw.RichText(
          text: pw.TextSpan(
            children: [
              pw.TextSpan(
                text: '$rotulo: ',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 10.5,
                ),
              ),
              pw.TextSpan(
                text: valor.trim().isEmpty ? '_______________________' : valor,
                style: const pw.TextStyle(fontSize: 10.5),
              ),
            ],
          ),
        ),
      );
    }

    String simNao(bool cond, String detalhe) {
      if (!cond) return '(X) Não   ( ) Sim';
      return '( ) Não   (X) Sim - ${detalhe.isEmpty ? "Sim" : detalhe}';
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: _verdeEscuro,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      Marca.fichaCaps,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    pw.Text(
                      'FICHA DE CADASTRO DO ATLETA',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),
              pw.Text(
                '1. DADOS DA CRIANÇA',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 11.5,
                  color: _verdeEscuro,
                ),
              ),
              pw.Divider(color: _verdeEscuro),
              linha('Nome completo', aluno.nomeCompleto),
              linha(
                'Nascimento / Idade / Turma',
                '${_fmtData(aluno.dataNascimento)}  |  ${aluno.idade} anos  |  ${aluno.turma.label}',
              ),
              linha(Marca.rotuloBloco, aluno.blocoApto),
              linha('Escola / Série / Turno', '${aluno.escola} - ${aluno.serieTurno}'),
              linha('Tamanho da camisa', aluno.tamanhoCamisa),
              linha(
                'Já jogou em outra escolinha?',
                simNao(aluno.jogouOutraEscolinha, aluno.ondeJogou),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                '2. DADOS DO RESPONSÁVEL',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 11.5,
                  color: _verdeEscuro,
                ),
              ),
              pw.Divider(color: _verdeEscuro),
              linha('Nome', aluno.responsavelNome),
              linha('Parentesco', aluno.parentescoExibicao),
              linha('WhatsApp', aluno.whatsapp),
              linha('Outro telefone', aluno.outroTelefone),
              linha('Endereço / Bairro', '${aluno.endereco} - ${aluno.bairro}'),
              pw.SizedBox(height: 10),
              pw.Text(
                '3. SAÚDE',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 11.5,
                  color: _verdeEscuro,
                ),
              ),
              pw.Divider(color: _verdeEscuro),
              linha('Tem doença?', simNao(aluno.temDoenca, aluno.qualDoenca)),
              linha('Tem alergia?', simNao(aluno.temAlergia, aluno.qualAlergia)),
              linha('Toma remédio?', simNao(aluno.tomaRemedio, aluno.qualRemedio)),
              linha(
                'Tem asma / coração / convulsão?',
                simNao(
                  aluno.temAsmaCoracaoConvulsao,
                  aluno.qualAsmaCoracaoConvulsao,
                ),
              ),
              linha(
                'É autista / TDAH / tem deficiência?',
                simNao(
                  aluno.autistaTdahDeficiencia,
                  aluno.qualAutistaTdahDeficiencia,
                ),
              ),
              linha('Precisa de cuidado especial?', aluno.cuidadoEspecial),
              linha('Tipo sanguíneo', aluno.tipoSanguineo),
              pw.SizedBox(height: 10),
              pw.Text(
                '4. QUEM PODE ACOMPANHAR A CRIANÇA E AUTORIZAÇÕES',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 11.5,
                  color: _verdeEscuro,
                ),
              ),
              pw.Divider(color: _verdeEscuro),
              linha(
                'Acompanhante autorizado',
                '${aluno.acompanhanteNome} (${aluno.acompanhanteParentesco})',
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                '${aluno.autorizaTreinosJogos ? "(X)" : "( )"} Autorizo meu filho(a) a participar dos treinos e jogos',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.Text(
                '${aluno.autorizaFotosVideos ? "(X)" : "( )"} Autorizo fotos e vídeos nas redes da escolinha   |   ${!aluno.autorizaFotosVideos ? "(X)" : "( )"} NÃO autorizo fotos e vídeos',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 8),
              linha(
                'EMERGÊNCIA - TELEFONE',
                '${aluno.emergenciaNome} - ${aluno.emergenciaTelefone}',
              ),
              pw.Spacer(),
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Container(width: 260, height: 1, color: PdfColors.black),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Assinatura do Responsável',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      name: 'Ficha_${aluno.nomeCompleto.replaceAll(' ', '_')}.pdf',
      onLayout: (_) async => doc.save(),
    );
  }

  /// 3. Exportar / Imprimir Lista de Frequência Mensal (padrão paisagem oficial)
  static Future<void> imprimirOuCompartilharFrequenciaMensal({
    required int ano,
    required int mes,
    required String nomeMes,
    required Turma turma,
    required String temaPedagogico,
    required List<Aluno> alunos,
    required List<Encontro> encontros,
    required EscolinhaProvider provider,
  }) async {
    final doc = pw.Document();
    final encontrosTabela = encontros.take(4).toList();
    final monitoresTexto = encontros
        .map((e) => e.monitores.trim())
        .where((m) => m.isNotEmpty)
        .toSet()
        .join(', ');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        build: (context) {
          final headers = [
            'Nº',
            'Nome da Criança',
            Marca.rotuloBloco,
            for (int i = 0; i < 4; i++)
              i < encontrosTabela.length
                  ? 'Enc. ${i + 1}\n${_fmtDiaMes(encontrosTabela[i].data)}'
                  : 'Enc. ${i + 1}\n___/___',
            'Cartões Verdes\n(Atitudes +)',
            'Observações / Alergias / Saída',
          ];

          final rows = <List<String>>[];
          final totalLinhas = alunos.length < 16 ? 16 : alunos.length;

          for (int i = 0; i < totalLinhas; i++) {
            if (i < alunos.length) {
              final aluno = alunos[i];
              int cartoesMes = 0;
              final obsList = <String>[];
              if (aluno.resumoObservacaoChamada.isNotEmpty) {
                obsList.add(aluno.resumoObservacaoChamada);
              }

              final presencas = <String>[];
              for (int eIdx = 0; eIdx < 4; eIdx++) {
                if (eIdx < encontrosTabela.length) {
                  final reg = provider.obterFrequencia(
                    encontrosTabela[eIdx].id,
                    aluno.id,
                  );
                  if (reg == null) {
                    presencas.add('');
                  } else {
                    final ent = reg.horaEntradaFormatada;
                    final sai = reg.horaSaidaFormatada;
                    final horarios = [
                      if (ent != null) 'E:$ent',
                      if (sai != null) 'S:$sai',
                    ].join(' ');
                    presencas.add(
                      horarios.isEmpty
                          ? reg.status.sigla
                          : '${reg.status.sigla}\n$horarios',
                    );
                    cartoesMes += reg.cartoesVerdes;
                    if (reg.observacao.trim().isNotEmpty) {
                      obsList.add(reg.observacao.trim());
                    }
                  }
                } else {
                  presencas.add('');
                }
              }

              rows.add([
                '${i + 1}'.padLeft(2, '0'),
                aluno.nomeCompleto,
                aluno.blocoApto,
                ...presencas,
                cartoesMes > 0 ? '$cartoesMes (+)' : '',
                obsList.join(' | '),
              ]);
            } else {
              rows.add([
                '${i + 1}'.padLeft(2, '0'),
                '',
                '',
                '',
                '',
                '',
                '',
                '',
                '',
              ]);
            }
          }

          return [
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: pw.BoxDecoration(
                color: _verdeEscuro,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'LISTA DE FREQUÊNCIA E CONTROLE PEDAGÓGICO',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  pw.Text(
                    Marca.listaCaps,
                    style: pw.TextStyle(
                      color: _amarelo,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Mês / Ano: $nomeMes / $ano',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
                pw.Text(
                  'Turma: ${turma == Turma.sub7 ? "(X)" : "( )"} Sub-7   '
                  '${turma == Turma.sub11 ? "(X)" : "( )"} Sub-11   '
                  '${turma == Turma.sub14 ? "(X)" : "( )"} Sub-14',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
                pw.Text(
                  'Monitor(es): ${monitoresTexto.isEmpty ? "________________________" : monitoresTexto}',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: headers,
              data: rows,
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 8.5,
              ),
              headerDecoration: pw.BoxDecoration(color: _verdeEscuro),
              cellStyle: const pw.TextStyle(fontSize: 8),
              oddRowDecoration: pw.BoxDecoration(color: _verdeClaro),
              cellAlignment: pw.Alignment.centerLeft,
              columnWidths: {
                0: const pw.FixedColumnWidth(24),
                1: const pw.FlexColumnWidth(2.6),
                2: const pw.FlexColumnWidth(1.3),
                3: const pw.FixedColumnWidth(46),
                4: const pw.FixedColumnWidth(46),
                5: const pw.FixedColumnWidth(46),
                6: const pw.FixedColumnWidth(46),
                7: const pw.FixedColumnWidth(68),
                8: const pw.FlexColumnWidth(2.4),
              },
            ),
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(
                  child: pw.Text(
                    'Legenda: P = Presente | F = Falta | J = Falta Justificada | Cartões Verdes: atitudes positivas (cooperação, respeito, ajuda ao colega, cuidado com a quadra).',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ),
                pw.SizedBox(width: 14),
                pw.Text(
                  'Tema Pedagógico do Mês: $temaPedagogico',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      name: 'Frequencia_${turma.label}_${nomeMes}_$ano.pdf',
      onLayout: (_) async => doc.save(),
    );
  }
}
