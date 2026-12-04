import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/aluno.dart';
import '../models/turma.dart';
import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/foto_atleta_animada.dart';
import '../widgets/health_alert_badges.dart';
import '../widgets/turma_chip_selector.dart';
import 'aluno_detail_screen.dart';
import 'aluno_form_screen.dart';

class AlunosListScreen extends StatefulWidget {
  const AlunosListScreen({super.key});

  @override
  State<AlunosListScreen> createState() => _AlunosListScreenState();
}

class _AlunosListScreenState extends State<AlunosListScreen> {
  Turma? _turmaFiltro;
  String _busca = '';
  bool _somenteComAlerta = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final todos = provider.alunosAtivos;

    final contadores = <Turma, int>{
      for (final t in Turma.values)
        t: todos.where((a) => a.turma == t).length,
    };

    final filtrados = todos.where((aluno) {
      if (_turmaFiltro != null && aluno.turma != _turmaFiltro) return false;
      if (_somenteComAlerta &&
          !aluno.possuiAlertaSaude &&
          aluno.autorizaFotosVideos) {
        return false;
      }
      if (_busca.trim().isNotEmpty) {
        final q = _busca.toLowerCase();
        final match = aluno.nomeCompleto.toLowerCase().contains(q) ||
            aluno.blocoApto.toLowerCase().contains(q) ||
            aluno.responsavelNome.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Crianças / Atletas'),
        actions: [
          if (provider.nuvemConectada)
            IconButton(
              tooltip: 'Sincronizar lista com a nuvem',
              icon: provider.sincronizando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.amarelo,
                      ),
                    )
                  : const Icon(Icons.sync),
              onPressed: () => provider.sincronizarComNuvem(),
            ),
          IconButton(
            tooltip: _somenteComAlerta
                ? 'Mostrar todos'
                : 'Filtrar apenas com alertas de saúde/foto',
            icon: Icon(
              _somenteComAlerta
                  ? Icons.medical_services
                  : Icons.medical_services_outlined,
              color: _somenteComAlerta ? AppTheme.amarelo : Colors.white,
            ),
            onPressed: () =>
                setState(() => _somenteComAlerta = !_somenteComAlerta),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AlunoFormScreen()),
          );
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Nova Criança'),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar por nome, bloco/apto ou responsável...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _busca = v),
                ),
                const SizedBox(height: 10),
                TurmaChipSelector(
                  selecionada: _turmaFiltro,
                  contadores: contadores,
                  onChanged: (t) => setState(() => _turmaFiltro = t),
                ),
              ],
            ),
          ),
          if (provider.ultimoErroNuvem != null)
            Container(
              width: double.infinity,
              color: const Color(0xFFFFF3E0),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.cloud_off,
                    size: 18,
                    color: AppTheme.laranjaAlerta,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      provider.ultimoErroNuvem!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.laranjaAlerta,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => provider.sincronizarComNuvem(),
                    child: const Text('Tentar'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => provider.sincronizarComNuvem(),
              child: filtrados.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.45,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.sports_soccer,
                                    size: 56,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    todos.isEmpty
                                        ? 'Nenhuma criança cadastrada ainda.\nToque em "Nova Criança" ou puxe para baixo para sincronizar!'
                                        : 'Nenhuma criança encontrada com esses filtros.',
                                    textAlign: TextAlign.center,
                                    style:
                                        TextStyle(color: Colors.grey.shade700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                      itemCount: filtrados.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final aluno = filtrados[index];
                        final cartoes =
                            provider.totalCartoesVerdesAluno(aluno.id);
                        return _AlunoCard(
                          aluno: aluno,
                          cartoesVerdes: cartoes,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AlunoDetailScreen(alunoId: aluno.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlunoCard extends StatelessWidget {
  final Aluno aluno;
  final int cartoesVerdes;
  final VoidCallback onTap;

  const _AlunoCard({
    required this.aluno,
    required this.cartoesVerdes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              FotoAtletaAnimada(
                fotoBase64: aluno.fotoBase64,
                estiloCodigo: aluno.estiloFoto,
                width: 58,
                height: 58,
                circular: true,
                mostrarTag: false,
                corFallback: aluno.turma.cor,
                iniciais: aluno.nomeCompleto.isNotEmpty
                    ? aluno.nomeCompleto[0].toUpperCase()
                    : '?',
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            aluno.nomeCompleto,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: aluno.turma.cor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            aluno.turma.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: aluno.turma.cor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${aluno.idade} anos • ${aluno.blocoApto.isEmpty ? "Bloco/Apto não informado" : aluno.blocoApto} • Camisa ${aluno.tamanhoCamisa}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    if (cartoesVerdes > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 16,
                            color: AppTheme.verdePrincipal,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$cartoesVerdes cartão(ões) verde(s)',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.verdeEscuro,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (aluno.possuiAlertaSaude || !aluno.autorizaFotosVideos) ...[
                      const SizedBox(height: 6),
                      HealthAlertBadges(aluno: aluno, compacto: true),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
