import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'api.dart';
import 'screens/client/client_panel.dart';
import 'screens/dashboard_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const SolvexApp());
}

class SolvexApp extends StatelessWidget {
  const SolvexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Solvex Service Platform',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: C.blue700),
        scaffoldBackgroundColor: C.pageBg,
        textTheme: GoogleFonts.manropeTextTheme(),
        textSelectionTheme: const TextSelectionThemeData(selectionColor: C.blue200, cursorColor: C.blue700),
      ),
      home: const RootScreen(),
    );
  }
}

enum AppView { loading, home, login, register, dashboard }

/// Equivale al componente <App /> de la version web: controla la vista activa.
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  AppView _view = AppView.loading;
  String _registerRole = 'cliente';
  SessionUser? _session;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final user = await Api.restoreSession();
    if (!mounted) return;
    setState(() {
      _session = user;
      _view = user != null ? AppView.dashboard : AppView.home;
    });
  }

  void _go(AppView view, {String role = 'cliente'}) {
    setState(() {
      _registerRole = role;
      _view = view;
    });
  }

  Future<void> _logout() async {
    await Api.logout();
    if (!mounted) return;
    setState(() {
      _session = null;
      _view = AppView.login;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_view) {
      case AppView.loading:
        body = const Scaffold(
          backgroundColor: Colors.white,
          body: Center(child: CircularProgressIndicator(color: C.btnOrange)),
        );
      case AppView.home:
        body = HomeScreen(
          onLogin: () => _go(AppView.login),
          onRegister: (role) => _go(AppView.register, role: role),
        );
      case AppView.login:
        body = LoginScreen(
          onHome: () => _go(AppView.home),
          onRegister: () => _go(AppView.register),
          onLogin: (user) => setState(() {
            _session = user;
            _view = AppView.dashboard;
          }),
        );
      case AppView.register:
        body = RegisterScreen(
          key: ValueKey(_registerRole),
          initialRole: _registerRole,
          onHome: () => _go(AppView.home),
          onLogin: () => _go(AppView.login),
        );
      case AppView.dashboard:
        final user = _session!;
        // Fase 2: panel del cliente. Tecnico y gerente siguen con la pantalla provisional.
        body = user.role == 'cliente'
            ? ClientPanel(user: user, onLogout: _logout)
            : DashboardScreen(user: user, onLogout: _logout);
    }

    return PopScope(
      canPop: _view == AppView.home || _view == AppView.dashboard || _view == AppView.loading,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _go(AppView.home);
      },
      child: body,
    );
  }
}
