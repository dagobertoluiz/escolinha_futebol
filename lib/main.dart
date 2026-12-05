import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'data/repository/repository_factory.dart';
import 'providers/escolinha_provider.dart';
import 'screens/home_shell.dart';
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

class EscolinhaFutebolApp extends StatelessWidget {
  const EscolinhaFutebolApp({super.key});

  @override
  Widget build(BuildContext context) {
    final exigirLogin =
        context.select<EscolinhaProvider, bool>((p) => p.exigirLogin);
    final ehResponsavel =
        context.select<EscolinhaProvider, bool>((p) => p.ehResponsavel);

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
      home: exigirLogin
          ? const LoginMonitorScreen()
          : (ehResponsavel ? const PortalPaisScreen() : const HomeShell()),
    );
  }
}
