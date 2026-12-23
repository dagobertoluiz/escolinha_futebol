import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../marca.dart';
import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';
import 'alunos_list_screen.dart';
import 'configuracoes_screen.dart';
import 'cronograma_screen.dart';
import 'cronometro_screen.dart';
import 'dashboard_screen.dart';
import 'dinamicas_treino_screen.dart';
import 'frequencia_screen.dart';
import 'materiais_screen.dart';
import 'rateio_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _abaAtual = 0;

  static const List<(IconData, IconData, String)> _menu = [
    (Icons.dashboard_outlined, Icons.dashboard, 'Início'),
    (Icons.groups_outlined, Icons.groups, 'Crianças'),
    (Icons.fact_check_outlined, Icons.fact_check, 'Frequência'),
    (Icons.timer_outlined, Icons.timer, 'Cronômetro'),
    (Icons.calendar_month_outlined, Icons.calendar_month, 'Cronograma'),
    (Icons.inventory_2_outlined, Icons.inventory_2, 'Materiais'),
    (Icons.cloud_upload_outlined, Icons.cloud_done, 'Backup'),
    // Rateio por último para não mudar os índices usados pelo Dashboard
    // (Materiais = 5, Backup = 6).
    (Icons.checkroom_outlined, Icons.checkroom, 'Rateio e Uniformes'),
    (Icons.sports_outlined, Icons.sports, 'Dinâmicas de Treino'),
  ];

  void _irParaAba(int index) {
    setState(() => _abaAtual = index);
  }

  Future<void> _confirmarSair(BuildContext context) async {
    final provider = context.read<EscolinhaProvider>();
    if (!provider.nuvemConectada) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text(
          'Você será desconectado(a) deste navegador/aparelho. Poderá entrar novamente quando quiser.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.vermelhoAlerta,
            ),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Sair'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await provider.sairDaNuvem();
    }
  }

  /// Lista completa de seções no navegador em tela pequena ("Mais").
  void _abrirMais(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < _menu.length; i++)
                ListTile(
                  leading: Icon(
                    i == _abaAtual ? _menu[i].$2 : _menu[i].$1,
                    color: i == _abaAtual
                        ? AppTheme.verdePrincipal
                        : AppTheme.textoSec,
                  ),
                  title: Text(
                    _menu[i].$3,
                    style: TextStyle(
                      fontWeight: i == _abaAtual
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                  trailing: i == _abaAtual
                      ? const Icon(Icons.check, color: AppTheme.verdePrincipal)
                      : null,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _irParaAba(i);
                  },
                ),
              if (Marca.wr)
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Voltar ao site'),
                  onTap: voltarAoSiteDaDemo,
                ),
              if (context.read<EscolinhaProvider>().nuvemConectada) ...[
                const Divider(height: 12),
                ListTile(
                  leading: const Icon(
                    Icons.logout,
                    color: AppTheme.vermelhoAlerta,
                  ),
                  title: const Text(
                    'Sair da conta',
                    style: TextStyle(
                      color: AppTheme.vermelhoAlerta,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _confirmarSair(context);
                  },
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final telas = [
      DashboardScreen(onNavegarAba: _irParaAba),
      const AlunosListScreen(),
      const FrequenciaScreen(),
      const CronometroScreen(),
      const CronogramaScreen(),
      const MateriaisScreen(),
      const ConfiguracoesScreen(),
      const RateioScreen(),
      const DinamicasTreinoScreen(),
    ];

    final estiloFundo = context.select<EscolinhaProvider, FieldStyle>(
      (p) => p.estiloFundo,
    );
    final nuvemConectada = context.select<EscolinhaProvider, bool>(
      (p) => p.nuvemConectada,
    );

    final largura = MediaQuery.sizeOf(context).width;
    final isMobile = largura < 700;
    final isCompact = largura < 1100;

    if (isMobile) {
      // Em tela pequena (celular pelo navegador), exibimos 4 abas principais +
      // "Mais" (5 itens no total, sem espremer rótulos) dando acesso completo a
      // Cronômetro, Materiais, Backup, Rateio e Uniformes, Dinâmicas e Sair.
      const abasFixas = [0, 1, 2, 4]; // Início, Crianças, Frequência, Cronograma
      final posFixa = abasFixas.indexOf(_abaAtual);
      final indiceBarra = posFixa >= 0 ? posFixa : 4;
      return Scaffold(
        backgroundColor: AppTheme.fundo,
        body: FieldBackground(
          style: estiloFundo,
          child: IndexedStack(index: _abaAtual, children: telas),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: indiceBarra,
          onDestinationSelected: (i) {
            if (i == 4) {
              _abrirMais(context);
            } else {
              _irParaAba(abasFixas[i]);
            }
          },
          backgroundColor: Colors.white,
          indicatorColor: AppTheme.verdeClaro,
          destinations: [
            for (final idx in abasFixas)
              NavigationDestination(
                icon: Icon(_menu[idx].$1),
                selectedIcon: Icon(_menu[idx].$2, color: AppTheme.verdeEscuro),
                label: _menu[idx].$3,
              ),
            const NavigationDestination(
              icon: Icon(Icons.more_horiz_outlined),
              selectedIcon: Icon(
                Icons.more_horiz,
                color: AppTheme.verdeEscuro,
              ),
              label: 'Mais',
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.fundo,
      body: Row(
        children: [
          _Sidebar(
            compact: isCompact,
            items: _menu,
            selected: _abaAtual,
            onTap: _irParaAba,
            onSair: nuvemConectada
                ? () => _confirmarSair(context)
                : (Marca.wr ? voltarAoSiteDaDemo : null),
          ),
          Expanded(
            child: FieldBackground(
              style: estiloFundo,
              child: IndexedStack(index: _abaAtual, children: telas),
            ),
          ),
        ],
      ),
    );
  }
}

/// Na demonstração não há login: "Sair" volta para a página de entrada.
void voltarAoSiteDaDemo() =>
    launchUrl(Uri.base.resolve('../'), webOnlyWindowName: '_self');

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.compact,
    required this.items,
    required this.selected,
    required this.onTap,
    this.onSair,
  });

  final bool compact;
  final List<(IconData, IconData, String)> items;
  final int selected;
  final ValueChanged<int> onTap;
  final VoidCallback? onSair;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: compact ? 76 : 232,
      color: AppTheme.verdeSidebar,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Logo Flor do Ananin
          Row(
            mainAxisAlignment:
                compact ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  Marca.icone,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Marca.nome,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                        ),
                      ),
                      Text(
                        Marca.curto,
                        style: TextStyle(
                          color: AppTheme.verdeBarra,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 28),
          for (var i = 0; i < items.length; i++)
            _SidebarItem(
              icon: i == selected ? items[i].$2 : items[i].$1,
              label: items[i].$3,
              active: i == selected,
              compact: compact,
              onTap: () => onTap(i),
            ),
          if (onSair != null) ...[
            const Spacer(),
            const Divider(color: Colors.white24, height: 18),
            _SidebarItem(
              icon: Icons.logout,
              label: 'Sair',
              active: false,
              compact: compact,
              onTap: onSair!,
            ),
          ],
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.compact,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.white : AppTheme.textoSidebar;
    final tile = Material(
      color: active ? AppTheme.verdePrincipal : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        hoverColor: Colors.white10,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            mainAxisAlignment:
                compact ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              if (!compact) ...[
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: compact ? Tooltip(message: label, child: tile) : tile,
    );
  }
}
