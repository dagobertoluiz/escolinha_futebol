import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';
import 'alunos_arena_screen.dart';
import 'chamada_screen.dart';
import 'config_arena_screen.dart';
import 'depoimentos_screen.dart';
import 'financeiro_screen.dart';
import 'interessados_screen.dart';
import 'painel_arena_screen.dart';
import 'turmas_arena_screen.dart';

/// Moldura do painel: menu lateral no PC, barra inferior no celular.
class ShellArenaScreen extends StatefulWidget {
  const ShellArenaScreen({super.key, required this.onSair});
  final VoidCallback onSair;

  @override
  State<ShellArenaScreen> createState() => _ShellArenaScreenState();
}

class _Destino {
  const _Destino(this.label, this.icone, this.iconeAtivo);
  final String label;
  final IconData icone;
  final IconData iconeAtivo;
}

class _ShellArenaScreenState extends State<ShellArenaScreen> {
  int _indice = 0;

  static const _destinos = [
    _Destino('Painel', Icons.dashboard_outlined, Icons.dashboard),
    _Destino('Alunos', Icons.people_outline, Icons.people),
    _Destino('Turmas', Icons.calendar_month_outlined, Icons.calendar_month),
    _Destino('Chamada', Icons.fact_check_outlined, Icons.fact_check),
    _Destino('Financeiro', Icons.payments_outlined, Icons.payments),
  ];

  void irPara(int i) => setState(() => _indice = i);

  Widget _pagina() {
    switch (_indice) {
      case 0:
        return PainelArenaScreen(irPara: irPara);
      case 1:
        return const AlunosArenaScreen();
      case 2:
        return const TurmasArenaScreen();
      case 3:
        return const ChamadaScreen();
      default:
        return const FinanceiroScreen();
    }
  }

  Future<void> _sair() async {
    await context.read<ArenaProvider>().sair();
    widget.onSair();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final largo = MediaQuery.sizeOf(context).width >= 900;

    final appBar = AppBar(
      title: Text(_destinos[_indice].label),
      actions: [
        IconButton(
          tooltip: 'Interessados (aula experimental)',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const InteressadosScreen()),
          ),
          icon: Badge(
            isLabelVisible: p.interessadosNovos > 0,
            label: Text('${p.interessadosNovos}'),
            child: const Icon(Icons.person_add_alt_1_outlined),
          ),
        ),
        if (!p.modoLocal)
          IconButton(
            tooltip: 'Sincronizar com a nuvem',
            onPressed: p.sincronizando ? null : () => p.sincronizar(),
            icon: p.sincronizando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Badge(
                    isLabelVisible: p.store.pendentes > 0,
                    label: Text('${p.store.pendentes}'),
                    child: const Icon(Icons.cloud_sync_outlined),
                  ),
          ),
        PopupMenuButton<String>(
          tooltip: 'Mais opções',
          onSelected: (v) {
            if (v == 'depoimentos') {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DepoimentosScreen()),
              );
            } else if (v == 'site') {
              // Páginas públicas (HTML) em outra aba: o painel continua aberto.
              launchUrl(
                kIsWeb
                    ? Uri.base.resolve('/arena/')
                    : Uri.parse('https://futeboldacriancada.com.br/arena/'),
                webOnlyWindowName: '_blank',
                mode: LaunchMode.externalApplication,
              );
            } else if (v == 'config') {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ConfigArenaScreen()),
              );
            } else if (v == 'sair') {
              _sair();
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'depoimentos',
              child: ListTile(
                leading: Icon(Icons.format_quote),
                title: Text('Depoimentos do site'),
              ),
            ),
            PopupMenuItem(
              value: 'site',
              child: ListTile(
                leading: Icon(Icons.public),
                title: Text('Ver o site público'),
              ),
            ),
            PopupMenuItem(
              value: 'config',
              child: ListTile(
                leading: Icon(Icons.settings_outlined),
                title: Text('Configurações e preços'),
              ),
            ),
            PopupMenuItem(
              value: 'sair',
              child: ListTile(leading: Icon(Icons.logout), title: Text('Sair')),
            ),
          ],
        ),
      ],
    );

    final corpo = Column(
      children: [
        if (p.ultimoErroSync != null)
          MaterialBanner(
            backgroundColor: ArenaTheme.douradoClaro,
            content: Text(p.ultimoErroSync!),
            actions: [
              TextButton(
                onPressed: () => p.sincronizar(),
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        Expanded(child: _pagina()),
      ],
    );

    if (largo) {
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _indice,
              onDestinationSelected: irPara,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in _destinos)
                  NavigationRailDestination(
                    icon: Icon(d.icone),
                    selectedIcon: Icon(d.iconeAtivo),
                    label: Text(d.label),
                  ),
              ],
            ),
            Expanded(child: corpo),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      body: corpo,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: irPara,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (final d in _destinos)
            NavigationDestination(
              icon: Icon(d.icone),
              selectedIcon: Icon(d.iconeAtivo),
              label: d.label,
            ),
        ],
      ),
    );
  }
}
