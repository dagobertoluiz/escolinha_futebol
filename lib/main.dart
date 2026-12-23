import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/repository/repository_factory.dart';
import 'marca.dart';
import 'providers/escolinha_provider.dart';
import 'screens/home_shell.dart';
import 'screens/landing_publica_screen.dart';
import 'screens/login_monitor_screen.dart';
import 'screens/portal_pais_screen.dart';
import 'services/cloud_sync_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Precisa vir antes de qualquer leitura: separa os dados da demonstração.
  if (Marca.wr) SharedPreferences.setPrefix(Marca.prefixoDados);
  final repository = createAppRepository();
  final cloud = CloudSyncService();
  final provider = EscolinhaProvider(repository, cloud);
  await provider.carregarTudo();
  if (Marca.wr && Uri.base.queryParameters['perfil'] == 'responsavel') {
    provider.entrarComoResponsavelDemo();
  }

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
    HardwareKeyboard.instance.addHandler(_RolagemPeloTeclado.tratarTecla);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_RolagemPeloTeclado.tratarTecla);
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
      title: Marca.tituloApp,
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
    final scrollbar = Scrollbar(
      controller: details.controller,
      thumbVisibility: true,
      trackVisibility: true,
      thickness: 10,
      radius: const Radius.circular(8),
      child: child,
    );
    final controller = details.controller;
    if (controller == null) return scrollbar;
    // Ao clicar em qualquer ponto da página, guardamos qual lista foi
    // clicada para que as setas do teclado rolem essa lista.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _RolagemPeloTeclado.registrarClique(e, controller),
      child: scrollbar,
    );
  }
}

/// Faz as setas, Page Up/Down, Home e End rolarem a página no computador,
/// sem precisar usar a barra lateral. Rola a lista em que a pessoa clicou
/// por último.
class _RolagemPeloTeclado {
  static ScrollController? _alvo;
  static Duration? _ultimoClique;

  static bool _podeRolar(ScrollController? c) =>
      c != null &&
      c.hasClients &&
      c.positions.length == 1 &&
      c.position.maxScrollExtent > 0;

  static void registrarClique(PointerDownEvent e, ScrollController c) {
    // O mesmo clique passa por todas as listas aninhadas, da mais interna
    // para a mais externa. Fica a mais interna que realmente pode rolar.
    if (_ultimoClique != e.timeStamp) {
      _ultimoClique = e.timeStamp;
      _alvo = c;
    } else if (!_podeRolar(_alvo) && _podeRolar(c)) {
      _alvo = c;
    }
  }

  static bool _digitandoTexto() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return false;
    return ctx.widget is EditableText ||
        ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  static bool tratarTecla(KeyEvent evento) {
    if (evento is KeyUpEvent) return false;
    if (_digitandoTexto()) return false;
    final c = _alvo;
    if (!_podeRolar(c)) return false;
    final pos = c!.position;
    final pagina = pos.viewportDimension * 0.85;
    final tecla = evento.logicalKey;
    double? destino;
    if (tecla == LogicalKeyboardKey.arrowDown) {
      destino = pos.pixels + 80;
    } else if (tecla == LogicalKeyboardKey.arrowUp) {
      destino = pos.pixels - 80;
    } else if (tecla == LogicalKeyboardKey.pageDown) {
      destino = pos.pixels + pagina;
    } else if (tecla == LogicalKeyboardKey.pageUp) {
      destino = pos.pixels - pagina;
    } else if (tecla == LogicalKeyboardKey.home) {
      destino = pos.minScrollExtent;
    } else if (tecla == LogicalKeyboardKey.end) {
      destino = pos.maxScrollExtent;
    }
    if (destino == null) return false;
    destino = destino.clamp(pos.minScrollExtent, pos.maxScrollExtent);
    c.animateTo(
      destino,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
    );
    return true;
  }
}
