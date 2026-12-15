import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena_provider.dart';
import '../arena_theme.dart';

class LoginArenaScreen extends StatefulWidget {
  const LoginArenaScreen({super.key, this.onVoltar});
  final VoidCallback? onVoltar;

  @override
  State<LoginArenaScreen> createState() => _LoginArenaScreenState();
}

class _LoginArenaScreenState extends State<LoginArenaScreen> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _carregando = false;
  bool _verSenha = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    final p = context.read<ArenaProvider>();
    setState(() {
      _carregando = true;
      _erro = null;
    });
    final erro = await p.entrar(_email.text, _senha.text);
    if (!mounted) return;
    setState(() {
      _carregando = false;
      _erro = erro;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ArenaProvider>();
    final semPermissao = p.acesso == EstadoAcesso.semPermissao;

    return Scaffold(
      backgroundColor: ArenaTheme.verdeNoite,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CircleAvatar(
                      radius: 44,
                      backgroundColor: ArenaTheme.dourado,
                      child: CircleAvatar(
                        radius: 41,
                        backgroundImage:
                            AssetImage('assets/images/arena/prof_fabio.jpg'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Área do Professor',
                      textAlign: TextAlign.center,
                      style: ArenaTheme.titulo(24),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Jiu-Jitsu & Funcional · Flor do Ananin',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ArenaTheme.textoSec),
                    ),
                    const SizedBox(height: 24),
                    if (p.modoLocal) ..._modoLocal(p) else ..._formulario(p),
                    if (semPermissao) ...[
                      const SizedBox(height: 16),
                      _aviso(
                        'Sua conta entrou, mas ainda não está liberada na '
                        'equipe da Arena. Peça ao administrador para incluir '
                        'seu usuário na tabela arena_equipe.',
                      ),
                      TextButton(
                        onPressed: p.sair,
                        child: const Text('Sair desta conta'),
                      ),
                    ],
                    if (widget.onVoltar != null) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: widget.onVoltar,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Voltar para a página inicial'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _modoLocal(ArenaProvider p) => [
        _aviso(
          'Modo local: a nuvem (Supabase) ainda não foi configurada. '
          'Os dados ficam salvos só neste aparelho.',
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: p.entrarModoLocal,
          icon: const Icon(Icons.login),
          label: const Text('Entrar no painel'),
        ),
      ];

  List<Widget> _formulario(ArenaProvider p) => [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(
            labelText: 'E-mail',
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _senha,
          obscureText: !_verSenha,
          onSubmitted: (_) => _entrar(),
          decoration: InputDecoration(
            labelText: 'Senha',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _verSenha ? 'Esconder senha' : 'Mostrar senha',
              icon: Icon(_verSenha ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _verSenha = !_verSenha),
            ),
          ),
        ),
        if (_erro != null) ...[
          const SizedBox(height: 12),
          Text(_erro!, style: const TextStyle(color: ArenaTheme.vermelho)),
        ],
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _carregando ? null : _entrar,
          child: _carregando
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Entrar'),
        ),
      ];

  Widget _aviso(String texto) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ArenaTheme.douradoClaro,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(texto, style: const TextStyle(fontSize: 13)),
      );
}
