import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/escolinha_provider.dart';
import '../services/cloud_sync_service.dart';
import '../theme/app_theme.dart';
import '../widgets/field_background.dart';

class LoginMonitorScreen extends StatefulWidget {
  const LoginMonitorScreen({
    super.key,
    this.iniciarComoResponsavel = false,
    this.onVoltarLanding,
  });

  /// Quando true, a tela já abre na aba de cadastro de responsável
  /// (usado pelo botão "Área dos Responsáveis" da página pública).
  final bool iniciarComoResponsavel;

  /// Ação opcional para voltar à página inicial pública na Web.
  final VoidCallback? onVoltarLanding;

  @override
  State<LoginMonitorScreen> createState() => _LoginMonitorScreenState();
}

class _LoginMonitorScreenState extends State<LoginMonitorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();
  final _confirmarSenhaCtrl = TextEditingController();

  bool _modoCadastroResponsavel = false;
  bool _ocultarSenha = true;
  bool _entrando = false;
  String? _erro;
  String? _avisoSucesso;

  @override
  void initState() {
    super.initState();
    _modoCadastroResponsavel = widget.iniciarComoResponsavel;
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    _confirmarSenhaCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviarFormulario() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _entrando = true;
      _erro = null;
      _avisoSucesso = null;
    });

    try {
      final provider = context.read<EscolinhaProvider>();
      if (_modoCadastroResponsavel) {
        final entrouAgora = await provider.cadastrarResponsavelNaNuvem(
          nome: _nomeCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          senha: _senhaCtrl.text,
        );
        if (!mounted) return;
        if (!entrouAgora) {
          setState(() {
            _modoCadastroResponsavel = false;
            _senhaCtrl.clear();
            _confirmarSenhaCtrl.clear();
            _avisoSucesso =
                'Conta criada! Enviamos um link de confirmação para o seu e-mail. Confirme lá e volte aqui para entrar.';
          });
        }
      } else {
        await provider.entrarNaNuvem(
          email: _emailCtrl.text.trim(),
          senha: _senhaCtrl.text,
        );
      }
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
    final nuvemPorBuild = context.select<EscolinhaProvider, bool>(
      (p) => p.nuvemConfiguradaPorBuild,
    );
    final avisoSessao = context.select<EscolinhaProvider, String?>(
      (p) => p.avisoSessaoEncerrada,
    );
    final mostrarBotaoOffline = !(kIsWeb && nuvemPorBuild);

    return FieldBackground(
      style: FieldStyle.jogoGramado,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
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
                        if (widget.onVoltarLanding != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed:
                                  _entrando ? null : widget.onVoltarLanding,
                              icon: const Icon(Icons.arrow_back, size: 18),
                              label: const Text('Voltar à página inicial'),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4,
                                ),
                              ),
                            ),
                          ),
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
                          'Condomínio Flor do Ananin • Equipe e Famílias',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<bool>(
                            segments: [
                              const ButtonSegment<bool>(
                                value: false,
                                icon: Icon(Icons.login, size: 17),
                                label: Text('Entrar'),
                              ),
                              ButtonSegment<bool>(
                                value: true,
                                icon: const Icon(
                                  Icons.family_restroom,
                                  size: 17,
                                ),
                                label: Text(
                                  MediaQuery.sizeOf(context).width < 430
                                      ? 'Criar conta'
                                      : 'Sou Responsável / Criar conta',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                            selected: {_modoCadastroResponsavel},
                            onSelectionChanged: _entrando
                                ? null
                                : (sel) {
                                    setState(() {
                                      _modoCadastroResponsavel = sel.first;
                                      _erro = null;
                                      _avisoSucesso = null;
                                    });
                                  },
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_modoCadastroResponsavel) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF4DF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Crie sua conta de responsável para preencher a ficha de inscrição e autorização do seu filho(a) com segurança.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.verdeEscuro,
                              ),
                            ),
                          ),
                          TextFormField(
                            controller: _nomeCtrl,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nome do Pai / Mãe / Responsável',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) {
                              if (!_modoCadastroResponsavel) return null;
                              return (v == null || v.trim().length < 3)
                                  ? 'Informe seu nome completo'
                                  : null;
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: _modoCadastroResponsavel
                                ? 'Seu E-mail'
                                : 'E-mail (Monitor ou Responsável)',
                            prefixIcon: const Icon(Icons.email_outlined),
                          ),
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Informe um e-mail válido'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _senhaCtrl,
                          obscureText: _ocultarSenha,
                          decoration: InputDecoration(
                            labelText: _modoCadastroResponsavel
                                ? 'Crie uma senha (mín. 6 caracteres)'
                                : 'Senha',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _ocultarSenha
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => _ocultarSenha = !_ocultarSenha,
                              ),
                            ),
                          ),
                          validator: (v) => (v == null || v.length < 6)
                              ? 'A senha deve ter pelo menos 6 caracteres'
                              : null,
                          onFieldSubmitted: _modoCadastroResponsavel
                              ? null
                              : (_) => _enviarFormulario(),
                        ),
                        if (_modoCadastroResponsavel) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _confirmarSenhaCtrl,
                            obscureText: _ocultarSenha,
                            decoration: const InputDecoration(
                              labelText: 'Confirmar senha',
                              prefixIcon: Icon(Icons.lock_reset_outlined),
                            ),
                            validator: (v) {
                              if (!_modoCadastroResponsavel) return null;
                              if (v != _senhaCtrl.text) {
                                return 'As senhas não conferem';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _enviarFormulario(),
                          ),
                        ],
                        if (avisoSessao != null &&
                            _avisoSucesso == null &&
                            _erro == null) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.laranjaAlerta
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.timer_off_outlined,
                                    size: 18,
                                    color: AppTheme.laranjaAlerta,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    avisoSessao,
                                    style: const TextStyle(
                                      color: Color(0xFF5D4037),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (_avisoSucesso != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF4DF),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.verdePrincipal
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.check_circle_outline,
                                    size: 18,
                                    color: AppTheme.verdePrincipal,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _avisoSucesso!,
                                    style: const TextStyle(
                                      color: AppTheme.verdeEscuro,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
                            onPressed: _entrando ? null : _enviarFormulario,
                            icon: _entrando
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    _modoCadastroResponsavel
                                        ? Icons.person_add_alt_1
                                        : Icons.cloud_done_outlined,
                                  ),
                            label: Text(
                              _entrando
                                  ? (_modoCadastroResponsavel
                                      ? 'Criando conta...'
                                      : 'Conectando...')
                                  : (_modoCadastroResponsavel
                                      ? 'Criar Conta de Responsável'
                                      : 'Entrar'),
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                        ),
                        if (!_modoCadastroResponsavel &&
                            mostrarBotaoOffline) ...[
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
