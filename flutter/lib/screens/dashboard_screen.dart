import 'package:flutter/material.dart';

import '../api.dart';
import '../theme.dart';

/// Pantalla provisional tras iniciar sesion.
/// Los paneles de cliente, tecnico y gerente se construyen en las siguientes fases.
class DashboardScreen extends StatelessWidget {
  final SessionUser user;
  final VoidCallback onLogout;
  const DashboardScreen({super.key, required this.user, required this.onLogout});

  String get _roleLabel => user.role[0].toUpperCase() + user.role.substring(1);

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      onHome: onLogout,
      centered: true,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: C.slate100),
              boxShadow: const [BoxShadow(color: Color.fromRGBO(9, 43, 87, .10), blurRadius: 70, offset: Offset(0, 25))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow('Sesión iniciada · $_roleLabel'),
                const SizedBox(height: 20),
                Text('Hola, ${user.name}', style: ts(28, w8, C.navy, height: 1.2, letterSpacing: -.025 * 28)),
                const SizedBox(height: 8),
                Text(
                  'Tu cuenta ${user.code} está guardada en la base de datos. El panel de ${user.role} se construye en la siguiente fase.',
                  style: ts(14, FontWeight.w400, C.slate500, height: 22 / 14),
                ),
                const SizedBox(height: 28),
                SecondaryButton(label: 'Cerrar sesión', expand: true, onPressed: onLogout),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
