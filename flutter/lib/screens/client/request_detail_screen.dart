import 'dart:async';

import 'package:flutter/material.dart';

import '../../api.dart';
import '../../models.dart';
import '../../theme.dart';
import 'widgets.dart';

/// Detalle de una solicitud: informacion, acciones del cliente, chat y calificacion.
class RequestDetailScreen extends StatefulWidget {
  final String code;
  const RequestDetailScreen({super.key, required this.code});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  ServiceRequest? _req;
  String? _error;
  bool _busy = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _load();
    // Actualiza el chat y el estado cada 8 s mientras la solicitud siga abierta.
    _poll = Timer.periodic(const Duration(seconds: 8), (_) {
      final r = _req;
      if (r != null && r.isActive && !_busy) _load(silent: true);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    try {
      final r = await Api.serviceRequest(widget.code);
      if (!mounted) return;
      setState(() {
        _req = r;
        _error = null;
      });
    } catch (e) {
      if (!mounted || silent) return;
      setState(() => _error = e is ApiException ? e.message : 'No pudimos cargar la solicitud.');
    }
  }

  /// Ejecuta una accion contra la API y reemplaza la solicitud con la respuesta.
  Future<bool> _run(Future<ServiceRequest> Function() action) async {
    setState(() => _busy = true);
    try {
      final r = await action();
      if (!mounted) return true;
      setState(() => _req = r);
      return true;
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm(String title, String message, String yes) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: C.overlay,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: ts(18, w8, C.navy)),
        content: Text(message, style: ts(14, FontWeight.w400, C.slate600, height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Volver', style: ts(14, w7, C.slate500))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(yes, style: ts(14, w8, C.red600))),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _cancel() async {
    final r = _req!;
    if (!await _confirm('¿Cancelar solicitud?', 'La solicitud ${r.id} quedará cancelada y el técnico será notificado.', 'Sí, cancelar')) return;
    if (await _run(() => Api.updateRequestStatus(r.id, ServiceRequest.statusCancelled)) && mounted) {
      showSnack(context, 'Solicitud cancelada.');
    }
  }

  Future<void> _acceptQuote() async {
    final r = _req!;
    if (await _run(() => Api.updateRequestStatus(r.id, ServiceRequest.statusAccepted)) && mounted) {
      showSnack(context, 'Servicio confirmado.');
    }
  }

  Future<void> _sendMessage(String text) => _run(() => Api.sendMessage(_req!.id, text));

  Future<void> _sendFeedback(int rating, String comment) async {
    final r = _req!;
    final ok = await _run(() => Api.sendFeedback(r.id, comment));
    if (!ok) return;
    try {
      await Api.createReview(
        rating: rating,
        comment: comment,
        technician: r.technicianId,
        serviceRequest: r.id,
      );
      if (mounted) showSnack(context, '¡Gracias por tu calificación!');
    } on ApiException catch (e) {
      if (mounted) showSnack(context, 'Opinión guardada, pero la calificación falló: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _req;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: C.authBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          iconTheme: const IconThemeData(color: C.navy),
          title: Text(widget.code, style: ts(16, w8, C.navy)),
          bottom: r == null
              ? null
              : TabBar(
                  labelColor: C.blue700,
                  unselectedLabelColor: C.slate500,
                  indicatorColor: C.btnOrange,
                  labelStyle: ts(14, w8, C.blue700),
                  unselectedLabelStyle: ts(14, w7, C.slate500),
                  tabs: [
                    const Tab(text: 'Detalle'),
                    Tab(text: r.messages.isEmpty ? 'Chat' : 'Chat (${r.messages.length})'),
                  ],
                ),
        ),
        body: r == null
            ? (_error != null
                ? LoadError(message: _error!, onRetry: () {
                    setState(() => _error = null);
                    _load();
                  })
                : const Center(child: CircularProgressIndicator(color: C.btnOrange)))
            : TabBarView(
                children: [
                  _DetailTab(
                    request: r,
                    busy: _busy,
                    onRefresh: _load,
                    onCancel: _cancel,
                    onAccept: _acceptQuote,
                    onFeedback: _sendFeedback,
                  ),
                  _ChatTab(request: r, busy: _busy, onSend: _sendMessage),
                ],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pestana "Detalle"
// ---------------------------------------------------------------------------

class _DetailTab extends StatelessWidget {
  final ServiceRequest request;
  final bool busy;
  final Future<void> Function() onRefresh;
  final VoidCallback onCancel;
  final VoidCallback onAccept;
  final Future<void> Function(int rating, String comment) onFeedback;

  const _DetailTab({
    required this.request,
    required this.busy,
    required this.onRefresh,
    required this.onCancel,
    required this.onAccept,
    required this.onFeedback,
  });

  @override
  Widget build(BuildContext context) {
    final r = request;
    return RefreshIndicator(
      color: C.btnOrange,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(r.service, style: ts(20, w8, C.navy))),
                    StatusChip(r.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Creada el ${fmtDateTime(r.createdAt)}', style: ts(12.5, w5, C.slate500)),
                const SizedBox(height: 14),
                Text(r.description, style: ts(14, FontWeight.w400, C.slate700, height: 1.55)),
                const SizedBox(height: 6),
                InfoRow(Icons.place_outlined, r.address),
                InfoRow(Icons.phone_outlined, r.contactPhone),
                InfoRow(Icons.mail_outline, r.contactEmail),
                if (r.technicianName != null) InfoRow(Icons.engineering_outlined, 'Técnico: ${r.technicianName}'),
              ],
            ),
          ),
          if (r.photos.isNotEmpty) ...[
            const SectionTitle('Fotos'),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: r.photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                      backgroundColor: Colors.black,
                      insetPadding: const EdgeInsets.all(12),
                      child: InteractiveViewer(child: PhotoImage(r.photos[i], fit: BoxFit.contain)),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: PhotoImage(r.photos[i], width: 110, height: 110),
                  ),
                ),
              ),
            ),
          ],
          if (r.canConfirm || r.canCancel) ...[
            const SectionTitle('Acciones'),
            if (r.canConfirm) ...[
              PrimaryButton(label: 'Confirmar servicio', expand: true, loading: busy, onPressed: onAccept),
              const SizedBox(height: 10),
            ],
            if (r.canCancel)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color.fromRGBO(231, 0, 11, .35)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: busy ? null : onCancel,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: Text('Cancelar solicitud', style: ts(14, w8, C.red600))),
                    ),
                  ),
                ),
              ),
          ],
          if (r.isDone) ...[
            const SectionTitle('Tu opinión'),
            if (r.feedback != null)
              CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, size: 18, color: C.emerald600),
                        const SizedBox(width: 8),
                        Text('Opinión enviada', style: ts(13.5, w8, C.emerald800)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(r.feedback!, style: ts(14, FontWeight.w400, C.slate600, height: 1.5)),
                  ],
                ),
              )
            else
              _FeedbackForm(onSubmit: onFeedback),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _FeedbackForm extends StatefulWidget {
  final Future<void> Function(int rating, String comment) onSubmit;
  const _FeedbackForm({required this.onSubmit});

  @override
  State<_FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<_FeedbackForm> {
  final _text = TextEditingController();
  int _rating = 0;
  bool _sending = false;
  String _error = '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      setState(() => _error = 'Elige de 1 a 5 estrellas.');
      return;
    }
    if (_text.text.trim().isEmpty) {
      setState(() => _error = 'Cuéntanos cómo fue el servicio.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _error = '';
      _sending = true;
    });
    await widget.onSubmit(_rating, _text.text);
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('¿Cómo calificas el servicio?', style: ts(15, w8, C.navy)),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                GestureDetector(
                  onTap: () => setState(() => _rating = i),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(_rating >= i ? Icons.star_rounded : Icons.star_outline_rounded, size: 36, color: C.amber400),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SolvexField(
            label: 'Comentario',
            controller: _text,
            hint: 'Puntualidad, trato, calidad del trabajo...',
            maxLines: 4,
            keyboardType: TextInputType.multiline,
          ),
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 12),
            ErrorBox(_error),
          ],
          const SizedBox(height: 16),
          PrimaryButton(label: 'Enviar opinión', expand: true, loading: _sending, onPressed: _submit),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pestana "Chat"
// ---------------------------------------------------------------------------

class _ChatTab extends StatefulWidget {
  final ServiceRequest request;
  final bool busy;
  final Future<void> Function(String text) onSend;
  const _ChatTab({required this.request, required this.busy, required this.onSend});

  @override
  State<_ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<_ChatTab> with AutomaticKeepAliveClientMixin {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _toBottom();
  }

  @override
  void didUpdateWidget(covariant _ChatTab old) {
    super.didUpdateWidget(old);
    if (old.request.messages.length != widget.request.messages.length) _toBottom();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _controller.clear();
    await widget.onSend(text);
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = widget.request;
    return Column(
      children: [
        Expanded(
          child: r.messages.isEmpty
              ? const EmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: 'Aún no hay mensajes',
                  message: 'Escribe al técnico para coordinar los detalles del servicio.',
                )
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.all(16),
                  itemCount: r.messages.length,
                  itemBuilder: (_, i) => _Bubble(message: r.messages[i]),
                ),
        ),
        if (r.canChat)
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.slate100))),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      style: ts(14, FontWeight.w400, C.text),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: C.slate50,
                        hintText: 'Escribe un mensaje',
                        hintStyle: ts(14, FontWeight.w400, C.slate400),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: C.slate200)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: C.blue500)),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: C.btnOrange,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _sending ? null : _send,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: _sending
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.send_rounded, size: 20, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              color: C.slate100,
              child: Text(
                r.technicianId == null ? 'Esta solicitud no tiene técnico asignado.' : 'La solicitud está cerrada: el chat ya no recibe mensajes.',
                textAlign: TextAlign.center,
                style: ts(13, w6, C.slate500),
              ),
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final mine = message.sender == 'cliente';
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .78),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? C.navy : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
          border: mine ? null : Border.all(color: C.slate100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(message.text, style: ts(14, FontWeight.w400, mine ? Colors.white : C.slate800, height: 1.45)),
            ),
            const SizedBox(height: 4),
            Text(fmtTime(message.time), style: ts(10.5, w5, mine ? C.blue200 : C.slate400)),
          ],
        ),
      ),
    );
  }
}
