import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/escolinha_provider.dart';
import '../theme/app_theme.dart';

/// Rateio e Uniformes — modelo 100% colaborativo, sem fins de lucro.
///
/// Uniformes e todo o material são comprados em grupo pelo custo e
/// divididos igualmente entre os pais. Não há venda, mensalidade ou
/// lucro aqui: nenhum preço é inventado — onde falta o valor real, o
/// texto diz "a confirmar".
class RateioScreen extends StatelessWidget {
  const RateioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();
    final ativos = provider.alunosAtivos;
    final materiais = provider.materiais;
    final fundoEscuro = provider.estiloFundo.escuro;

    final tamanhos = <String, int>{};
    for (final aluno in ativos) {
      final tamanho = aluno.tamanhoCamisa.trim().isEmpty
          ? 'a confirmar'
          : aluno.tamanhoCamisa.trim();
      tamanhos[tamanho] = (tamanhos[tamanho] ?? 0) + 1;
    }
    final tamanhosOrdenados = tamanhos.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final corTituloPrincipal =
        fundoEscuro ? Colors.white : AppTheme.verdeEscuro;
    final corSubtituloPrincipal =
        fundoEscuro ? const Color(0xFFE6F4D7) : AppTheme.textoSec;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Rateio e Uniformes',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: corTituloPrincipal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Escolinha colaborativa: uniformes e material são comprados em grupo pelo custo e rachados igualmente entre os pais.',
                    style: TextStyle(color: corSubtituloPrincipal, height: 1.4),
                  ),
                  const SizedBox(height: 16),

                  // Como funciona — 4 passos
                  _SecaoTitulo(
                    icone: Icons.how_to_reg_outlined,
                    titulo: 'Como funciona o rateio',
                    fundoEscuro: fundoEscuro,
                  ),
                  const SizedBox(height: 10),
                  Card(
                    color: Colors.white.withValues(alpha: 0.96),
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _PassoRateio(
                            numero: '1',
                            titulo: 'Levantamento do custo',
                            texto:
                                'A equipe levanta o custo total de uniformes e materiais do período.',
                          ),
                          _PassoRateio(
                            numero: '2',
                            titulo: 'Divisão igual entre os pais',
                            texto:
                                'O custo total é dividido igualmente pelo número de famílias participantes.',
                          ),
                          _PassoRateio(
                            numero: '3',
                            titulo: 'Tamanho na ficha',
                            texto:
                                'Cada responsável informa o tamanho da camisa na ficha do atleta.',
                          ),
                          _PassoRateio(
                            numero: '4',
                            titulo: 'Transparência',
                            texto:
                                'O valor por família é informado a todos antes da compra — valor a confirmar.',
                            ultimo: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Tamanhos informados (dados reais da ficha)
                  _SecaoTitulo(
                    icone: Icons.checkroom_outlined,
                    titulo: 'Tamanhos informados',
                    fundoEscuro: fundoEscuro,
                  ),
                  const SizedBox(height: 10),
                  Card(
                    color: Colors.white.withValues(alpha: 0.96),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${ativos.length} ${ativos.length == 1 ? 'atleta ativo' : 'atletas ativos'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (tamanhosOrdenados.isEmpty)
                            const Text(
                              'Nenhum atleta ativo ainda. Os tamanhos aparecem aqui quando as fichas forem preenchidas.',
                              style: TextStyle(color: AppTheme.textoSec),
                            )
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final e in tamanhosOrdenados)
                                  Chip(
                                    avatar: const Icon(
                                      Icons.checkroom_outlined,
                                      size: 16,
                                      color: AppTheme.verdePrincipal,
                                    ),
                                    label: Text(
                                      'Camisa ${e.key}: ${e.value} ${e.value == 1 ? 'atleta' : 'atletas'}',
                                    ),
                                  ),
                              ],
                            ),
                          const SizedBox(height: 8),
                          const Text(
                            'Para corrigir um tamanho, edite a ficha do atleta na aba Crianças.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textoSec,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Material da escolinha (dados reais do inventário)
                  _SecaoTitulo(
                    icone: Icons.inventory_2_outlined,
                    titulo: 'Material da escolinha',
                    fundoEscuro: fundoEscuro,
                  ),
                  const SizedBox(height: 10),
                  Card(
                    color: Colors.white.withValues(alpha: 0.96),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            materiais.isEmpty
                                ? 'Nenhum material cadastrado ainda.'
                                : '${materiais.length} ${materiais.length == 1 ? 'item cadastrado' : 'itens cadastrados'} no inventário',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Todo o material — bolas, coletes, cones e o restante — entra no mesmo rateio, dividido igualmente entre os pais.',
                            style: TextStyle(
                              color: AppTheme.textoSec,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Gerencie o inventário completo na aba Materiais.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textoSec,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Transparência
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.amareloClaro.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.amarelo.withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          color: AppTheme.dourado,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Sem venda, sem lucro e sem mensalidade. O valor por família é o custo total dividido pelo número de famílias — valor a confirmar.',
                            style: TextStyle(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SecaoTitulo extends StatelessWidget {
  const _SecaoTitulo({
    required this.icone,
    required this.titulo,
    required this.fundoEscuro,
  });

  final IconData icone;
  final String titulo;
  final bool fundoEscuro;

  @override
  Widget build(BuildContext context) {
    final cor = fundoEscuro ? Colors.white : AppTheme.verdeEscuro;
    return Row(
      children: [
        Icon(icone, color: cor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            titulo,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: cor,
            ),
          ),
        ),
      ],
    );
  }
}

class _PassoRateio extends StatelessWidget {
  const _PassoRateio({
    required this.numero,
    required this.titulo,
    required this.texto,
    this.ultimo = false,
  });

  final String numero;
  final String titulo;
  final String texto;
  final bool ultimo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: ultimo ? 0 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: AppTheme.verdePrincipal,
            child: Text(
              numero,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  texto,
                  style: const TextStyle(
                    color: AppTheme.textoSec,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
