import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../marca.dart';
import '../models/papel_usuario.dart';
import '../providers/escolinha_provider.dart';
import '../services/cloud_sync_service.dart';
import '../services/file_saver.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';

class ConfiguracoesScreen extends StatefulWidget {
  const ConfiguracoesScreen({super.key});

  @override
  State<ConfiguracoesScreen> createState() => _ConfiguracoesScreenState();
}

class _ConfiguracoesScreenState extends State<ConfiguracoesScreen> {
  final _nomeMonitorCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();
  bool _ocupadoNuvem = false;
  bool _carregandoPerfis = false;
  List<PerfilUsuario>? _perfis;
  String? _erroPerfis;

  @override
  void initState() {
    super.initState();
    final provider = context.read<EscolinhaProvider>();
    _nomeMonitorCtrl.text = provider.nomeMonitorPersonalizado;
    _urlCtrl.text = provider.urlSupabase;
    _keyCtrl.text = provider.anonKeySupabase;
  }

  @override
  void dispose() {
    _nomeMonitorCtrl.dispose();
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    super.dispose();
  }

  String _formatarHora(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    final s = d.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Future<void> _conectarNuvem() async {
    final provider = context.read<EscolinhaProvider>();
    setState(() => _ocupadoNuvem = true);
    try {
      if (!provider.nuvemConfiguradaPorBuild) {
        if (_urlCtrl.text.trim().isEmpty || _keyCtrl.text.trim().isEmpty) {
          throw Exception('Informe a URL e a Anon Key do projeto Supabase.');
        }
        await provider.salvarConfiguracaoNuvem(
          url: _urlCtrl.text.trim(),
          anonKey: _keyCtrl.text.trim(),
        );
      }

      if (_emailCtrl.text.trim().isEmpty || _senhaCtrl.text.isEmpty) {
        throw Exception('Informe o e-mail e a senha do monitor.');
      }

      await provider.entrarNaNuvem(
        email: _emailCtrl.text.trim(),
        senha: _senhaCtrl.text,
      );

      if (mounted) {
        _senhaCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Conectado! Sincronização em tempo real ativada com a equipe.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(CloudSyncService.descreverErroAutenticacao(e)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _ocupadoNuvem = false);
    }
  }

  Future<void> _carregarPerfis() async {
    final provider = context.read<EscolinhaProvider>();
    setState(() {
      _carregandoPerfis = true;
      _erroPerfis = null;
    });
    try {
      final lista = await provider.listarPerfisAcesso();
      if (!mounted) return;
      setState(() => _perfis = lista);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erroPerfis =
            'Não foi possível carregar os perfis (verifique se o SQL de perfis foi executado no Supabase): $e';
      });
    } finally {
      if (mounted) setState(() => _carregandoPerfis = false);
    }
  }

  Future<void> _alterarPapel(PerfilUsuario perfil, PapelUsuario novoPapel) async {
    final provider = context.read<EscolinhaProvider>();
    if (perfil.userId == provider.usuarioId &&
        novoPapel != PapelUsuario.monitor) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Você não pode remover o seu próprio acesso de Monitor.',
          ),
        ),
      );
      return;
    }
    try {
      await provider.alterarPapelUsuario(
        userId: perfil.userId,
        papel: novoPapel,
      );
      await _carregarPerfis();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${perfil.email} agora é ${novoPapel.label}.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao atualizar nível de acesso: $e')),
      );
    }
  }

  Future<void> _exportarArquivoJson(BuildContext context) async {
    final provider = context.read<EscolinhaProvider>();
    final jsonStr = await provider.exportarBackupJson();
    final hoje = DateTime.now();
    final nomeArquivo =
        '${Marca.arquivoBackup}_${hoje.year}${hoje.month.toString().padLeft(2, '0')}${hoje.day.toString().padLeft(2, '0')}.json';

    try {
      final path = await salvarArquivoTexto(
        nomeArquivo: nomeArquivo,
        conteudo: jsonStr,
      );
      if (context.mounted && path != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup salvo com sucesso: $path')),
        );
      }
    } catch (e) {
      await Clipboard.setData(ClipboardData(text: jsonStr));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Backup copiado para a área de transferência (cole em um arquivo .json).',
            ),
          ),
        );
      }
    }
  }

  Future<void> _importarArquivoJson(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final bytes = result.files.first.bytes;
      if (bytes == null) return;
      final jsonStr = utf8.decode(bytes);

      if (!context.mounted) return;
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Restaurar backup?'),
          content: const Text(
            'Os dados atuais serão substituídos pelos dados do arquivo de backup.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Restaurar'),
            ),
          ],
        ),
      );
      if (confirmar == true && context.mounted) {
        await context.read<EscolinhaProvider>().importarBackupJson(jsonStr);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Backup restaurado com sucesso!')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao importar backup: $e')),
        );
      }
    }
  }

  Future<void> _copiarJsonBackup(BuildContext context) async {
    final jsonStr =
        await context.read<EscolinhaProvider>().exportarBackupJson();
    await Clipboard.setData(ClipboardData(text: jsonStr));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Backup JSON copiado para a área de transferência!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EscolinhaProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Nuvem, Backup e Configurações')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ESTILO DO FUNDO (CAMPO DE FUTEBOL)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.stadium_outlined,
                            color: AppTheme.verdeEscuro,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Fundo do Aplicativo (Campo de Futebol)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.verdeEscuro,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Escolha o estilo do campo desenhado no fundo das telas (vertical no celular e horizontal no computador):',
                        style: TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: FieldStyle.values.map((estilo) {
                          final sel = provider.estiloFundo == estilo;
                          return ChoiceChip(
                            selected: sel,
                            selectedColor: AppTheme.verdeClaro,
                            label: Text(
                              estilo.label,
                              style: TextStyle(
                                fontWeight:
                                    sel ? FontWeight.bold : FontWeight.w500,
                                color: sel
                                    ? AppTheme.verdeEscuro
                                    : Colors.black87,
                              ),
                            ),
                            onSelected: (_) => provider.salvarEstiloFundo(estilo),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // NOME DO MONITOR NA SAUDAÇÃO
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            color: AppTheme.verdeEscuro,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Seu Nome na Tela Inicial',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.verdeEscuro,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Personalize como o app te cumprimenta (ex.: "Bom dia, Dagoberto"). Se deixar vazio, usa o nome do e-mail ou saudação genérica.',
                        style: TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _nomeMonitorCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: 'Nome de exibição',
                                hintText: provider.nomeExibicaoMonitor.isEmpty
                                    ? 'Ex.: Dagoberto'
                                    : provider.nomeExibicaoMonitor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () async {
                              await provider.salvarNomeMonitor(
                                _nomeMonitorCtrl.text,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Nome salvo com sucesso!'),
                                  ),
                                );
                              }
                            },
                            child: const Text('Salvar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // SINCRONIZAÇÃO EM NUVEM (EQUIPE DE MONITORES - SUPABASE)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: provider.nuvemConectada
                        ? AppTheme.verdePrincipal
                        : Colors.grey.shade300,
                    width: provider.nuvemConectada ? 1.8 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            provider.nuvemConectada
                                ? Icons.cloud_done
                                : Icons.cloud_off_outlined,
                            color: provider.nuvemConectada
                                ? AppTheme.verdePrincipal
                                : AppTheme.azulMarinho,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Sincronização em Tempo Real (Equipe)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.verdeEscuro,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: provider.nuvemConectada
                                  ? AppTheme.verdeClaro
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              provider.nuvemConectada ? 'ONLINE' : 'OFFLINE',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: provider.nuvemConectada
                                    ? AppTheme.verdeEscuro
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (provider.nuvemConectada) ...[
                        Text(
                          'Monitor logado: ${provider.emailMonitor ?? "-"}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (provider.ultimaSincronizacao != null)
                          Text(
                            'Última sincronização: ${_formatarHora(provider.ultimaSincronizacao!)}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        if (provider.ultimoErroNuvem != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            provider.ultimoErroNuvem!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.vermelhoAlerta,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            ElevatedButton.icon(
                              onPressed: provider.sincronizando
                                  ? null
                                  : () async {
                                      await provider.sincronizarComNuvem();
                                      if (context.mounted) {
                                        final msg = provider.ultimoErroNuvem ??
                                            'Sincronizado! ${provider.alunos.length} aluno(s) e ${provider.encontros.length} encontro(s).';
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                      }
                                    },
                              icon: const Icon(Icons.sync),
                              label: Text(
                                provider.sincronizando
                                    ? 'Sincronizando...'
                                    : 'Sincronizar Agora',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: provider.sincronizando
                                  ? null
                                  : () async {
                                      await provider.sincronizarComNuvem(
                                        forcarEnvioLocais: true,
                                      );
                                      if (context.mounted) {
                                        final msg = provider.ultimoErroNuvem ??
                                            'Dados enviados! ${provider.alunos.length} aluno(s) sincronizados na nuvem.';
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                      }
                                    },
                              icon: const Icon(Icons.cloud_upload_outlined),
                              label: const Text('Enviar Dados Locais'),
                            ),
                            TextButton.icon(
                              onPressed: () => provider.sairDaNuvem(),
                              icon: const Icon(
                                Icons.logout,
                                color: AppTheme.vermelhoAlerta,
                              ),
                              label: const Text(
                                'Sair',
                                style: TextStyle(
                                  color: AppTheme.vermelhoAlerta,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        const Text(
                          'Conecte todos os celulares e computadores da escolinha ao mesmo banco gratuito no Supabase para compartilhar alunos, chamadas e QR Codes em tempo real.',
                          style: TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        if (!provider.nuvemConfiguradaPorBuild) ...[
                          TextField(
                            controller: _urlCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Supabase Project URL',
                              hintText: 'https://xxxx.supabase.co',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _keyCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Supabase Anon Key',
                              hintText: 'eyJhbGciOi...',
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'E-mail do Monitor',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _senhaCtrl,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Senha',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _ocupadoNuvem ? null : _conectarNuvem,
                          icon: const Icon(Icons.cloud_sync),
                          label: Text(
                            _ocupadoNuvem
                                ? 'Conectando...'
                                : 'Entrar e Ativar Sincronização',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // NÍVEIS DE ACESSO (EQUIPE / PAIS)
              if (provider.nuvemConectada && provider.ehMonitor) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.admin_panel_settings_outlined,
                              color: AppTheme.verdeEscuro,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Níveis de Acesso (Equipe e Pais)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.verdeEscuro,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed:
                                  _carregandoPerfis ? null : _carregarPerfis,
                              icon: _carregandoPerfis
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.refresh, size: 18),
                              label: Text(
                                _perfis == null ? 'Carregar contas' : 'Atualizar',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Novos cadastros feitos pelo site entram automaticamente como "Responsável" (Área dos Responsáveis). Aqui você pode promover alguém para "Monitor / Equipe".',
                          style: TextStyle(fontSize: 13),
                        ),
                        if (_erroPerfis != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _erroPerfis!,
                            style: const TextStyle(
                              color: AppTheme.vermelhoAlerta,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                        if (_perfis != null) ...[
                          const SizedBox(height: 12),
                          if (_perfis!.isEmpty)
                            const Text(
                              'Nenhuma conta encontrada ainda.',
                              style: TextStyle(color: AppTheme.textoSec),
                            )
                          else
                            ..._perfis!.map((perfil) {
                              final ehProprio =
                                  perfil.userId == provider.usuarioId;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.fundoLista,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppTheme.borda,
                                  ),
                                ),
                                child: Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 10,
                                  runSpacing: 8,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          perfil.nome.trim().isNotEmpty
                                              ? perfil.nome
                                              : perfil.email,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (perfil.email.isNotEmpty)
                                          Text(
                                            ehProprio
                                                ? '${perfil.email} (você)'
                                                : perfil.email,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textoSec,
                                            ),
                                          ),
                                      ],
                                    ),
                                    SegmentedButton<PapelUsuario>(
                                      segments: const [
                                        ButtonSegment<PapelUsuario>(
                                          value: PapelUsuario.monitor,
                                          label: Text('Monitor'),
                                        ),
                                        ButtonSegment<PapelUsuario>(
                                          value: PapelUsuario.responsavel,
                                          label: Text('Pais'),
                                        ),
                                      ],
                                      selected: {perfil.papel},
                                      onSelectionChanged: ehProprio
                                          ? null
                                          : (sel) => _alterarPapel(
                                                perfil,
                                                sel.first,
                                              ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // BACKUP JSON LOCAL
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.backup_outlined,
                            color: AppTheme.verdeEscuro,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Backup Manual (.json)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.verdeEscuro,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Mesmo com nuvem ativa, você pode guardar uma cópia de segurança em arquivo .json a qualquer momento.',
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _exportarArquivoJson(context),
                            icon: const Icon(Icons.download),
                            label: const Text('Exportar Backup (.json)'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _importarArquivoJson(context),
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Importar Backup (.json)'),
                          ),
                          TextButton.icon(
                            onPressed: () => _copiarJsonBackup(context),
                            icon: const Icon(Icons.copy),
                            label: const Text('Copiar JSON'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // DADOS DE TESTE
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.science_outlined,
                            color: AppTheme.azulMarinho,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Dados de Teste / Demonstração',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.azulMarinho,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        Marca.wr
                            ? 'Recoloca os atletas fictícios da demonstração.'
                            : 'Adiciona 3 alunos fictícios (Sub-7, Sub-11 e Sub-14) com alertas de saúde/foto e 1 encontro de chamada para testar todas as telas, QR Code e PDFs.',
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await provider.carregarDadosDemonstracao();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Dados de demonstração carregados!',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.auto_fix_high),
                        label: const Text('Carregar Alunos de Demonstração'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // SOBRE
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sobre o Aplicativo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.verdeEscuro,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '${Marca.projeto}\n'
                        'Versão 1.1.0\n\n'
                        '• Turmas: Sub-7, Sub-11 e Sub-14\n'
                        '• Sincronização em tempo real entre vários celulares (Supabase)\n'
                        '• Presença automática por QR Code na carteirinha (Frente + Verso)\n'
                        '• Cronômetro moderno de partidas com placar\n'
                        '• Fotos com estilos animados (Free Fire, GTA 6, temas de meninas) e upload de GIF',
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Resumo atual: ${provider.alunos.length} cadastro(s), ${provider.encontros.length} encontro(s) registrado(s).',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
