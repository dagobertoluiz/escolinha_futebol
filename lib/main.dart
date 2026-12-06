import 'package:flutter/foundation.dart' show kIsWeb;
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

class _EscolinhaFutebolAppState extends State<EscolinhaFutebolApp> {
  /// Página pública só na Web e só antes do login. No celular e no PC o
  /// app abre direto no fluxo de sempre (login ou painel).
  bool _mostrarLanding = kIsWeb;

  /// Quando a pessoa vem da landing pelo botão "Área dos Responsáveis",
  /// o login já abre na aba de cadastro de responsável.
  bool _loginComoResponsavel = false;

  void _irParaLogin({bool comoResponsavel = false}) {
    setState(() {
      _loginComoResponsavel = comoResponsavel;
      _mostrarLanding = false;
    });
  }

  void _voltarParaLanding() {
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

    final Widget home;
    if (exigirLogin && _mostrarLanding) {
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
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [
        Locale('pt', 'BR'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    );
  }
}
