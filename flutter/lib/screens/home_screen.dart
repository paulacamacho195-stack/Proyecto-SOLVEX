import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme.dart';

class _ServiceInfo {
  final String name;
  final String description;
  final List<String> items;
  final IconData icon;
  final Color color;
  final String image;
  const _ServiceInfo(this.name, this.description, this.items, this.icon, this.color, this.image);
}

const _services = <_ServiceInfo>[
  _ServiceInfo(
    'Electricidad',
    'Soluciones eléctricas seguras para cada espacio de tu hogar.',
    ['Reparación de cortocircuitos', 'Cambio de breakers', 'Iluminación LED', 'Acometidas y tableros eléctricos'],
    Icons.bolt,
    C.blue700,
    'https://images.unsplash.com/photo-1544724569-5f546fd6f2b5?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900',
  ),
  _ServiceInfo(
    'Gas',
    'Instalación, diagnóstico y certificación para tu tranquilidad.',
    [
      'Detección y reparación de fugas',
      'Mantenimiento de calentadores y boilers',
      'Conversión de redes de gas',
      'Certificación de redes residenciales',
    ],
    Icons.local_fire_department_outlined,
    C.orange600,
    'https://images.unsplash.com/photo-1676210134188-4c05dd172f89?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900',
  ),
  _ServiceInfo(
    'Cerrajería',
    'Acceso y protección profesional para tu vivienda o negocio.',
    ['Apertura de puertas', 'Cambio de guarda o bombín', 'Cerraduras inteligentes', 'Duplicado de llaves'],
    Icons.vpn_key_outlined,
    C.sky700,
    'https://images.unsplash.com/flagged/photo-1564767609213-c75ee685263a?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900',
  ),
];

const _heroImage =
    'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxlbGVjdHJpY2lhbiUyMHdvcmtpbmd8ZW58MXx8fHwxNzkxMDU5OTc5fDA&ixlib=rb-4.1.0&q=80&w=1080';

class HomeScreen extends StatefulWidget {
  final VoidCallback onLogin;
  final void Function(String role) onRegister;
  const HomeScreen({super.key, required this.onLogin, required this.onRegister});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scroll = ScrollController();
  final _keys = {
    'inicio': GlobalKey(),
    'servicios': GlobalKey(),
    'proceso': GlobalKey(),
    'cobertura': GlobalKey(),
  };
  bool _menuOpen = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goTo(String id) {
    setState(() => _menuOpen = false);
    final ctx = _keys[id]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
    }
  }

  void _toTop() {
    _scroll.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            child: Column(
              children: [
                _hero(topInset),
                _servicesSection(),
                _processSection(),
                _coverageSection(),
                _footer(),
              ],
            ),
          ),
          Positioned(top: 0, left: 0, right: 0, child: _header(topInset)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- header
  Widget _header(double topInset) {
    return Container(
      decoration: const BoxDecoration(
        color: C.white95,
        border: Border(bottom: BorderSide(color: C.slate100)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.only(top: topInset),
            child: Container(
              height: 76,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              decoration: BoxDecoration(border: Border.all(color: Colors.black)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SolvexLogo(onTap: _toTop),
                  IconButton(
                    onPressed: () => setState(() => _menuOpen = !_menuOpen),
                    tooltip: 'Abrir menú',
                    icon: Icon(_menuOpen ? Icons.close : Icons.menu, color: C.navy, size: 24),
                  ),
                ],
              ),
            ),
          ),
          if (_menuOpen)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: C.slate100)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GestureDetector(
                    onTap: () => _goTo('servicios'),
                    child: Text('Servicios', style: ts(16, w6, C.text)),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _goTo('proceso'),
                    child: Text('Cómo funciona', style: ts(16, w6, C.text)),
                  ),
                  const SizedBox(height: 16),
                  SecondaryButton(label: 'Iniciar sesión', expand: true, onPressed: widget.onLogin),
                  const SizedBox(height: 16),
                  PrimaryButton(label: 'Crear una cuenta', expand: true, onPressed: () => widget.onRegister('cliente')),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ hero
  Widget _hero(double topInset) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final wide = width >= 640;
      final h1Size = wide ? 60.0 : 50.4;
      return ClipRect(
        child: Container(
        key: _keys['inicio'],
        width: double.infinity,
        color: C.heroBg,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: -80,
              top: 112 + topInset,
              child: IgnorePointer(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
                  child: Container(
                    width: 256,
                    height: 256,
                    decoration: const BoxDecoration(color: C.blue200a30, shape: BoxShape.circle),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 76 + topInset + 64, 20, 64),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _locationChip(),
                      const SizedBox(height: 24),
                      Text.rich(
                        TextSpan(
                          style: ts(h1Size, w8, C.navy, height: 1.03, letterSpacing: -.055 * h1Size),
                          children: const [
                            TextSpan(text: 'Tu hogar en buenas manos, '),
                            TextSpan(text: 'siempre.', style: TextStyle(color: C.orange500)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Encuentra técnicos verificados de electricidad, gas y cerrajería cerca de ti. Atención confiable cuando más la necesitas.',
                        style: ts(18, FontWeight.w400, C.slate600, height: 32 / 18),
                      ),
                      const SizedBox(height: 36),
                      PrimaryButton(
                        label: 'Solicitar un servicio',
                        trailingIcon: Icons.arrow_forward,
                        fontSize: 16,
                        expand: true,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        onPressed: () => widget.onRegister('cliente'),
                      ),
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: '¿Cómo funciona?',
                        fontSize: 16,
                        expand: true,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        onPressed: () => _goTo('proceso'),
                      ),
                      const SizedBox(height: 40),
                      Wrap(
                        spacing: 28,
                        runSpacing: 12,
                        children: [
                          for (final item in const ['Técnicos verificados', 'Atención segura', 'Soporte local'])
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_circle_outline, size: 18, color: C.blue600),
                                const SizedBox(width: 8),
                                Text(item, style: ts(14, w6, C.slate600)),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 48),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 550),
                          child: _heroCard(wide),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      );
    });
  }

  Widget _locationChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: C.blue100),
        boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, .05), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on_outlined, size: 14, color: C.orange500),
          const SizedBox(width: 8),
          Flexible(
            child: Text('Servicio exclusivo en Ciudad Bolívar, Bogotá', style: ts(12, w7, C.blue700)),
          ),
        ],
      ),
    );
  }

  Widget _heroCard(bool wide) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: -28,
          top: -28,
          child: Container(
            width: 144,
            height: 144,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: C.orange100a70, width: 18),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: C.blueDeep,
            borderRadius: BorderRadius.circular(36),
            boxShadow: const [BoxShadow(color: Color.fromRGBO(22, 36, 86, .2), blurRadius: 50, offset: Offset(0, 25))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(27.2),
            child: SizedBox(
              height: 500,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _heroImage,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    loadingBuilder: (context, child, progress) =>
                        progress == null ? child : const ColoredBox(color: C.blueDeep),
                    errorBuilder: (context, error, stack) => const ColoredBox(color: C.blueDeep),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(28, 112, 28, 28),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Color.fromRGBO(6, 28, 55, .95),
                            Color.fromRGBO(6, 28, 55, .55),
                            Color.fromRGBO(6, 28, 55, 0),
                          ],
                          stops: [0, .5, 1],
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.verified_user_outlined, size: 18, color: C.orange400),
                                    const SizedBox(width: 8),
                                    Flexible(child: Text('Profesional verificado', style: ts(14, w6, C.blue100))),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('Soluciones que dan tranquilidad', style: ts(20, w7, Colors.white, height: 1.4)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(color: C.white15, borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < 5; i++) const Icon(Icons.star, size: 14, color: C.orange400),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (wide)
          Positioned(
            left: -32,
            top: 48,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, .1), blurRadius: 25, offset: Offset(0, 20))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: C.emerald50, shape: BoxShape.circle),
                    child: const Icon(Icons.check, size: 20, color: C.emerald600),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Disponibles ahora', style: ts(12, FontWeight.w400, C.slate500)),
                      Text('+24 técnicos', style: ts(16, w8, C.navy)),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // -------------------------------------------------------------- servicios
  Widget _servicesSection() {
    return Padding(
      key: _keys['servicios'],
      padding: const EdgeInsets.fromLTRB(20, 96, 20, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            children: [
              const Eyebrow('Lo resolvemos por ti'),
              const SizedBox(height: 16),
              Text(
                'Servicios para cuidar tu hogar',
                textAlign: TextAlign.center,
                style: ts(32, w8, C.navy, height: 1.12, letterSpacing: -.045 * 32),
              ),
              const SizedBox(height: 16),
              Text(
                'Profesionales certificados, atención cercana y la solución que necesitas en un solo lugar.',
                textAlign: TextAlign.center,
                style: ts(16, FontWeight.w400, C.slate500, height: 1.75),
              ),
              const SizedBox(height: 48),
              for (var i = 0; i < _services.length; i++) ...[
                _serviceCard(_services[i]),
                if (i < _services.length - 1) const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _serviceCard(_ServiceInfo s) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: C.slate100),
        boxShadow: const [BoxShadow(color: Color.fromRGBO(15, 43, 79, .07), blurRadius: 45, offset: Offset(0, 12))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 208,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  s.image,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) =>
                      progress == null ? child : const ColoredBox(color: C.slate100),
                  errorBuilder: (context, error, stack) => const ColoredBox(color: C.slate100),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color.fromRGBO(10, 25, 47, .75), Color.fromRGBO(10, 25, 47, 0)],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  bottom: 16,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, .1), blurRadius: 15, offset: Offset(0, 10))],
                    ),
                    child: Icon(s.icon, size: 24, color: s.color),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.name, style: ts(20, w8, C.navy)),
                const SizedBox(height: 12),
                Text(s.description, style: ts(16, FontWeight.w400, C.slate600, height: 28 / 16)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.only(top: 20),
                  width: double.infinity,
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.slate100))),
                  child: Column(
                    children: [
                      for (var i = 0; i < s.items.length; i++)
                        Padding(
                          padding: EdgeInsets.only(bottom: i < s.items.length - 1 ? 8 : 0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(Icons.check_circle_outline, size: 16, color: C.emerald),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(s.items[i], style: ts(14, FontWeight.w400, C.slate600, height: 20 / 14))),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => widget.onRegister('cliente'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Solicitar ahora', style: ts(14, w7, C.blue700)),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 16, color: C.blue700),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- proceso
  Widget _processSection() {
    const steps = [
      ['01', 'Cuéntanos', 'Elige el servicio y comparte tu ubicación.'],
      ['02', 'Conversa', 'Aclara el problema con el técnico por chat.'],
      ['03', 'Acuerda', 'Confirma, coordina directamente y califica.'],
    ];
    return Container(
      key: _keys['proceso'],
      width: double.infinity,
      color: C.navy,
      padding: const EdgeInsets.symmetric(vertical: 96, horizontal: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Simple y seguro', background: C.white10, foreground: C.orange300),
              const SizedBox(height: 16),
              Text(
                'La ayuda que necesitas en 3 pasos',
                style: ts(36, w8, Colors.white, height: 40 / 36, letterSpacing: -.04 * 36),
              ),
              const SizedBox(height: 20),
              Text(
                'Desde la solicitud hasta la calificación, mantienes el control y la comunicación directa.',
                style: ts(16, FontWeight.w400, C.blue100a80, height: 28 / 16),
              ),
              const SizedBox(height: 56),
              for (var i = 0; i < steps.length; i++) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: C.white06,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: C.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(steps[i][0], style: ts(14, w8, C.orange400)),
                      const SizedBox(height: 32),
                      Text(steps[i][1], style: ts(18, w7, Colors.white)),
                      const SizedBox(height: 8),
                      Text(steps[i][2], style: ts(14, FontWeight.w400, C.blue100a70, height: 24 / 14)),
                    ],
                  ),
                ),
                if (i < steps.length - 1) const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------- cobertura
  Widget _coverageSection() {
    return Padding(
      key: _keys['cobertura'],
      padding: const EdgeInsets.fromLTRB(20, 96, 20, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
            decoration: BoxDecoration(color: C.orange500, borderRadius: BorderRadius.circular(32)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¿ERES TÉCNICO CERTIFICADO?',
                  style: ts(14, w7, C.orange100, height: 20 / 14, letterSpacing: .16 * 14),
                ),
                const SizedBox(height: 12),
                Text(
                  'Haz crecer tu trabajo con Solvex',
                  style: ts(30, w8, Colors.white, height: 36 / 30, letterSpacing: -.025 * 30),
                ),
                const SizedBox(height: 16),
                Text(
                  'Recibe solicitudes cercanas por una membresía mensual única de \$20.000 COP.',
                  style: ts(16, FontWeight.w400, C.orange50, height: 24 / 16),
                ),
                const SizedBox(height: 28),
                GestureDetector(
                  onTap: () => widget.onRegister('técnico'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, .1), blurRadius: 15, offset: Offset(0, 10))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Quiero unirme', style: ts(16, w8, C.orange600)),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18, color: C.orange600),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- footer
  Widget _footer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: C.slate100)),
      ),
      child: Column(
        children: [
          const SolvexLogo(compact: true),
          const SizedBox(height: 24),
          Text(
            '© 2025 Solvex. Hecho para Ciudad Bolívar, Bogotá.',
            textAlign: TextAlign.center,
            style: ts(14, FontWeight.w400, C.slate500, height: 20 / 14),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.phone_outlined, size: 15, color: C.slate500),
              const SizedBox(width: 4),
              Text('Soporte', style: ts(14, w6, C.slate500)),
              const SizedBox(width: 20),
              Text('Privacidad', style: ts(14, w6, C.slate500)),
            ],
          ),
        ],
      ),
    );
  }
}
