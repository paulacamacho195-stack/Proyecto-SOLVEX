import 'package:flutter/material.dart';

import '../../api.dart';
import '../../models.dart';
import '../../theme.dart';
import 'request_detail_screen.dart';
import 'widgets.dart';

/// Lista de solicitudes del cliente con filtros por estado.
class RequestsTab extends StatefulWidget {
  final SessionUser user;
  const RequestsTab({super.key, required this.user});

  @override
  State<RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends State<RequestsTab> {
  static const _filters = ['Todas', 'Activas', 'Finalizadas', 'Canceladas'];
  String _filter = 'Todas';
  int _nonce = 0;

  bool _matches(ServiceRequest r) {
    switch (_filter) {
      case 'Activas':
        return r.isActive;
      case 'Finalizadas':
        return r.isDone;
      case 'Canceladas':
        return r.isCancelled;
      default:
        return true;
    }
  }

  Future<void> _open(ServiceRequest r) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RequestDetailScreen(code: r.id)));
    if (mounted) setState(() => _nonce++);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mis solicitudes', style: ts(22, w8, C.navy, letterSpacing: -.4)),
              const SizedBox(height: 12),
              FilterChips(options: _filters, selected: _filter, onSelected: (v) => setState(() => _filter = v)),
            ],
          ),
        ),
        Expanded(
          child: AsyncBody<List<ServiceRequest>>(
            key: ValueKey(_nonce),
            load: Api.serviceRequests,
            builder: (context, all) {
              final list = all.where(_matches).toList();
              if (list.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    EmptyState(
                      icon: Icons.assignment_outlined,
                      title: all.isEmpty ? 'Aún no tienes solicitudes' : 'Nada en esta categoría',
                      message: all.isEmpty
                          ? 'Ve a la pestaña Técnicos, elige uno y solicita tu primer servicio.'
                          : 'Cambia el filtro para ver otras solicitudes.',
                    ),
                  ],
                );
              }
              return ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final r = list[i];
                  return CardBox(
                    onTap: () => _open(r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(r.service, style: ts(16, w8, C.navy))),
                            StatusChip(r.status),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${r.id} · ${fmtDateTime(r.createdAt)}', style: ts(12.5, w5, C.slate500)),
                        const SizedBox(height: 10),
                        Text(
                          r.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: ts(13.5, FontWeight.w400, C.slate600, height: 1.45),
                        ),
                        if (r.technicianName != null) InfoRow(Icons.engineering_outlined, r.technicianName!),
                        if (r.messages.isNotEmpty) InfoRow(Icons.chat_bubble_outline, '${r.messages.length} mensajes'),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
