import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';
import '../models/registros.dart';

class ConfigArenaScreen extends StatefulWidget {
  const ConfigArenaScreen({super.key});

  @override
  State<ConfigArenaScreen> createState() => _ConfigArenaScreenState();
}

class _ConfigArenaScreenState extends State<ConfigArenaScreen> {
  late final Map<String, TextEditingController> _c;
  late int _diaVenc;
  final _url = TextEditingController();
  final _key = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cfg = context.read<ArenaProvider>().config;
    String preco(double v) => v == 0 ? '' : v.toStringAsFixed(2).replaceAll('.', ',');
    _c = {
      'nome': TextEditingController(text: cfg.nomeProfessor),
      'whats': TextEditingController(text: cfg.whatsappProfessor),
      'insta': TextEditingController(text: cfg.instagram),
      'face': TextEditingController(text: cfg.facebook),
      'yt': TextEditingController(text: cfg.youtube),
      'local': TextEditingController(text: cfg.local),
      'sobre': TextEditingController(text: cfg.sobre),
      'bio': TextEditingController(text: cfg.bioProfessor),
      'jiu': TextEditingController(text: preco(cfg.precoJiuJitsu)),
      'func': TextEditingController(text: preco(cfg.precoFuncional)),
      'combo': TextEditingController(text: preco(cfg.precoCombo)),
      'pix': TextEditingController(text: cfg.chavePix),
      'meta': TextEditingController(text: '${cfg.aulasParaGrau}'),
    };
    _diaVenc = cfg.diaVencimentoPadrao;
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    _url.dispose();
    _key.dispose();
    super.dispose();
  }

  /// Aceita "150", "150,50", "1.150,00" e "150.50".
  double _num(String k) {
    var t = _c[k]!.text.trim().replaceAll('R\$', '').replaceAll(' ', '');
    if (t.contains(',')) t = t.replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(t) ?? 0;
  }

  Future<void> _salvar() async {
    final p = context.read<ArenaProvider>();
    await p.salvarConfig(
      ArenaConfig(
        nomeProfessor: _c['nome']!.text.trim(),
        whatsappProfessor: _c['whats']!.text.trim(),
        instagram: _c['insta']!.text.trim().replaceAll('@', ''),
        facebook: _c['face']!.text.trim(),
        youtube: _c['yt']!.text.trim(),
        local: _c['local']!.text.trim(),
        sobre: _c['sobre']!.text.trim(),
        bioProfessor: _c['bio']!.text.trim(),
        precoJiuJitsu: _num('jiu'),
        precoFuncional: _num('func'),
        precoCombo: _num('combo'),
        diaVencimentoPadrao: _diaVenc,
        chavePix: _c['pix']!.text.trim(),
        aulasParaGrau: int.tryParse(_c['meta']!.text.trim()) ?? 30,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configurações salvas. ✅')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    Widget campo(String k, String rotulo,
            {String? dica, TextInputType? teclado, int linhas = 1}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            controller: _c[k],
            keyboardType: teclado,
            maxLines: linhas,
            decoration: InputDecoration(labelText: rotulo, hintText: dica),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        actions: [
          TextButton(
            onPressed: _salvar,
            child: const Text('Salvar', style: TextStyle(color: ArenaTheme.dourado)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LarguraMax(
            max: 760,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SecaoTitulo('Página pública'),
                campo('nome', 'Nome exibido'),
                campo('whats', 'WhatsApp do professor', dica: '(91) 9 0000-0000', teclado: TextInputType.phone),
                campo('insta', 'Instagram', dica: 'usuario (sem @)'),
                campo('face', 'Facebook', dica: 'link da página (em branco = não aparece)'),
                campo('yt', 'YouTube', dica: 'link do canal ou @canal (em branco = não aparece)'),
                campo('local', 'Local das aulas'),
                campo('sobre', 'Texto de apresentação (topo do site)', linhas: 3),
                campo(
                  'bio',
                  'Quem é o professor (trajetória, faixa, equipe, anos de experiência)',
                  linhas: 5,
                ),
                SecaoTitulo('Planos (valor mensal em R\$)'),
                Row(
                  children: [
                    Expanded(child: campo('jiu', 'Jiu-Jitsu', teclado: TextInputType.number)),
                    const SizedBox(width: 8),
                    Expanded(child: campo('func', 'Funcional', teclado: TextInputType.number)),
                    const SizedBox(width: 8),
                    Expanded(child: campo('combo', 'Combo', teclado: TextInputType.number)),
                  ],
                ),
                const Text(
                  'Preços em branco não aparecem no site — aparece "Consulte".',
                  style: TextStyle(fontSize: 12, color: ArenaTheme.textoSec),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _diaVenc,
                  decoration: const InputDecoration(labelText: 'Vencimento padrão'),
                  items: [
                    for (var d = 1; d <= 28; d++)
                      DropdownMenuItem(value: d, child: Text('Todo dia $d')),
                  ],
                  onChanged: (v) => setState(() => _diaVenc = v ?? _diaVenc),
                ),
                const SizedBox(height: 12),
                campo('pix', 'Chave Pix (vai na mensagem de cobrança)'),
                SecaoTitulo('Jiu-Jitsu'),
                campo('meta', 'Meta de aulas para sugerir novo grau', teclado: TextInputType.number),
                FilledButton.icon(
                  onPressed: _salvar,
                  icon: const Icon(Icons.save),
                  label: const Text('Salvar configurações'),
                ),
                SecaoTitulo('Nuvem e backup'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.modoLocal
                              ? '🟡 Modo local — dados só neste aparelho.'
                              : p.cloud.autenticado
                                  ? '🟢 Conectado como ${p.cloud.email ?? ''}'
                                  : '🔵 Supabase configurado (sem login).',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (p.ultimaSync != null)
                          Text('Última sincronização: ${p.ultimaSync!.hour.toString().padLeft(2, '0')}:${p.ultimaSync!.minute.toString().padLeft(2, '0')}'),
                        if (p.store.pendentes > 0)
                          Text('${p.store.pendentes} alteração(ões) aguardando envio.'),
                        if (p.modoLocal && !p.cloud.configuradoPorBuild) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'Para usar em vários aparelhos, informe o mesmo Supabase '
                            'da escolinha (Project URL e anon key):',
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _url,
                            decoration: const InputDecoration(labelText: 'Project URL'),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _key,
                            decoration: const InputDecoration(labelText: 'anon / publishable key'),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.tonal(
                            onPressed: () async {
                              await p.cloud.salvarConfiguracaoManual(_url.text, _key.text);
                              if (!context.mounted) return;
                              Navigator.of(context).popUntil((r) => r.isFirst);
                              await p.sair();
                            },
                            child: const Text('Conectar e fazer login'),
                          ),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final json = const JsonEncoder.withIndent('  ')
                                .convert(p.store.exportarBackup());
                            await Clipboard.setData(ClipboardData(text: json));
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Backup copiado. Cole num e-mail ou no bloco de notas para guardar.',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_all),
                          label: const Text('Copiar backup (JSON)'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
