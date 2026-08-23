import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/configuracion_controller.dart';
import '../../state/license_controller.dart';
import '../../theme/app_theme.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  final _nombreCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _tecnicaCtrl = TextEditingController();
  final _tasaCtrl = TextEditingController();
  bool _cargado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_cargado) {
      _cargado = true;
      final cfg = context.read<ConfiguracionController>().config;
      _nombreCtrl.text = cfg.nombre;
      _telefonoCtrl.text = cfg.telefono;
      _tecnicaCtrl.text = cfg.tecnica;
      _tasaCtrl.text = cfg.tasa.toString();
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _telefonoCtrl.dispose();
    _tecnicaCtrl.dispose();
    _tasaCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final controller = context.read<ConfiguracionController>();
    await controller.guardar(controller.config.copyWith(
      nombre: _nombreCtrl.text.trim(),
      telefono: _telefonoCtrl.text.trim(),
      tecnica: _tecnicaCtrl.text.trim(),
      tasa: double.tryParse(_tasaCtrl.text) ?? controller.config.tasa,
    ));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Configuración guardada')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final licencia = context.watch<LicenseController>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                leading: Icon(
                  licencia.estado == EstadoLicencia.activa ? Icons.verified : Icons.timer_outlined,
                  color: licencia.estado == EstadoLicencia.activa ? Colors.greenAccent : AppColors.fuchsia,
                ),
                title: Text(
                  licencia.estado == EstadoLicencia.activa ? 'Licencia activa' : 'Modo de prueba',
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  licencia.estado == EstadoLicencia.activa ? (licencia.licenciaKey ?? '') : '${licencia.diasRestantesDemo ?? '—'} días restantes de la demo',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Datos del negocio', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _nombreCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Nombre del salón'),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _telefonoCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Teléfono'),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _tecnicaCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Técnica / responsable por defecto'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _tasaCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Tasa de cambio (Bs por \$)'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.fuchsia, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                        onPressed: _guardar,
                        child: const Text('Guardar cambios'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text('Elaborado por A2K Digital Studio', style: TextStyle(color: Colors.white38, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
