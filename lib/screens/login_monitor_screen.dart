import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/escolinha_provider.dart';
import '../services/cloud_sync_service.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';

class LoginMonitorScreen extends StatefulWidget {
  const LoginMonitorScreen({super.key});

  @override
  State<LoginMonitorScreen> createState() => _LoginMonitorScreenState();
}

class _LoginMonitorScreenState extends State<LoginMonitorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();
  bool _ocultarSenha = true;
  bool _entrando = false;
  String? _erro;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    super.dispose();
  }

  Future<void> _fazerLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _entrando = true;
      _erro = null;
    });

    try {
      await context.read<EscolinhaProvider>().entrarNaNuvem(
            email: _emailCtrl.text.trim(),
            senha: _senhaCtrl.text,
          );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = CloudSyncService.descreverErroAutenticacao(e);
      });
    } finally {
      if (mounted) setState(() => _entrando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FieldBackground(
      style: FieldStyle.gramado,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          'assets/images/app_icon.jpg',
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sports_soccer,
                            size: 20,
                            color: AppTheme.verdePrincipal,
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'FUTEBOL DA CRIANÇADA',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.verdeEscuro,
                              ),
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.sports_soccer,
                            size: 20,
                            color: AppTheme.verdePrincipal,
                          ),
                        ],
                      ),
                      const Text(
                        'Condomínio Flor do Ananin • Acesso dos Monitores',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                      const SizedBox(height: 22),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'E-mail do Monitor',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) =>
                            (v == null || !v.contains('@'))
                                ? 'Informe um e-mail válido'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _senhaCtrl,
                        obscureText: _ocultarSenha,
                        decoration: InputDecoration(
                          labelText: 'Senha',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _ocultarSenha
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () =>
                                setState(() => _ocultarSenha = !_ocultarSenha),
                          ),
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'Informe sua senha'
                            : null,
                        onFieldSubmitted: (_) => _fazerLogin(),
                      ),
                      if (_erro != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppTheme.vermelhoAlerta
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.error_outline,
                                  size: 18,
                                  color: AppTheme.vermelhoAlerta,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _erro!,
                                  style: const TextStyle(
                                    color: AppTheme.vermelhoAlerta,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _entrando ? null : _fazerLogin,
                          icon: _entrando
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.cloud_done_outlined),
                          label: Text(
                            _entrando
                                ? 'Conectando...'
                                : 'Entrar e Sincronizar',
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _entrando
                            ? null
                            : () => context
                                .read<EscolinhaProvider>()
                                .continuarOfflineSemLogin(),
                        child: const Text(
                          'Continuar apenas Offline neste aparelho',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
