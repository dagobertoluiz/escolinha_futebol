import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'arena/arena_provider.dart';
import 'arena/arena_theme.dart';
import 'arena/screens/landing_arena_screen.dart';
import 'arena/screens/login_arena_screen.dart';
import 'arena/screens/shell_arena_screen.dart';
import 'arena/services/arena_cloud.dart';

/// Ponto de entrada do site do Prof. Fábio Peixoto (Jiu-Jitsu & Funcional).
///
/// Build Web:  flutter build web -t lib/main_arena.dart --base-href /arena/
/// Rodar local: flutter run -d chrome -t lib/main_arena.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

  @override
  Widget build(BuildContext context) {
    final acesso = context.select<ArenaProvider, EstadoAcesso>((p) => p.acesso);

    final Widget home;
    if (acesso == EstadoAcesso.liberado) {
      home = ShellArenaScreen(
        onSair: () => setState(() => _mostrarLanding = kIsWeb),
      );
    } else if (_mostrarLanding) {
      home = LandingArenaScreen(
        onAreaProfessor: () => setState(() => _mostrarLanding = false),
      );
    } else {
      home = LoginArenaScreen(
        onVoltar: kIsWeb ? () => setState(() => _mostrarLanding = true) : null,
      );
    }

    return MaterialApp(
      title: 'Prof. Fábio Peixoto — Jiu-Jitsu & Funcional',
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
    );
  }
}
