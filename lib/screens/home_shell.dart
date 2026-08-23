import 'package:flutter/material.dart';
import '../models/app_module.dart';
import '../theme/app_theme.dart';
import 'agenda/agenda_screen.dart';
import 'caja/caja_screen.dart';
import 'clientas/clientas_screen.dart';
import 'configuracion/configuracion_screen.dart';
import 'dashboard_screen.dart';
import 'historial/historial_screen.dart';
import 'materiales/materiales_screen.dart';
import 'miscostos/miscostos_screen.dart';
import 'pos/pos_screen.dart';
import 'presupuesto/presupuesto_screen.dart';
import 'reportes/reportes_screen.dart';
import 'servicios/servicios_screen.dart';

final List<AppModule> appModules = [
  AppModule(id: 'dashboard', label: 'Dashboard', icon: Icons.home, builder: (_) => const DashboardScreen()),
  AppModule(id: 'pos', label: 'Cobro / POS', icon: Icons.point_of_sale, builder: (_) => const PosScreen(), hasOwnFab: true),
  AppModule(id: 'historial', label: 'Historial', icon: Icons.receipt_long, builder: (_) => const HistorialScreen()),
  AppModule(id: 'agenda', label: 'Agenda', icon: Icons.calendar_month, builder: (_) => const AgendaScreen(), hasOwnFab: true),
  AppModule(id: 'servicios', label: 'Servicios', icon: Icons.design_services, builder: (_) => const ServiciosScreen(), hasOwnFab: true),
  AppModule(id: 'clientas', label: 'Clientas', icon: Icons.people, builder: (_) => const ClientasScreen(), hasOwnFab: true),
  AppModule(id: 'materiales', label: 'Materiales', icon: Icons.science, builder: (_) => const MaterialesScreen(), hasOwnFab: true),
  AppModule(id: 'caja', label: 'Caja', icon: Icons.account_balance_wallet, builder: (_) => const CajaScreen()),
  AppModule(id: 'reportes', label: 'Reportes', icon: Icons.bar_chart, builder: (_) => const ReportesScreen()),
  AppModule(id: 'presupuesto', label: 'Presupuesto', icon: Icons.calculate, builder: (_) => const PresupuestoScreen()),
  AppModule(id: 'miscostos', label: 'Mis Costos', icon: Icons.timer, builder: (_) => const MisCostosScreen(), hasOwnFab: true),
  AppModule(id: 'config', label: 'Configuración', icon: Icons.settings, builder: (_) => const ConfiguracionScreen()),
];

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _selectModule(int index) => setState(() => _selectedIndex = index);

  void _selectModuleFromDrawer(int index) {
    _selectModule(index);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final current = appModules[_selectedIndex];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.spa, color: AppColors.fuchsia),
            const SizedBox(width: 8),
            const Text('Nail Studio'),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                current.label,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.5)),
              ),
            ),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: AppColors.surface),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.spa, color: AppColors.fuchsia, size: 36),
                  SizedBox(height: 8),
                  Text('Nail Studio Pro', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('Elaborado por A2K Digital Studio', style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            for (var i = 0; i < appModules.length; i++)
              ListTile(
                leading: Icon(appModules[i].icon, color: i == _selectedIndex ? AppColors.fuchsia : Colors.white70),
                title: Text(
                  appModules[i].label,
                  style: TextStyle(
                    color: i == _selectedIndex ? AppColors.fuchsia : Colors.white70,
                    fontWeight: i == _selectedIndex ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                selected: i == _selectedIndex,
                selectedTileColor: AppColors.fuchsia.withValues(alpha: 0.08),
                onTap: () => _selectModuleFromDrawer(i),
              ),
          ],
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(current.id), child: current.builder(context)),
      ),
      floatingActionButton: current.hasOwnFab
          ? null
          : FloatingActionButton(
              backgroundColor: AppColors.fuchsia,
              foregroundColor: Colors.white,
              onPressed: () => _selectModule(1),
              tooltip: 'Nueva venta',
              child: const Icon(Icons.point_of_sale),
            ),
    );
  }
}
