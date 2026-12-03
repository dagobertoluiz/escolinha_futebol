import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'data/repository/repository_factory.dart';
import 'providers/escolinha_provider.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = createAppRepository();
  final provider = EscolinhaProvider(repository);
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
    return MaterialApp(
      title: 'Futebol Educativo — Flor do Ananin',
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
      home: const HomeShell(),
    );
  }
}
