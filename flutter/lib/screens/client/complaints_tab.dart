import 'package:flutter/material.dart';

import '../../api.dart';
import '../../models.dart';
import '../../theme.dart';
import 'widgets.dart';

/// PQR (peticiones, quejas, reclamos y sugerencias): "Mis radicados" + nuevo radicado.
class ComplaintsTab extends StatefulWidget {
  const ComplaintsTab({super.key});

  @override
  State<ComplaintsTab> createState() => _ComplaintsTabState();
}

class _ComplaintsTabState extends State<ComplaintsTab> {
  int _nonce = 0;

  Future<void> _new() async {
    final created = await showModalBottomSheet<Complaint>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const _ComplaintForm(),
    );
    if (created != null && mounted) {
      showSnack(context, 'Radicado ${created.id} creado.');
      setState(() => _nonce++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Expanded(child: Text('Mis radicados', style: ts(22, w8, C.navy, letterSpacing: -.4))),
              PrimaryButton(
                label: 'Nueva PQR',
                fontSize: 13,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                onPressed: _new,
              ),
            ],
          ),
        ),
        Expanded(
          child: AsyncBody<List<Complaint>>(
            key: ValueKey(_nonce),
            load: Api.complaints,
            builder: (context, list) {
              if (list.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    EmptyState(
                      icon: Icons.support_agent_outlined,
                      title: 'Sin radicados',
                      message: 'Si tuviste un problema o una sugerencia, crea una PQR y la revisaremos.',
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
                  final c = list[i];
                  return CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(c.type, style: ts(12, w8, C.blue700, letterSpacing: .6))),
                            StatusChip(c.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(c.subject, style: ts(15, w8, C.navy, height: 1.35)),
                        const SizedBox(height: 4),
                        Text(
                          '${c.id} · ${fmtDate(c.date)}${c.order != null ? ' · Solicitud ${c.order}' : ''}',
                          style: ts(12.5, w5, C.slate500),
                        ),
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

class _ComplaintForm extends StatefulWidget {
  const _ComplaintForm();

  @override
  State<_ComplaintForm> createState() => _ComplaintFormState();
}

class _ComplaintFormState extends State<_ComplaintForm> {
  static const _types = ['Petición', 'Queja', 'Reclamo', 'Sugerencia'];

  final _formKey = GlobalKey<FormState>();
  final _order = TextEditingController();
  final _subject = TextEditingController();
  final _details = TextEditingController();
  String _type = 'Queja';
  bool _loading = false;
  String _error = '';

  @override
  void dispose() {
    _order.dispose();
    _subject.dispose();
    _details.dispose();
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
      final created = await Api.createComplaint(
        type: _type,
        subject: _subject.text,
        details: _details.text,
        order: _order.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Nueva PQR', style: ts(22, w8, C.navy, letterSpacing: -.4)),
                const SizedBox(height: 4),
                Text('Cuéntanos qué pasó y te responderemos pronto.', style: ts(13.5, FontWeight.w400, C.slate500)),
                const SizedBox(height: 18),
                SolvexSelect(
                  label: 'Tipo',
                  placeholder: 'Selecciona un tipo',
                  value: _type,
                  options: _types,
                  onChanged: (v) => setState(() => _type = v),
                ),
                const SizedBox(height: 14),
                SolvexField(
                  label: 'Número de solicitud (opcional)',
                  controller: _order,
                  hint: 'SVX-2026-0152',
                  icon: Icons.tag,
                ),
                const SizedBox(height: 14),
                SolvexField(
                  label: 'Asunto',
                  controller: _subject,
                  hint: 'Resume el motivo',
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Completa este campo.' : null,
                ),
                const SizedBox(height: 14),
                SolvexField(
                  label: 'Detalles',
                  controller: _details,
                  hint: 'Describe lo ocurrido con el mayor detalle posible',
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Completa este campo.' : null,
                ),
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ErrorBox(_error),
                ],
                const SizedBox(height: 20),
                PrimaryButton(label: 'Radicar', expand: true, loading: _loading, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
