import 'package:flutter/material.dart';

import '../../api.dart';
import '../../theme.dart';
import 'widgets.dart';

/// Datos de la cuenta y cierre de sesion.
class ProfileTab extends StatelessWidget {
  final SessionUser user;
  final VoidCallback onLogout;
  const ProfileTab({super.key, required this.user, required this.onLogout});

  String get _initials {
    final parts = user.name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).take(2);
    final text = parts.map((p) => p[0].toUpperCase()).join();
    return text.isEmpty ? '?' : text;
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: C.overlay,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('¿Cerrar sesión?', style: ts(18, w8, C.navy)),
        content: Text('Tendrás que iniciar sesión de nuevo para ver tus solicitudes.', style: ts(14, FontWeight.w400, C.slate600, height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Volver', style: ts(14, w7, C.slate500))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Cerrar sesión', style: ts(14, w8, C.red600))),
        ],
      ),
    );
    if (ok == true) onLogout();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CardBox(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Avatar(_initials, size: 72),
              const SizedBox(height: 14),
              Text(user.name, textAlign: TextAlign.center, style: ts(20, w8, C.navy)),
              const SizedBox(height: 4),
              Text(user.code, style: ts(13, w6, C.slate500)),
              const SizedBox(height: 18),
              const Divider(color: C.slate100, height: 1),
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    InfoRow(Icons.badge_outlined, 'Usuario: ${user.login}'),
                    InfoRow(Icons.mail_outline, user.email),
                    InfoRow(Icons.phone_outlined, user.phone ?? ''),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SecondaryButton(label: 'Cerrar sesión', expand: true, onPressed: () => _confirmLogout(context)),
      ],
    );
  }
}
