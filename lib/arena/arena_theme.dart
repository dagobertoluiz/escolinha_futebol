import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/faixa.dart';
import 'models/modalidade.dart';

/// Paleta inspirada no material de divulgação da parceria
/// (verde-noite + dourado + azul-marinho).
class ArenaTheme {
  static const Color verdeNoite = Color(0xFF0D2614);
  static const Color verde = Color(0xFF1F5A2C);
  static const Color verdeClaro = Color(0xFFE6F0E2);
  static const Color dourado = Color(0xFFE0AE4F);
  static const Color douradoClaro = Color(0xFFFFF3DA);
  static const Color marinho = Color(0xFF14294A);
  static const Color marinhoClaro = Color(0xFFE4EAF4);
  static const Color fundo = Color(0xFFF4F5F1);
  static const Color texto = Color(0xFF14201A);
  static const Color textoSec = Color(0xFF5E6B63);
  static const Color vermelho = Color(0xFFC62828);
  static const Color borda = Color(0x16000000);

  static TextStyle titulo(double size, {Color? color, FontWeight? weight}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: weight ?? FontWeight.w700,
        color: color ?? texto,
        height: 1.1,
      );

  static ThemeData get tema {
    final scheme = ColorScheme.fromSeed(
      seedColor: verde,
      primary: verde,
      secondary: marinho,
      tertiary: dourado,
      surface: Colors.white,
      error: vermelho,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: fundo,
      textTheme: GoogleFonts.interTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: verdeNoite,
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borda),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: dourado.withValues(alpha: 0.35),
        backgroundColor: Colors.white,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: verdeNoite,
        indicatorColor: dourado.withValues(alpha: 0.3),
        selectedIconTheme: const IconThemeData(color: dourado),
        unselectedIconTheme: const IconThemeData(color: Colors.white70),
        selectedLabelTextStyle:
            const TextStyle(color: dourado, fontWeight: FontWeight.w700),
        unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
      ),
    );
  }
}

/// Desenho da faixa: cor base, listra central (faixas infantis bicolores),
/// ponteira preta (ou vermelha na faixa preta) com os graus em branco.
class FaixaVisual extends StatelessWidget {
  const FaixaVisual({
    super.key,
    required this.faixa,
    required this.graus,
    this.largura = 120,
    this.altura = 18,
  });

  final Faixa faixa;
  final int graus;
  final double largura;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final ponteira = faixa == Faixa.preta ? const Color(0xFFB71C1C) : Colors.black;
    return Semantics(
      label: 'Faixa ${Faixa.descrever(faixa, graus)}',
      child: Container(
        width: largura,
        height: altura,
        decoration: BoxDecoration(
          color: faixa.corBase,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: Colors.black26),
        ),
        child: Stack(
          children: [
            if (faixa.corListra != null)
              Align(
                alignment: Alignment.center,
                child: Container(height: altura / 3, color: faixa.corListra),
              ),
            Positioned(
              right: largura * 0.12,
              top: 0,
              bottom: 0,
              child: Container(
                width: largura * 0.26,
                color: ponteira,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < graus.clamp(0, Faixa.maxGraus); i++)
                      Container(width: 3, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ModalidadeChip extends StatelessWidget {
  const ModalidadeChip(this.modalidade, {super.key, this.compacto = false});
  final Modalidade modalidade;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compacto ? 6 : 10, vertical: 3),
      decoration: BoxDecoration(
        color: modalidade.cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(modalidade.icone, size: 14, color: modalidade.cor),
          if (!compacto) ...[
            const SizedBox(width: 4),
            Text(
              modalidade.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: modalidade.cor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bloco de número grande para o painel.
class IndicadorCard extends StatelessWidget {
  const IndicadorCard({
    super.key,
    required this.titulo,
    required this.valor,
    required this.icone,
    this.cor = ArenaTheme.verde,
    this.detalhe,
    this.onTap,
  });

  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;
  final String? detalhe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icone, color: cor, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      titulo,
                      style: const TextStyle(
                        color: ArenaTheme.textoSec,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(valor, style: ArenaTheme.titulo(28, color: cor)),
              if (detalhe != null) ...[
                const SizedBox(height: 4),
                Text(
                  detalhe!,
                  style: const TextStyle(color: ArenaTheme.textoSec, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SecaoTitulo extends StatelessWidget {
  const SecaoTitulo(this.texto, {super.key, this.acao});
  final String texto;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: ArenaTheme.titulo(18))),
          if (acao != null) acao!,
        ],
      ),
    );
  }
}

class EstadoVazio extends StatelessWidget {
  const EstadoVazio({
    super.key,
    required this.icone,
    required this.mensagem,
    this.acao,
  });
  final IconData icone;
  final String mensagem;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56, color: ArenaTheme.textoSec.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: const TextStyle(color: ArenaTheme.textoSec),
            ),
            if (acao != null) ...[const SizedBox(height: 16), acao!],
          ],
        ),
      ),
    );
  }
}

/// Limita a largura do conteúdo em telas grandes (PC).
class LarguraMax extends StatelessWidget {
  const LarguraMax({super.key, required this.child, this.max = 1100});
  final Widget child;
  final double max;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: max),
        child: child,
      ),
    );
  }
}
