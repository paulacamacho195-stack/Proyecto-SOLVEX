import 'dart:convert';

import 'package:flutter/material.dart';

import '../../api.dart';
import '../../theme.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String fmtDate(DateTime? d) => d == null ? '' : '${_two(d.day)}/${_two(d.month)}/${d.year}';

String fmtDateTime(DateTime? d) => d == null ? '' : '${fmtDate(d)} ${fmtTime(d)}';

String fmtTime(DateTime? d) {
  if (d == null) return '';
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '$h:${_two(d.minute)} ${d.hour >= 12 ? 'p. m.' : 'a. m.'}';
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message, style: ts(14, w6, Colors.white)),
      backgroundColor: C.navy,
      behavior: SnackBarBehavior.floating,
    ));
}

/// Color de la etiqueta segun el estado (solicitudes, PQR y disponibilidad).
({Color bg, Color fg}) statusColors(String status) {
  switch (status) {
    case 'Pendiente de revisión':
    case 'Recibido':
      return (bg: const Color(0xFFFEF3C6), fg: const Color(0xFF973C00));
    case 'En conversación':
    case 'En revisión':
    case 'En Ruta':
      return (bg: C.blue100, fg: C.blue700);
    case 'Pendiente de confirmación':
      return (bg: C.orange100, fg: C.orange600);
    case 'Aceptada':
    case 'En proceso':
      return (bg: C.sky50, fg: C.sky700);
    case 'Finalizada':
    case 'Resuelto':
    case 'Disponible':
      return (bg: C.emerald100, fg: C.emerald800);
    case 'Rechazada o cancelada':
    case 'Ocupado':
      return (bg: C.red50, fg: C.red700);
    default:
      return (bg: C.slate100, fg: C.slate600);
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = statusColors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(999)),
      child: Text(status, style: ts(11.5, w8, c.fg)),
    );
  }
}

class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  const StarRating(this.rating, {super.key, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i ? Icons.star_rounded : (rating >= i - .5 ? Icons.star_half_rounded : Icons.star_outline_rounded),
            size: size,
            color: C.amber400,
          ),
      ],
    );
  }
}

/// Tarjeta blanca con borde, estilo del diseno.
class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.slate100),
        boxShadow: const [BoxShadow(color: Color.fromRGBO(9, 43, 87, .05), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(text, style: ts(18, w8, C.navy, letterSpacing: -.2))),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: C.blue50, shape: BoxShape.circle),
            child: Icon(icon, size: 28, color: C.blue700),
          ),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: ts(16, w8, C.navy)),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: ts(14, FontWeight.w400, C.slate500, height: 1.5)),
        ],
      ),
    );
  }
}

class LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const LoadError({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ErrorBox(message),
            const SizedBox(height: 16),
            SecondaryButton(label: 'Reintentar', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

/// Carga datos de la API, muestra spinner / error y permite "tirar para actualizar".
/// [builder] debe devolver un widget desplazable (ListView).
class AsyncBody<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  const AsyncBody({super.key, required this.load, required this.builder});

  @override
  State<AsyncBody<T>> createState() => _AsyncBodyState<T>();
}

class _AsyncBodyState<T> extends State<AsyncBody<T>> {
  T? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.load();
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      final message = e is ApiException ? e.message : 'No pudimos cargar la información.';
      if (_data != null) {
        showSnack(context, message);
      } else {
        setState(() => _error = message);
      }
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null) {
      return RefreshIndicator(color: C.btnOrange, onRefresh: _load, child: widget.builder(context, data));
    }
    if (_error != null) return LoadError(message: _error!, onRetry: _retry);
    return const Center(child: CircularProgressIndicator(color: C.btnOrange));
  }
}

/// Imagen desde URL o data-URI (las fotos de las solicitudes se guardan asi).
class PhotoImage extends StatelessWidget {
  final String src;
  final double? width;
  final double? height;
  final BoxFit fit;
  const PhotoImage(this.src, {super.key, this.width, this.height, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: C.slate100,
      child: const Icon(Icons.image_not_supported_outlined, color: C.slate400),
    );
    if (src.startsWith('data:')) {
      try {
        final bytes = base64Decode(src.substring(src.indexOf(',') + 1));
        return Image.memory(bytes, width: width, height: height, fit: fit, errorBuilder: (_, __, ___) => placeholder);
      } catch (_) {
        return placeholder;
      }
    }
    return Image.network(src, width: width, height: height, fit: fit, errorBuilder: (_, __, ___) => placeholder);
  }
}

class Avatar extends StatelessWidget {
  final String initials;
  final double size;
  const Avatar(this.initials, {super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: C.navy, shape: BoxShape.circle),
      child: Text(initials, style: ts(size * .33, w8, Colors.white)),
    );
  }
}

/// Fila "icono + texto" para datos de contacto.
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const InfoRow(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: C.slate400),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: ts(13.5, w5, C.slate600, height: 1.4))),
        ],
      ),
    );
  }
}

/// Chips de filtro horizontales.
class FilterChips extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  const FilterChips({super.key, required this.options, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final option = options[i];
          final active = option == selected;
          return GestureDetector(
            onTap: () => onSelected(option),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? C.navy : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: active ? C.navy : C.btnBorder),
              ),
              child: Text(option, style: ts(13, w7, active ? Colors.white : C.slate600)),
            ),
          );
        },
      ),
    );
  }
}
