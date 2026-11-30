import 'package:flutter/material.dart';

import '../../api.dart';
import '../../models.dart';
import '../../theme.dart';
import 'request_detail_screen.dart';
import 'widgets.dart';

typedef _HomeData = ({List<ServiceRequest> requests, List<Service> services});

/// Inicio del cliente: saludo, resumen de solicitudes y categorias de servicio.
class HomeTab extends StatefulWidget {
  final SessionUser user;
  final void Function(int tab, {String specialty}) onGoTab;
  const HomeTab({super.key, required this.user, required this.onGoTab});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  int _nonce = 0;

  Future<_HomeData> _load() async {
    final results = await Future.wait([Api.serviceRequests(), Api.services()]);
    return (requests: results[0] as List<ServiceRequest>, services: results[1] as List<Service>);
  }

  String get _firstName {
    final parts = widget.user.name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'cliente' : parts.first;
  }

  Future<void> _openRequest(ServiceRequest r) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RequestDetailScreen(code: r.id)));
    if (mounted) setState(() => _nonce++);
  }

  @override
  Widget build(BuildContext context) {
    return AsyncBody<_HomeData>(
      key: ValueKey(_nonce),
      load: _load,
      builder: (context, data) {
        final active = data.requests.where((r) => r.isActive).length;
        final done = data.requests.where((r) => r.isDone).length;
        final recent = data.requests.take(3).toList();

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [C.navy, C.blueDeep], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hola, $_firstName', style: ts(26, w8, Colors.white, letterSpacing: -.5)),
                  const SizedBox(height: 6),
                  Text(
                    '¿Qué necesitas resolver hoy? Elige un técnico verificado y solicita tu servicio.',
                    style: ts(14, FontWeight.w400, C.blue100a80, height: 1.5),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: 'Buscar técnico',
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () => widget.onGoTab(1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _Stat(label: 'En curso', value: '$active', color: C.blue700)),
                const SizedBox(width: 12),
                Expanded(child: _Stat(label: 'Finalizadas', value: '$done', color: C.emerald600)),
                const SizedBox(width: 12),
                Expanded(child: _Stat(label: 'Total', value: '${data.requests.length}', color: C.navy)),
              ],
            ),
            const SizedBox(height: 20),
            SectionTitle(
              'Mis solicitudes recientes',
              trailing: data.requests.isEmpty
                  ? null
                  : GestureDetector(
                      onTap: () => widget.onGoTab(2),
                      child: Text('Ver todas', style: ts(13, w7, C.blue700)),
                    ),
            ),
            if (recent.isEmpty)
              const CardBox(
                child: EmptyState(
                  icon: Icons.assignment_outlined,
                  title: 'Aún no tienes solicitudes',
                  message: 'Cuando solicites un servicio podrás seguir su estado y chatear con el técnico aquí.',
                ),
              )
            else
              for (final r in recent) ...[
                CardBox(
                  onTap: () => _openRequest(r),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.service, style: ts(15, w8, C.navy)),
                            const SizedBox(height: 2),
                            Text('${r.id} · ${fmtDate(r.createdAt)}', style: ts(12.5, w5, C.slate500)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusChip(r.status),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 10),
            const SectionTitle('Servicios'),
            for (final s in data.services) ...[
              CardBox(
                onTap: () => widget.onGoTab(1, specialty: s.name),
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (s.image != null)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        child: PhotoImage(s.image!, height: 120, width: double.infinity),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name, style: ts(17, w8, C.navy)),
                          const SizedBox(height: 4),
                          Text(s.description, style: ts(13.5, FontWeight.w400, C.slate500, height: 1.45)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final item in s.items.take(4))
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(color: C.blue50, borderRadius: BorderRadius.circular(999)),
                                  child: Text(item, style: ts(11.5, w7, C.blue700)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return CardBox(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Column(
        children: [
          Text(value, style: ts(24, w8, color)),
          const SizedBox(height: 2),
          Text(label, style: ts(12, w6, C.slate500)),
        ],
      ),
    );
  }
}
