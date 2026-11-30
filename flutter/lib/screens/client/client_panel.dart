import 'package:flutter/material.dart';

import '../../api.dart';
import '../../models.dart';
import '../../theme.dart';
import 'complaints_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';
import 'requests_tab.dart';
import 'specialists_tab.dart';

/// Panel del cliente: navegacion inferior con 5 secciones.
class ClientPanel extends StatefulWidget {
  final SessionUser user;
  final VoidCallback onLogout;
  const ClientPanel({super.key, required this.user, required this.onLogout});

  @override
  State<ClientPanel> createState() => _ClientPanelState();
}

class _ClientPanelState extends State<ClientPanel> {
  int _tab = 0;
  String _specialty = 'Todas';

  void _go(int tab, {String specialty = 'Todas'}) {
    setState(() {
      _tab = tab;
      _specialty = specialty;
    });
  }

  /// Tras crear una solicitud se muestra la lista de solicitudes.
  void _onRequestCreated(ServiceRequest request) => _go(2);

  Widget _body() {
    switch (_tab) {
      case 0:
        return HomeTab(user: widget.user, onGoTab: _go);
      case 1:
        return SpecialistsTab(
          key: ValueKey('specialists-$_specialty'),
          user: widget.user,
          initialSpecialty: _specialty,
          onRequestCreated: _onRequestCreated,
        );
      case 2:
        return RequestsTab(user: widget.user);
      case 3:
        return const ComplaintsTab();
      default:
        return ProfileTab(user: widget.user, onLogout: widget.onLogout);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        backgroundColor: C.authBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          toolbarHeight: 64,
          automaticallyImplyLeading: false,
          titleSpacing: 20,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SolvexLogo(compact: true, onTap: () => _go(0)),
              const Eyebrow('Cliente'),
            ],
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, thickness: 1, color: C.slate100),
          ),
        ),
        body: SafeArea(top: false, bottom: false, child: _body()),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          indicatorColor: C.blue100,
          height: 68,
          selectedIndex: _tab,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (i) => _go(i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Inicio'),
            NavigationDestination(icon: Icon(Icons.engineering_outlined), selectedIcon: Icon(Icons.engineering), label: 'Técnicos'),
            NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'Solicitudes'),
            NavigationDestination(icon: Icon(Icons.support_agent_outlined), selectedIcon: Icon(Icons.support_agent), label: 'PQR'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
          ],
        ),
      ),
    );
  }
}
