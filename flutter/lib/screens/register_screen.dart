import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../api.dart';
import '../theme.dart';

class RegisterScreen extends StatefulWidget {
  final String initialRole; // 'cliente' | 'técnico'
  final VoidCallback onHome;
  final VoidCallback onLogin;
  const RegisterScreen({super.key, required this.initialRole, required this.onHome, required this.onLogin});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  late String _role = widget.initialRole;
  String _specialty = '';
  String _specialtyError = '';
  bool _accepted = false;
  bool _acceptedError = false;
  List<PlatformFile> _files = [];
  String _fileError = '';
  String _passwordError = '';
  bool _success = false;
  bool _loading = false;
  String _assignedUser = '';
  String _registeredPassword = '';
  String _registeredEmail = '';

  bool get _needsDocs => _role == 'técnico';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      allowMultiple: true,
    );
    if (result == null) return;
    final invalid = result.files.any((f) => !f.name.toLowerCase().endsWith('.pdf'));
    setState(() {
      if (invalid) {
        _files = [];
        _fileError = 'Solo aceptamos archivos en formato PDF.';
      } else {
        _files = result.files;
        _fileError = '';
      }
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState!.validate();
    var ok = formOk;

    if (_needsDocs && _specialty.isEmpty) {
      setState(() => _specialtyError = 'Selecciona una categoría.');
      ok = false;
    }
    if (_needsDocs && _files.isEmpty && _fileError.isEmpty) {
      setState(() => _fileError = 'Adjunta al menos un archivo PDF.');
      ok = false;
    }
    if (!_accepted) {
      setState(() => _acceptedError = true);
      ok = false;
    }
    if (!ok) return;

    if (_password.text != _confirm.text) {
      setState(() => _passwordError = 'Las contraseñas no coinciden.');
      return;
    }
    if (_fileError.isNotEmpty) return;

    setState(() {
      _passwordError = '';
      _loading = true;
    });
    try {
      // Guarda la cuenta en la base de datos (MySQL) y recibe el usuario asignado
      final user = await Api.register(
        role: _role,
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        password: _password.text,
        specialty: _needsDocs ? _specialty : null,
      );
      if (!mounted) return;
      setState(() {
        _assignedUser = user;
        _registeredPassword = _password.text;
        _registeredEmail = _email.text.trim();
        _success = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _passwordError = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _switchRole(String role) {
    setState(() {
      _role = role;
      _success = false;
      _fileError = '';
      _specialtyError = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 640;
    return AuthShell(
      onHome: widget.onHome,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 896),
            child: Column(
              children: [
                const Eyebrow('Únete a Solvex'),
                const SizedBox(height: 16),
                Text('Crea tu cuenta', style: ts(36, w8, C.navy, height: 40 / 36, letterSpacing: -.04 * 36)),
                const SizedBox(height: 12),
                Text(
                  'Selecciona el tipo de perfil que deseas registrar.',
                  textAlign: TextAlign.center,
                  style: ts(16, FontWeight.w400, C.slate500, height: 24 / 16),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(wide ? 36 : 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: C.slate100),
                    boxShadow: const [
                      BoxShadow(color: Color.fromRGBO(9, 43, 87, .08), blurRadius: 65, offset: Offset(0, 20)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _roleTabs(),
                      if (_success) _successView() else _form(wide),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleTabs() {
    Widget tab(String role) {
      final active = _role == role;
      return Expanded(
        child: GestureDetector(
          onTap: () => _switchRole(role),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: active ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: active
                  ? const [BoxShadow(color: Color.fromRGBO(0, 0, 0, .05), blurRadius: 2, offset: Offset(0, 1))]
                  : null,
            ),
            child: Text(
              role[0].toUpperCase() + role.substring(1),
              textAlign: TextAlign.center,
              style: ts(14, w7, active ? C.blue700 : C.slate500),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: C.slate100, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [tab('cliente'), const SizedBox(width: 8), tab('técnico')]),
    );
  }

  // ---------------------------------------------------------------- éxito
  Widget _successView() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: C.emerald100, shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_outline, size: 32, color: C.emerald600),
          ),
          const SizedBox(height: 20),
          Text('Registro recibido', style: ts(24, w8, C.navy, height: 32 / 24)),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Text(
              _needsDocs
                  ? 'Recibimos tus documentos y creamos tu acceso de Técnico. Te notificaremos por correo cuando finalice la validación.'
                  : 'Tu cuenta de Cliente fue creada correctamente. Ya puedes iniciar sesión.',
              textAlign: TextAlign.center,
              style: ts(16, FontWeight.w400, C.slate500, height: 24 / 16),
            ),
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: C.blue50a70,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: C.blue100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(Icons.send_outlined, size: 20, color: C.blue700),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Credenciales enviadas al correo', style: ts(14, w8, C.ink)),
                            const SizedBox(height: 4),
                            Text.rich(
                              TextSpan(
                                style: ts(12, FontWeight.w400, C.slate600, height: 20 / 12),
                                children: [
                                  const TextSpan(text: 'Enviamos tus datos de acceso a '),
                                  TextSpan(text: _registeredEmail, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  const TextSpan(text: '. Guárdalos también desde aquí:'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, .05), blurRadius: 2, offset: Offset(0, 1))],
                    ),
                    child: Column(
                      children: [
                        _credentialRow('Usuario asignado', _assignedUser),
                        const SizedBox(height: 12),
                        _credentialRow('Contraseña', _registeredPassword),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'El correo es simulado en este prototipo. Estas credenciales son válidas durante la sesión actual.',
                    style: ts(12, FontWeight.w400, C.slate500, height: 20 / 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          PrimaryButton(label: 'Iniciar sesión con mis credenciales', onPressed: widget.onLogin),
        ],
      ),
    );
  }

  Widget _credentialRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: ts(14, w6, C.slate500)),
        const SizedBox(width: 16),
        Flexible(child: Text(value, textAlign: TextAlign.right, style: ts(14, w8, C.ink))),
      ],
    );
  }

  // ------------------------------------------------------------ formulario
  Widget _form(bool wide) {
    final fields = <Widget>[
      SolvexField(
        label: 'Nombre completo',
        controller: _name,
        hint: 'Nombre y apellido',
        icon: Icons.account_circle_outlined,
        autofillHints: const [AutofillHints.name],
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Completa este campo.' : null,
      ),
      SolvexField(
        label: 'Correo electrónico',
        controller: _email,
        hint: 'nombre@correo.com',
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        validator: (v) {
          final value = v?.trim() ?? '';
          if (value.isEmpty) return 'Completa este campo.';
          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) return 'Escribe un correo electrónico válido.';
          return null;
        },
      ),
      SolvexField(
        label: 'Teléfono',
        controller: _phone,
        hint: 'Número de contacto',
        icon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Completa este campo.' : null,
      ),
      if (_needsDocs)
        SolvexSelect(
          label: 'Especialidad',
          placeholder: 'Selecciona una categoría',
          value: _specialty,
          options: const ['Electricidad', 'Gas', 'Cerrajería'],
          errorText: _specialtyError.isEmpty ? null : _specialtyError,
          onChanged: (v) => setState(() {
            _specialty = v;
            _specialtyError = '';
          }),
        ),
      PasswordField(
        label: 'Crear contraseña',
        controller: _password,
        showStrength: true,
        onChanged: (_) => setState(() {}),
      ),
      PasswordField(
        label: 'Confirmar contraseña',
        controller: _confirm,
        onChanged: (_) => setState(() {}),
      ),
    ];

    final matches = _password.text == _confirm.text;

    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.only(top: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              Wrap(
                spacing: 20,
                runSpacing: 20,
                children: [
                  for (final f in fields)
                    SizedBox(width: (MediaQuery.of(context).size.width.clamp(0, 896) - 40 - 72 - 20) / 2, child: f),
                ],
              )
            else
              Column(
                children: [
                  for (var i = 0; i < fields.length; i++) ...[
                    fields[i],
                    if (i < fields.length - 1) const SizedBox(height: 20),
                  ],
                ],
              ),
            if (_confirm.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Icon(matches ? Icons.check_circle_outline : Icons.cancel_outlined,
                        size: 16, color: matches ? C.emerald : C.red600),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        matches ? 'Las contraseñas coinciden.' : 'Las contraseñas aún no coinciden.',
                        style: ts(14, w6, matches ? C.emerald : C.red600),
                      ),
                    ),
                  ],
                ),
              ),
            if (_passwordError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.cancel_outlined, size: 16, color: C.red600),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_passwordError, style: ts(14, w6, C.red600, height: 1.4))),
                  ],
                ),
              ),
            if (_needsDocs) _docsSection(),
            if (_needsDocs) _membershipBox(),
            const SizedBox(height: 24),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() {
                _accepted = !_accepted;
                if (_accepted) _acceptedError = false;
              }),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: Checkbox(
                        value: _accepted,
                        activeColor: C.blue700,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        side: BorderSide(color: _acceptedError ? C.red600 : C.slate400, width: 1.5),
                        onChanged: (v) => setState(() {
                          _accepted = v ?? false;
                          if (_accepted) _acceptedError = false;
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Acepto los términos, el tratamiento de datos y la validación de identidad.',
                      style: ts(14, FontWeight.w400, C.slate500, height: 20 / 14),
                    ),
                  ),
                ],
              ),
            ),
            if (_acceptedError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 30),
                child: Text('Marca esta casilla para continuar.', style: ts(12, w6, C.red600)),
              ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Crear mi cuenta',
              trailingIcon: Icons.arrow_forward,
              expand: true,
              loading: _loading,
              padding: const EdgeInsets.symmetric(horizontal: 18.4, vertical: 14),
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _docsSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text('Documentos de validación', style: ts(14, w7, C.slate700))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: C.orange50, borderRadius: BorderRadius.circular(999)),
                child: Text('Solo PDF', style: ts(12, w7, C.orange600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _pickFiles,
            child: CustomPaint(
              painter: _DashedBorderPainter(color: C.blue200, radius: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                decoration: BoxDecoration(color: C.blue50a40, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_upload_outlined, size: 28, color: C.blue600),
                    const SizedBox(height: 12),
                    Text(
                      'Adjunta certificados, antecedentes y hoja de vida',
                      textAlign: TextAlign.center,
                      style: ts(14, w7, C.navy),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _files.isEmpty
                          ? 'Puedes seleccionar varios archivos PDF'
                          : '${_files.length} archivo(s): ${_files.map((f) => f.name).join(', ')}',
                      textAlign: TextAlign.center,
                      style: ts(12, FontWeight.w400, C.slate500, height: 16 / 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_fileError.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.cancel_outlined, size: 16, color: C.red600),
                  const SizedBox(width: 8),
                  Flexible(child: Text(_fileError, style: ts(14, w6, C.red600))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _membershipBox() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: C.orange50, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                const Icon(Icons.auto_awesome_outlined, size: 24, color: C.orange500),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Membresía profesional', style: ts(14, w7, C.slate800)),
                      Text('Pago posterior a la aprobación', style: ts(12, FontWeight.w400, C.slate500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text.rich(
            TextSpan(
              style: ts(16, w8, C.orange600),
              children: [
                const TextSpan(text: '\$20.000 '),
                TextSpan(text: 'COP/mes', style: ts(12, w6, C.orange600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Borde punteado (border-2 border-dashed) del area de carga de PDF.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
