import 'package:flutter/material.dart';

import '../api.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onHome;
  final VoidCallback onRegister;
  final void Function(SessionUser user) onLogin;
  const LoginScreen({super.key, required this.onHome, required this.onRegister, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _password = TextEditingController();
  bool _visible = false;
  bool _loading = false;
  String _error = '';

  @override
  void dispose() {
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final user = await Api.login(_user.text, _password.text);
      if (!mounted) return;
      widget.onLogin(user);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openRecovery() {
    showDialog<void>(
      context: context,
      barrierColor: C.overlay,
      builder: (_) => _RecoveryDialog(initialUser: _user.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 640;
    return AuthShell(
      onHome: widget.onHome,
      centered: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(wide ? 40 : 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: C.slate100),
              boxShadow: const [BoxShadow(color: Color.fromRGBO(9, 43, 87, .10), blurRadius: 70, offset: Offset(0, 25))],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(color: C.blue50, borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.lock_outline, size: 24, color: C.blue700),
                  ),
                  const SizedBox(height: 24),
                  Text('Iniciar sesión', style: ts(30, w8, C.navy, height: 36 / 30, letterSpacing: -.025 * 30)),
                  const SizedBox(height: 8),
                  Text('Ingresa tus datos para continuar.', style: ts(14, FontWeight.w400, C.slate500, height: 20 / 14)),
                  const SizedBox(height: 32),
                  SolvexField(
                    label: 'Usuario o identificación',
                    controller: _user,
                    hint: 'Ej. 1985412478',
                    icon: Icons.person_outline,
                    autofillHints: const [AutofillHints.username],
                    onChanged: (_) {
                      if (_error.isNotEmpty) setState(() => _error = '');
                    },
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Completa este campo.' : null,
                  ),
                  const SizedBox(height: 20),
                  SolvexField(
                    label: 'Contraseña',
                    controller: _password,
                    hint: 'Ingresa tu contraseña',
                    icon: Icons.vpn_key_outlined,
                    obscure: !_visible,
                    autofillHints: const [AutofillHints.password],
                    onChanged: (_) {
                      if (_error.isNotEmpty) setState(() => _error = '');
                    },
                    validator: (v) => (v == null || v.isEmpty) ? 'Completa este campo.' : null,
                    suffix: IconButton(
                      padding: EdgeInsets.zero,
                      splashRadius: 18,
                      tooltip: _visible ? 'Ocultar contraseña' : 'Mostrar contraseña',
                      onPressed: () => setState(() => _visible = !_visible),
                      icon: Icon(
                        _visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        size: 18,
                        color: C.slate400,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _openRecovery,
                    child: Text('¿Olvidaste tu contraseña?', style: ts(14, w7, C.blue700)),
                  ),
                  if (_error.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    ErrorBox(_error),
                  ],
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Ingresar',
                    trailingIcon: Icons.arrow_forward,
                    expand: true,
                    loading: _loading,
                    padding: const EdgeInsets.symmetric(horizontal: 18.4, vertical: 14),
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('¿Aún no tienes cuenta? ', style: ts(14, FontWeight.w400, C.slate500)),
                        GestureDetector(
                          onTap: widget.onRegister,
                          child: Text('Regístrate', style: ts(14, w7, C.blue700)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialogo "Recuperar contrasena".
class _RecoveryDialog extends StatefulWidget {
  final String initialUser;
  const _RecoveryDialog({required this.initialUser});

  @override
  State<_RecoveryDialog> createState() => _RecoveryDialogState();
}

class _RecoveryDialogState extends State<_RecoveryDialog> {
  late final TextEditingController _user = TextEditingController(text: widget.initialUser);
  final _formKey = GlobalKey<FormState>();
  String _error = '';
  String _maskedEmail = '';
  bool _loading = false;

  @override
  void dispose() {
    _user.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final email = await Api.recover(_user.text);
      if (!mounted) return;
      setState(() => _maskedEmail = email);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _maskedEmail = '';
        _error = e.message;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, .25), blurRadius: 50, offset: Offset(0, 25))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: C.blue50, borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.refresh, size: 22, color: C.blue700),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => Navigator.of(context).pop(),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.close, size: 20, color: C.slate400),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Recuperar contraseña', style: ts(24, w8, C.ink, height: 32 / 24)),
                const SizedBox(height: 8),
                Text(
                  'Ingresa tu usuario o identificación. Validaremos la cuenta antes de enviar las instrucciones.',
                  style: ts(14, FontWeight.w400, C.slate600, height: 24 / 14),
                ),
                if (_maskedEmail.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: C.emerald50, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_outline, size: 20, color: C.emerald),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: ts(14, FontWeight.w400, C.emerald800, height: 20 / 14),
                              children: [
                                const TextSpan(text: 'Cuenta validada. Enviamos las instrucciones a '),
                                TextSpan(text: _maskedEmail, style: const TextStyle(fontWeight: FontWeight.w700)),
                                const TextSpan(text: '.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Este envío es simulado en el prototipo. La recuperación real requiere el servicio de correo del backend.',
                    style: ts(12, FontWeight.w400, C.slate500, height: 20 / 12),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Volver al inicio de sesión',
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ] else ...[
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: SolvexField(
                      label: 'Usuario o identificación',
                      controller: _user,
                      hint: 'Ingresa tu identificación',
                      icon: Icons.person_outline,
                      onChanged: (_) {
                        if (_error.isNotEmpty) setState(() => _error = '');
                      },
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Completa este campo.' : null,
                    ),
                  ),
                  if (_error.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ErrorBox(_error),
                  ],
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Validar y recuperar',
                    trailingIcon: Icons.arrow_forward,
                    expand: true,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
