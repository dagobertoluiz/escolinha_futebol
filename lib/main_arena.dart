import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';

import 'arena/arena_provider.dart';
import 'arena/arena_theme.dart';
import 'arena/models/modalidade.dart';
import 'arena/screens/landing_arena_screen.dart';
import 'arena/screens/login_arena_screen.dart' deferred as login;
import 'arena/screens/publico/modalidade_publica_screen.dart';
import 'arena/screens/publico/secoes_publicas.dart';
import 'arena/screens/shell_arena_screen.dart' deferred as painel;
import 'arena/services/arena_cloud.dart';

/// Ponto de entrada do site do Prof. Fábio Peixoto (Jiu-Jitsu & Funcional).
///
/// Endereços (com --base-href /arena/):
///   /arena/            página inicial (ou painel, se logado)
///   /arena/jiu-jitsu   página do Jiu-Jitsu
///   /arena/funcional   página do Funcional
///
/// Build Web:  flutter build web -t lib/main_arena.dart --base-href /arena/
/// Rodar local: flutter run -d chrome -t lib/main_arena.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Endereços limpos (/arena/jiu-jitsu) em vez de /arena/#/jiu-jitsu.
  usePathUrlStrategy();
  // Liga a árvore de acessibilidade desde o início: o texto da página vira
  // HTML de verdade (títulos h1/h2, botões, links), lido por leitores de tela
  // e pelo Google, em vez de ficar só desenhado no canvas.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  final provider = ArenaProvider(ArenaCloud());
  await provider.iniciar();
  runApp(
    ChangeNotifierProvider.value(value: provider, child: const ArenaApp()),
  );
}

class ArenaApp extends StatefulWidget {
  const ArenaApp({super.key});

  @override
  State<ArenaApp> createState() => _ArenaAppState();
}

class _ArenaAppState extends State<ArenaApp> {
  /// Na Web o visitante vê primeiro a página pública; no celular do
  /// professor o app abre direto no login/painel.
  bool _mostrarLanding = kIsWeb;

  void _abrirAreaProfessor() => setState(() => _mostrarLanding = false);

  Route<dynamic>? _rotas(RouteSettings settings) {
    Widget? pagina;
    switch (settings.name) {
      case NavPublica.inicio:
        pagina = LandingArenaScreen(onAreaProfessor: _abrirAreaProfessor);
      case '/jiu-jitsu':
        pagina = ModalidadePublicaScreen(
          modalidade: Modalidade.jiuJitsu,
          onAreaProfessor: _abrirAreaProfessor,
        );
      case '/funcional':
        pagina = ModalidadePublicaScreen(
          modalidade: Modalidade.funcional,
          onAreaProfessor: _abrirAreaProfessor,
        );
    }
    if (pagina == null) return null;
    final destino = pagina;
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => destino,
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final acesso = context.select<ArenaProvider, EstadoAcesso>((p) => p.acesso);

    final Widget home;
    if (acesso == EstadoAcesso.liberado) {
      home = _Adiado(
        key: const ValueKey('painel'),
        carregar: painel.loadLibrary,
        construir: () => painel.ShellArenaScreen(
          onSair: () => setState(() => _mostrarLanding = kIsWeb),
        ),
      );
    } else if (_mostrarLanding) {
      home = LandingArenaScreen(onAreaProfessor: _abrirAreaProfessor);
    } else {
      home = _Adiado(
        key: const ValueKey('login'),
        carregar: login.loadLibrary,
        construir: () => login.LoginArenaScreen(
          onVoltar:
              kIsWeb ? () => setState(() => _mostrarLanding = true) : null,
        ),
      );
    }

    return MaterialApp(
      title:
          'Prof. Fábio Peixoto — Jiu-Jitsu & Funcional | Arena Flor do Ananin',
      debugShowCheckedModeBanner: false,
      theme: ArenaTheme.tema,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
      onGenerateRoute: _rotas,
      // Endereço desconhecido (ex.: /arena/xyz) cai na página inicial.
      onUnknownRoute: (s) =>
          MaterialPageRoute(settings: s, builder: (_) => home),
    );
  }
}

/// Área do Professor carregada só quando é aberta: o visitante da página
/// pública não baixa o código do painel.
class _Adiado extends StatefulWidget {
  const _Adiado({super.key, required this.carregar, required this.construir});
  final Future<void> Function() carregar;
  final Widget Function() construir;

  @override
  State<_Adiado> createState() => _AdiadoState();
}

class _AdiadoState extends State<_Adiado> {
  late final Future<void> _pronto = widget.carregar();

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
        future: _pronto,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.done && !snap.hasError) {
            return widget.construir();
          }
          return Scaffold(
            body: Center(
              child: snap.hasError
                  ? const Text('Não foi possível abrir. Recarregue a página.')
                  : const CircularProgressIndicator(),
            ),
          );
        },
      );
}
