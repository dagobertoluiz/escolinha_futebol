import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'data/repository/repository_factory.dart';
import 'providers/escolinha_provider.dart';
import 'screens/home_shell.dart';
import 'screens/landing_publica_screen.dart';
import 'screens/login_monitor_screen.dart';
import 'screens/portal_pais_screen.dart';
import 'services/cloud_sync_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = createAppRepository();
  final cloud = CloudSyncService();
  final provider = EscolinhaProvider(repository, cloud);
  await provider.carregarTudo();

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const EscolinhaFutebolApp(),
    ),
  );
}

class EscolinhaFutebolApp extends StatefulWidget {
  const EscolinhaFutebolApp({super.key});

  @override
  State<EscolinhaFutebolApp> createState() => _EscolinhaFutebolAppState();
}

class _EscolinhaFutebolAppState extends State<EscolinhaFutebolApp>
    with WidgetsBindingObserver {
  /// Página pública só na Web e só antes do login. No celular e no PC o
  /// app abre direto no fluxo de sempre (login ou painel).
  bool _mostrarLanding = kIsWeb;

  /// Quando a pessoa vem da landing pelo botão "Área dos Responsáveis",
  /// o login já abre na aba de cadastro de responsável.
  bool _loginComoResponsavel = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final provider = context.read<EscolinhaProvider>();
    if (state == AppLifecycleState.resumed) {
      provider.definirAppEmPrimeiroPlano(true);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      provider.definirAppEmPrimeiroPlano(false);
    }
  }

  void _irParaLogin({bool comoResponsavel = false}) {
    setState(() {
      _loginComoResponsavel = comoResponsavel;
      _mostrarLanding = false;
    });
  }

  void _voltarParaLanding() {
    context.read<EscolinhaProvider>().limparAvisoSessaoEncerrada();
    setState(() {
      _mostrarLanding = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final exigirLogin =
        context.select<EscolinhaProvider, bool>((p) => p.exigirLogin);
    final ehResponsavel =
        context.select<EscolinhaProvider, bool>((p) => p.ehResponsavel);
    final temAvisoInatividade = context.select<EscolinhaProvider, bool>(
      (p) => p.avisoSessaoEncerrada != null,
    );

    final Widget home;
    if (exigirLogin && _mostrarLanding && !temAvisoInatividade) {
      home = LandingPublicaScreen(
        onEntrar: () => _irParaLogin(),
        onEntrarComoResponsavel: () => _irParaLogin(comoResponsavel: true),
      );
    } else if (exigirLogin) {
      home = LoginMonitorScreen(
        iniciarComoResponsavel: _loginComoResponsavel,
        onVoltarLanding: kIsWeb ? _voltarParaLanding : null,
      );
    } else {
      home = ehResponsavel ? const PortalPaisScreen() : const HomeShell();
    }

    return MaterialApp(
      title: 'Futebol da Criançada — Flor do Ananin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scrollBehavior: const _RolagemDoApp(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [
        Locale('pt', 'BR'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) =>
            context.read<EscolinhaProvider>().registrarAtividadeUsuario(),
        child: home,
      ),
    );
  }
}

/// Rolagem padrão do app inteiro:
/// - barra de rolagem lateral cinza, sempre visível nas listas verticais;
/// - permite descer/subir a página clicando e arrastando com o mouse.
class _RolagemDoApp extends MaterialScrollBehavior {
  const _RolagemDoApp();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (axisDirectionToAxis(details.direction) != Axis.vertical) {
      return child;
    }
    return Scrollbar(
      controller: details.controller,
      thumbVisibility: true,
      trackVisibility: true,
      thickness: 10,
      radius: const Radius.circular(8),
      child: child,
    );
  }
}
