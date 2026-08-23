import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_shell.dart';
import 'screens/licencia/licencia_screen.dart';
import 'services/analytics_service.dart';
import 'state/agenda_controller.dart';
import 'state/caja_controller.dart';
import 'state/cart_controller.dart';
import 'state/clientas_controller.dart';
import 'state/configuracion_controller.dart';
import 'state/license_controller.dart';
import 'state/materiales_controller.dart';
import 'state/materiales_costo_controller.dart';
import 'state/presupuesto_controller.dart';
import 'state/servicios_controller.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AnalyticsService.init();
  runApp(const NailStudioProApp());
}

class NailStudioProApp extends StatelessWidget {
  const NailStudioProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ServiciosController()..cargar()),
        ChangeNotifierProvider(create: (_) => ClientasController()..cargar()),
        ChangeNotifierProvider(create: (_) => AgendaController()..cargar()),
        ChangeNotifierProvider(create: (_) => CartController()..cargar()),
        ChangeNotifierProvider(create: (_) => CajaController()..cargar()),
        ChangeNotifierProvider(create: (_) => MaterialesController()..cargar()),
        ChangeNotifierProvider(create: (_) => MaterialesCostoController()..cargar()),
        ChangeNotifierProvider(create: (_) => PresupuestoController()..cargar()),
        ChangeNotifierProvider(create: (_) => ConfiguracionController()..cargar()),
        ChangeNotifierProvider(create: (_) => LicenseController()..cargar()),
      ],
      child: MaterialApp(
        title: 'Nail Studio Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const LicenseGate(),
      ),
    );
  }
}

class LicenseGate extends StatelessWidget {
  const LicenseGate({super.key});

  @override
  Widget build(BuildContext context) {
    final licencia = context.watch<LicenseController>();

    switch (licencia.estado) {
      case EstadoLicencia.cargando:
        return const Scaffold(
          backgroundColor: AppColors.background,
          body: Center(child: CircularProgressIndicator(color: AppColors.fuchsia)),
        );
      case EstadoLicencia.prueba:
      case EstadoLicencia.activa:
        return const HomeShell();
      case EstadoLicencia.bloqueada:
        return const LicenciaScreen();
    }
  }
}
