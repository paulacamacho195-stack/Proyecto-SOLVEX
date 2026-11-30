import 'package:flutter/material.dart';

import '../../api.dart';
import '../../models.dart';
import '../../theme.dart';
import 'new_request_screen.dart';
import 'widgets.dart';

/// Catalogo de especialistas con filtro por especialidad.
class SpecialistsTab extends StatefulWidget {
  final SessionUser user;
  final String initialSpecialty;
  final void Function(ServiceRequest request) onRequestCreated;
  const SpecialistsTab({
    super.key,
    required this.user,
    required this.initialSpecialty,
    required this.onRequestCreated,
  });

  @override
  State<SpecialistsTab> createState() => _SpecialistsTabState();
}

class _SpecialistsTabState extends State<SpecialistsTab> {
  late String _filter = widget.initialSpecialty;
  List<String> _specialties = const ['Todas', 'Electricidad', 'Gas', 'Cerrajería'];

  @override
  void initState() {
    super.initState();
    _loadSpecialties();
  }

  Future<void> _loadSpecialties() async {
    try {
      final services = await Api.services();
      if (!mounted || services.isEmpty) return;
      setState(() => _specialties = ['Todas', ...services.map((s) => s.name)]);
    } catch (_) {
      // se mantienen las especialidades por defecto
    }
  }

  Future<void> _open(Specialist s) async {
    final created = await Navigator.of(context).push<ServiceRequest>(
      MaterialPageRoute(builder: (_) => SpecialistDetailScreen(user: widget.user, specialist: s)),
    );
    if (created != null && mounted) widget.onRequestCreated(created);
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
              Text('Técnicos verificados', style: ts(22, w8, C.navy, letterSpacing: -.4)),
              const SizedBox(height: 12),
              FilterChips(options: _specialties, selected: _filter, onSelected: (v) => setState(() => _filter = v)),
            ],
          ),
        ),
        Expanded(
          child: AsyncBody<List<Specialist>>(
            key: ValueKey(_filter),
            load: () => Api.specialists(specialty: _filter),
            builder: (context, list) {
              if (list.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Sin técnicos en esta categoría',
                      message: 'Prueba con otra especialidad.',
                    ),
                  ],
                );
              }
              return ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _SpecialistCard(specialist: list[i], onTap: () => _open(list[i])),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SpecialistCard extends StatelessWidget {
  final Specialist specialist;
  final VoidCallback onTap;
  const _SpecialistCard({required this.specialist, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = specialist;
    return CardBox(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Avatar(s.initials),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(s.name, style: ts(15.5, w8, C.navy))),
                    StatusChip(s.status),
                  ],
                ),
                const SizedBox(height: 2),
                Text(s.specialty, style: ts(13, w7, C.blue700)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    StarRating(s.rating, size: 15),
                    const SizedBox(width: 6),
                    Text('${s.rating.toStringAsFixed(1)} (${s.reviews})', style: ts(12.5, w6, C.slate500)),
                  ],
                ),
                if (s.coverage.isNotEmpty) InfoRow(Icons.place_outlined, s.coverage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Perfil del tecnico + resenas + boton para solicitar servicio.
class SpecialistDetailScreen extends StatelessWidget {
  final SessionUser user;
  final Specialist specialist;
  const SpecialistDetailScreen({super.key, required this.user, required this.specialist});

  Future<void> _request(BuildContext context) async {
    final created = await Navigator.of(context).push<ServiceRequest>(
      MaterialPageRoute(builder: (_) => NewRequestScreen(user: user, specialist: specialist)),
    );
    if (created != null && context.mounted) Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final s = specialist;
    return Scaffold(
      backgroundColor: C.authBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: C.navy),
        title: Text('Perfil del técnico', style: ts(17, w8, C.navy)),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: PrimaryButton(
            label: s.status == 'Ocupado' ? 'Solicitar de todos modos' : 'Solicitar servicio',
            expand: true,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: () => _request(context),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Avatar(s.initials, size: 60),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name, style: ts(19, w8, C.navy)),
                          const SizedBox(height: 2),
                          Text(s.specialty, style: ts(13.5, w7, C.blue700)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              StarRating(s.rating),
                              const SizedBox(width: 6),
                              Text('${s.rating.toStringAsFixed(1)} · ${s.reviews} reseñas', style: ts(12.5, w6, C.slate500)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                StatusChip(s.status),
                if (s.description.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(s.description, style: ts(14, FontWeight.w400, C.slate600, height: 1.55)),
                ],
                const SizedBox(height: 6),
                InfoRow(Icons.place_outlined, s.coverage),
                InfoRow(Icons.phone_outlined, s.phone),
                InfoRow(Icons.mail_outline, s.email),
              ],
            ),
          ),
          if (s.tools.isNotEmpty) ...[
            const SectionTitle('Herramientas'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in s.tools)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: C.slate200),
                    ),
                    child: Text(t, style: ts(12.5, w6, C.slate700)),
                  ),
              ],
            ),
          ],
          if (s.photos.isNotEmpty) ...[
            const SectionTitle('Trabajos realizados'),
            SizedBox(
              height: 130,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: s.photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: PhotoImage(s.photos[i], width: 180, height: 130),
                ),
              ),
            ),
          ],
          const SectionTitle('Reseñas de clientes'),
          _ReviewsList(technician: s.id),
        ],
      ),
    );
  }
}

class _ReviewsList extends StatefulWidget {
  final String technician;
  const _ReviewsList({required this.technician});

  @override
  State<_ReviewsList> createState() => _ReviewsListState();
}

class _ReviewsListState extends State<_ReviewsList> {
  late Future<List<Review>> _future = Api.reviews(technician: widget.technician);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Review>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator(color: C.btnOrange)),
          );
        }
        if (snap.hasError) {
          return LoadError(
            message: snap.error is ApiException ? (snap.error as ApiException).message : 'No pudimos cargar las reseñas.',
            onRetry: () => setState(() => _future = Api.reviews(technician: widget.technician)),
          );
        }
        final reviews = snap.data ?? const <Review>[];
        if (reviews.isEmpty) {
          return const CardBox(
            child: EmptyState(
              icon: Icons.rate_review_outlined,
              title: 'Aún no hay reseñas',
              message: 'Sé el primero en calificar a este técnico al finalizar un servicio.',
            ),
          );
        }
        return Column(
          children: [
            for (final r in reviews.take(10)) ...[
              CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Avatar(r.initials.isEmpty ? '?' : r.initials, size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.name, style: ts(14, w8, C.navy)),
                              Text(fmtDate(r.date), style: ts(11.5, w5, C.slate400)),
                            ],
                          ),
                        ),
                        StarRating(r.rating.toDouble(), size: 14),
                      ],
                    ),
                    if (r.title.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(r.title, style: ts(14, w7, C.slate800)),
                    ],
                    const SizedBox(height: 6),
                    Text(r.text, style: ts(13.5, FontWeight.w400, C.slate600, height: 1.5)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}
