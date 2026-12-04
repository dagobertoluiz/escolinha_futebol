import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';
import 'alunos_list_screen.dart';
import 'configuracoes_screen.dart';
import 'cronograma_screen.dart';
import 'cronometro_screen.dart';
import 'dashboard_screen.dart';
import 'frequencia_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _abaAtual = 0;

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
    if (state == AppLifecycleState.resumed) {
      context.read<EscolinhaProvider>().sincronizarComNuvem(silencioso: true);
    }
  }

  void _irParaAba(int index) {
    setState(() => _abaAtual = index);
  }

  @override
  Widget build(BuildContext context) {
    final telas = [
      DashboardScreen(onNavegarAba: _irParaAba),
      const AlunosListScreen(),
      const FrequenciaScreen(),
      const CronometroScreen(),
      const CronogramaScreen(),
      const ConfiguracoesScreen(),
    ];

    final largura = MediaQuery.of(context).size.width;
    final telaLarga = largura >= 820;

    if (telaLarga) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _abaAtual,
              onDestinationSelected: _irParaAba,
              extended: largura >= 1100,
              backgroundColor: Colors.white,
              indicatorColor: AppTheme.verdeClaro,
              selectedIconTheme:
                  const IconThemeData(color: AppTheme.verdeEscuro),
              selectedLabelTextStyle: const TextStyle(
                color: AppTheme.verdeEscuro,
                fontWeight: FontWeight.bold,
              ),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppTheme.verdeEscuro,
                      child: const Icon(
                        Icons.sports_soccer,
                        color: AppTheme.amarelo,
                      ),
                    ),
                    if (largura >= 1100) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'Flor do Ananin',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.verdeEscuro,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: Text('Início'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups),
                  label: Text('Crianças'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.fact_check_outlined),
                  selectedIcon: Icon(Icons.fact_check),
                  label: Text('Frequência'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.timer_outlined),
                  selectedIcon: Icon(Icons.timer),
                  label: Text('Cronômetro'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: Text('Cronograma'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: Text('Backup'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: IndexedStack(index: _abaAtual, children: telas),
            ),
          ],
        ),
      );
    }

    final abaMobile = _abaAtual > 4 ? 0 : _abaAtual;

    return Scaffold(
      body: IndexedStack(index: abaMobile, children: telas.sublist(0, 5)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: abaMobile,
        onDestinationSelected: _irParaAba,
        indicatorColor: AppTheme.verdeClaro,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppTheme.verdeEscuro),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups, color: AppTheme.verdeEscuro),
            label: 'Crianças',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check, color: AppTheme.verdeEscuro),
            label: 'Chamada',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer, color: AppTheme.verdeEscuro),
            label: 'Partida',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon:
                Icon(Icons.calendar_month, color: AppTheme.verdeEscuro),
            label: 'Agenda',
          ),
        ],
      ),
    );
  }
}
