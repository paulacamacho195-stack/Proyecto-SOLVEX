import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../api.dart';
import '../../config.dart';
import '../../models.dart';
import '../../theme.dart';
import 'widgets.dart';

/// Formulario para solicitar un servicio a un tecnico (POST /api/service-requests).
class NewRequestScreen extends StatefulWidget {
  final SessionUser user;
  final Specialist specialist;
  const NewRequestScreen({super.key, required this.user, required this.specialist});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  static const _maxPhotos = 3;
  static const _maxPhotoBytes = 1500 * 1024;

  final _formKey = GlobalKey<FormState>();
  late final _description = TextEditingController();
  late final _address = TextEditingController();
  late final _phone = TextEditingController(text: widget.user.phone ?? '');
  late final _email = TextEditingController(text: widget.user.email);

  List<String> _services = const [];
  late String _service = widget.specialist.specialty;
  final List<String> _photos = [];
  bool _loading = false;
  String _error = '';
  String _serviceError = '';

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  @override
  void dispose() {
    _description.dispose();
    _address.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    try {
      final list = await Api.services();
      if (!mounted) return;
      setState(() => _services = list.map((s) => s.name).toList());
    } catch (_) {
      if (mounted) setState(() => _services = [widget.specialist.specialty]);
    }
  }

  Future<void> _pickPhotos() async {
    final remaining = _maxPhotos - _photos.length;
    if (remaining <= 0) return;
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: true, withData: true);
      if (result == null || !mounted) return;
      var skipped = 0;
      for (final file in result.files.take(remaining)) {
        final bytes = file.bytes;
        if (bytes == null) continue;
        if (bytes.length > _maxPhotoBytes) {
          skipped++;
          continue;
        }
        final ext = (file.extension ?? 'jpeg').toLowerCase();
        final mime = ext == 'png' ? 'image/png' : (ext == 'webp' ? 'image/webp' : 'image/jpeg');
        _photos.add('data:$mime;base64,${base64Encode(bytes)}');
      }
      setState(() {});
      if (skipped > 0) showSnack(context, 'Algunas fotos superan 1,5 MB y no se agregaron.');
    } catch (_) {
      if (mounted) showSnack(context, 'No pudimos abrir la galería.');
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _serviceError = _service.isEmpty ? 'Selecciona un servicio.' : '');
    if (!_formKey.currentState!.validate() || _service.isEmpty) return;

    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final created = await Api.createServiceRequest(
        technician: widget.specialist.id,
        service: _service,
        description: _description.text,
        address: _address.text,
        latitude: AppConfig.defaultLatitude,
        longitude: AppConfig.defaultLongitude,
        contactPhone: _phone.text,
        contactEmail: _email.text,
        photos: _photos,
      );
      if (!mounted) return;
      showSnack(context, 'Solicitud ${created.id} enviada al técnico.');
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
    final s = widget.specialist;
    return Scaffold(
      backgroundColor: C.authBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: C.navy),
        title: Text('Solicitar servicio', style: ts(17, w8, C.navy)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          children: [
            CardBox(
              child: Row(
                children: [
                  Avatar(s.initials),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name, style: ts(15, w8, C.navy)),
                        Text('${s.specialty} · ${s.id}', style: ts(12.5, w6, C.slate500)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SolvexSelect(
              label: 'Servicio',
              placeholder: 'Selecciona un servicio',
              value: _service,
              options: _services.isEmpty ? [s.specialty] : _services,
              errorText: _serviceError.isEmpty ? null : _serviceError,
              onChanged: (v) => setState(() {
                _service = v;
                _serviceError = '';
              }),
            ),
            const SizedBox(height: 16),
            SolvexField(
              label: 'Describe el problema',
              controller: _description,
              hint: 'Ej. Se fue la luz en la cocina y huele a quemado',
              maxLines: 4,
              keyboardType: TextInputType.multiline,
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return 'Completa este campo.';
                if (t.length < 10) return 'Cuéntanos un poco más (mínimo 10 caracteres).';
                return null;
              },
            ),
            const SizedBox(height: 16),
            SolvexField(
              label: 'Dirección del servicio',
              controller: _address,
              hint: 'Calle 70 sur # 18-25, Ciudad Bolívar',
              icon: Icons.place_outlined,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Completa este campo.' : null,
            ),
            const SizedBox(height: 16),
            SolvexField(
              label: 'Teléfono de contacto',
              controller: _phone,
              hint: '300 000 0000',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            SolvexField(
              label: 'Correo de contacto',
              controller: _email,
              hint: 'tucorreo@ejemplo.com',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return null;
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t) ? null : 'Escribe un correo válido.';
              },
            ),
            const SizedBox(height: 16),
            const FieldLabel('Fotos (opcional)'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < _photos.length; i++)
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: PhotoImage(_photos[i], width: 84, height: 84),
                      ),
                      Positioned(
                        right: -6,
                        top: -6,
                        child: GestureDetector(
                          onTap: () => setState(() => _photos.removeAt(i)),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(color: C.red600, shape: BoxShape.circle),
                            child: const Icon(Icons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (_photos.length < _maxPhotos)
                  GestureDetector(
                    onTap: _pickPhotos,
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: C.btnBorder),
                      ),
                      child: const Icon(Icons.add_photo_alternate_outlined, color: C.slate400),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Hasta $_maxPhotos fotos de máximo 1,5 MB.', style: ts(12, w5, C.slate400)),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 16),
              ErrorBox(_error),
            ],
            const SizedBox(height: 24),
            PrimaryButton(label: 'Enviar solicitud', expand: true, loading: _loading, onPressed: _submit),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
