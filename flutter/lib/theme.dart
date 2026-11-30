import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta tomada de App.tsx / index.css (Tailwind v4 + colores personalizados).
class C {
  // Personalizados del diseño
  static const navy = Color(0xFF092B57);
  static const ink = Color(0xFF0A192F);
  static const blueDeep = Color(0xFF0B376D);
  static const heroBg = Color(0xFFF7FAFF);
  static const authBg = Color(0xFFF5F8FC);
  static const pageBg = Color(0xFFF8FAFC);
  static const text = Color(0xFF172033);
  static const btnBorder = Color(0xFFDCE4EE);
  static const btnOrange = Color(0xFFF97316);
  static const emerald = Color(0xFF10B981);
  static const heroShadow = Color(0xFF061C37);

  // Tailwind v4: slate
  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate400 = Color(0xFF90A1B9);
  static const slate500 = Color(0xFF62748E);
  static const slate600 = Color(0xFF45556C);
  static const slate700 = Color(0xFF314158);
  static const slate800 = Color(0xFF1D293D);

  // blue
  static const blue50 = Color(0xFFEFF6FF);
  static const blue100 = Color(0xFFDBEAFE);
  static const blue200 = Color(0xFFBEDBFF);
  static const blue500 = Color(0xFF2B7FFF);
  static const blue600 = Color(0xFF155DFC);
  static const blue700 = Color(0xFF1447E6);

  // orange
  static const orange50 = Color(0xFFFFF7ED);
  static const orange100 = Color(0xFFFFEDD4);
  static const orange300 = Color(0xFFFFB86A);
  static const orange400 = Color(0xFFFF8904);
  static const orange500 = Color(0xFFFF6900);
  static const orange600 = Color(0xFFF54A00);

  // emerald / red / amber / sky
  static const emerald50 = Color(0xFFECFDF5);
  static const emerald100 = Color(0xFFD0FAE5);
  static const emerald600 = Color(0xFF009966);
  static const emerald800 = Color(0xFF006045);
  static const red50 = Color(0xFFFEF2F2);
  static const red600 = Color(0xFFE7000B);
  static const red700 = Color(0xFFC10007);
  static const amber400 = Color(0xFFFFB900);
  static const red500 = Color(0xFFFB2C36);
  static const sky50 = Color(0xFFF0F9FF);
  static const sky700 = Color(0xFF0069A8);

  // Colores con transparencia usados en el diseno
  static const white95 = Color.fromRGBO(255, 255, 255, .95);
  static const white15 = Color.fromRGBO(255, 255, 255, .15);
  static const white10 = Color.fromRGBO(255, 255, 255, .10);
  static const white06 = Color.fromRGBO(255, 255, 255, .06);
  static const blue100a80 = Color.fromRGBO(219, 234, 254, .80);
  static const blue100a70 = Color.fromRGBO(219, 234, 254, .70);
  static const blue200a30 = Color.fromRGBO(190, 219, 255, .30);
  static const blue50a70 = Color.fromRGBO(239, 246, 255, .70);
  static const blue50a40 = Color.fromRGBO(239, 246, 255, .40);
  static const orange100a70 = Color.fromRGBO(255, 237, 212, .70);
  static const overlay = Color.fromRGBO(10, 25, 47, .65);
}

TextStyle ts(double size, FontWeight weight, Color color,
    {double? height, double letterSpacing = 0, TextDecoration? decoration}) {
  return GoogleFonts.manrope(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    decoration: decoration,
  );
}

const w5 = FontWeight.w500;
const w6 = FontWeight.w600;
const w7 = FontWeight.w700;
const w8 = FontWeight.w800;

/// Logo de Solvex (assets/solvex-logo.png).
class SolvexLogo extends StatelessWidget {
  final bool compact;
  final VoidCallback? onTap;
  const SolvexLogo({super.key, this.compact = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: compact ? 64 : 80,
        height: compact ? 48 : 56,
        child: Image.asset('assets/solvex-logo.png', fit: BoxFit.contain),
      ),
    );
  }
}

/// .primary-btn
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final double fontSize;
  final EdgeInsets padding;
  final bool expand;
  final bool loading;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.fontSize = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 18.4, vertical: 12),
    this.expand = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled || loading ? 1 : .6,
      child: Container(
        decoration: BoxDecoration(
          color: C.btnOrange,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Color.fromRGBO(249, 115, 22, .2), blurRadius: 22, offset: Offset(0, 8)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: enabled ? onPressed : null,
            child: Padding(
              padding: padding,
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  else ...[
                    Flexible(child: Text(label, textAlign: TextAlign.center, style: ts(fontSize, w8, Colors.white))),
                    if (trailingIcon != null) ...[
                      const SizedBox(width: 8),
                      Icon(trailingIcon, size: 18, color: Colors.white),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// .secondary-btn
class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final double fontSize;
  final EdgeInsets padding;
  final bool expand;

  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.fontSize = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 18.4, vertical: 12),
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: C.btnBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Text(label, style: ts(fontSize, w8, C.blueDeep))],
            ),
          ),
        ),
      ),
    );
  }
}

/// .eyebrow
class Eyebrow extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;
  const Eyebrow(this.text, {super.key, this.background = C.blue50, this.foreground = C.blue700});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13.6, vertical: 7.2),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Text(text.toUpperCase(), style: ts(11.52, w8, foreground, letterSpacing: 11.52 * .12)),
    );
  }
}

/// Caja de error roja (bg-red-50 text-red-700).
class ErrorBox extends StatelessWidget {
  final String message;
  const ErrorBox(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: C.red50, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.cancel_outlined, size: 18, color: C.red700),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: ts(14, w5, C.red700, height: 1.43))),
        ],
      ),
    );
  }
}

/// Etiqueta de campo (text-sm font-bold text-slate-700).
class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(text, style: ts(14, w7, C.slate700)));
}

BoxDecoration _fieldBox(bool focused, {bool error = false}) => BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      boxShadow: focused ? const [BoxShadow(color: C.blue100, spreadRadius: 4, blurRadius: 0)] : null,
    );

/// Campo de texto con el estilo de <Field /> del diseno web.
class SolvexField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final TextInputType keyboardType;
  final bool obscure;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final Iterable<String>? autofillHints;
  final int maxLines;

  const SolvexField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.icon,
    this.keyboardType = TextInputType.text,
    this.obscure = false,
    this.suffix,
    this.onChanged,
    this.validator,
    this.autofillHints,
    this.maxLines = 1,
  });

  @override
  State<SolvexField> createState() => _SolvexFieldState();
}

class _SolvexFieldState extends State<SolvexField> {
  final _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color));

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(widget.label),
        AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: _fieldBox(_focused),
          child: TextFormField(
            focusNode: _focus,
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            obscureText: widget.obscure,
            maxLines: widget.obscure ? 1 : widget.maxLines,
            minLines: widget.obscure ? 1 : widget.maxLines,
            onChanged: widget.onChanged,
            validator: widget.validator,
            autofillHints: widget.autofillHints,
            style: ts(14, FontWeight.w400, C.text),
            cursorColor: C.blue700,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              hintText: widget.hint,
              hintStyle: ts(14, FontWeight.w400, C.slate400),
              errorStyle: ts(12, w6, C.red600),
              contentPadding: EdgeInsets.fromLTRB(widget.icon != null ? 44 : 16, 14, widget.suffix != null ? 48 : 16, 14),
              prefixIcon: widget.icon == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: 14, right: 12),
                      child: Icon(widget.icon, size: 18, color: C.slate400),
                    ),
              prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 18),
              suffixIcon: widget.suffix,
              suffixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 18),
              enabledBorder: _border(C.slate200),
              focusedBorder: _border(C.blue500),
              errorBorder: _border(C.red600),
              focusedErrorBorder: _border(C.red600),
            ),
          ),
        ),
      ],
    );
  }
}

/// Selector (reemplaza al <select> del diseno web).
class SolvexSelect extends StatelessWidget {
  final String label;
  final String placeholder;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final String? errorText;

  const SolvexSelect({
    super.key,
    required this.label,
    required this.placeholder,
    required this.value,
    required this.options,
    required this.onChanged,
    this.errorText,
  });

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: ts(18, w8, C.navy)),
              const SizedBox(height: 8),
              for (final option in options)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option, style: ts(15, w6, C.slate700)),
                  trailing: option == value ? const Icon(Icons.check, color: C.blue700) : null,
                  onTap: () => Navigator.pop(ctx, option),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _open(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: errorText != null ? C.red600 : C.slate200),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(value.isEmpty ? placeholder : value, style: ts(14, FontWeight.w400, C.text)),
                ),
                const Icon(Icons.keyboard_arrow_down, size: 20, color: C.slate400),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(errorText!, style: ts(12, w6, C.red600))),
      ],
    );
  }
}

/// <PasswordField /> con indicador de seguridad.
class PasswordField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final bool showStrength;
  final String hint;
  final ValueChanged<String>? onChanged;
  final bool enforceMinLength;

  const PasswordField({
    super.key,
    required this.label,
    required this.controller,
    this.showStrength = false,
    this.hint = 'Mínimo 8 caracteres',
    this.onChanged,
    this.enforceMinLength = true,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  int _strength(String v) {
    final checks = [
      v.length >= 8,
      RegExp(r'[A-Z]').hasMatch(v),
      RegExp(r'\d').hasMatch(v),
      RegExp(r'[^A-Za-z0-9]').hasMatch(v),
    ];
    final count = checks.where((c) => c).length;
    return count > 4 ? 4 : count;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SolvexField(
          label: widget.label,
          controller: widget.controller,
          hint: widget.hint,
          icon: Icons.vpn_key_outlined,
          obscure: !_visible,
          onChanged: widget.onChanged,
          autofillHints: const [AutofillHints.password],
          validator: (value) {
            if (value == null || value.isEmpty) return 'Completa este campo.';
            if (widget.enforceMinLength && value.length < 8) return 'Mínimo 8 caracteres.';
            return null;
          },
          suffix: IconButton(
            padding: EdgeInsets.zero,
            splashRadius: 18,
            tooltip: _visible ? 'Ocultar contraseña' : 'Mostrar contraseña',
            onPressed: () => setState(() => _visible = !_visible),
            icon: Icon(_visible ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: C.slate400),
          ),
        ),
        if (widget.showStrength)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, _) {
              final strength = _strength(value.text);
              const labels = ['Sin contraseña', 'Débil', 'Básica', 'Buena', 'Segura'];
              const colors = [C.slate200, C.red500, C.orange500, C.amber400, C.emerald];
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        for (var level = 1; level <= 4; level++) ...[
                          Expanded(
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: level <= strength ? colors[strength] : C.slate200,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          if (level < 4) const SizedBox(width: 4),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Seguridad: ${labels[strength]}', style: ts(12, w6, C.slate500)),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

/// <AuthShell />: cabecera blanca + fondo #f5f8fc.
class AuthShell extends StatelessWidget {
  final Widget child;
  final VoidCallback onHome;
  final bool centered;
  const AuthShell({super.key, required this.child, required this.onHome, this.centered = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.authBg,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: C.slate100)),
            ),
            child: SafeArea(
              bottom: false,
              child: Container(
                height: 76,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SolvexLogo(onTap: onHome),
                    GestureDetector(
                      onTap: onHome,
                      child: Text('Volver al inicio', style: ts(14, w7, C.slate500)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: centered ? Center(child: child) : child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
