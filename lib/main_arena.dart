import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';

import 'package:url_launcher/url_launcher.dart';

import 'arena/arena_provider.dart';
import 'arena/arena_theme.dart';
import 'arena/screens/login_arena_screen.dart' deferred as login;
import 'arena/screens/shell_arena_screen.dart' deferred as painel;
import 'arena/services/arena_cloud.dart';

/// Área do Professor do Prof. Fábio Peixoto (Jiu-Jitsu & Funcional).
///
/// As páginas públicas (/arena/, /arena/jiu-jitsu, /arena/funcional) são
/// HTML leve, geradas por tool/arena_site.py. Este app fica só com o
/// login e o painel, em /arena/app/.
///
/// Build Web:  flutter build web -t lib/main_arena.dart --base-href /arena/app/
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
  /// Volta para a página pública (HTML), na mesma aba.
  void _irParaSite() =>
      launchUrl(Uri.base.resolve('/arena/'), webOnlyWindowName: '_self');

  @override
  Widget build(BuildContext context) {
    final acesso = context.select<ArenaProvider, EstadoAcesso>((p) => p.acesso);

    final Widget home;
    if (acesso == EstadoAcesso.liberado) {
      home = _Adiado(
        key: const ValueKey('painel'),
        carregar: painel.loadLibrary,
        construir: () => painel.ShellArenaScreen(onSair: () {}),
      );
    } else {
      home = _Adiado(
        key: const ValueKey('login'),
        carregar: login.loadLibrary,
        construir: () => login.LoginArenaScreen(
          onVoltar: kIsWeb ? _irParaSite : null,
        ),
      );
    }

    return MaterialApp(
      title: 'Área do Professor — Fabinho Team',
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
      // Qualquer endereço dentro de /arena/app/ abre o login ou o painel.
      onUnknownRoute: (s) =>
          MaterialPageRoute(settings: s, builder: (_) => home),
    );
  }
}

/// Login e painel carregados em partes: a tela de login abre antes de o
/// código do painel terminar de baixar.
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
