import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/servicio.dart';
import '../../state/servicios_controller.dart';
import '../../theme/app_theme.dart';
import 'servicio_form_sheet.dart';

class ServiciosScreen extends StatelessWidget {
  const ServiciosScreen({super.key});

  void _abrirFormulario(BuildContext context, {Servicio? servicio}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => ChangeNotifierProvider.value(
        value: context.read<ServiciosController>(),
        child: ServicioFormSheet(servicio: servicio),
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, Servicio s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Eliminar servicio', style: TextStyle(color: Colors.white)),
        content: Text('¿Eliminar "${s.nombre}"? Esta acción no se puede deshacer.', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              context.read<ServiciosController>().eliminar(s.id);
              Navigator.pop(ctx);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final servicios = context.watch<ServiciosController>().servicios;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        heroTag: 'servicios_fab',
        backgroundColor: AppColors.fuchsia,
        foregroundColor: Colors.white,
        onPressed: () => _abrirFormulario(context),
        tooltip: 'Agregar servicio',
        child: const Icon(Icons.add),
      ),
      body: servicios.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.design_services, size: 56, color: Colors.white24),
                    const SizedBox(height: 12),
                    const Text('Todavía no tienes servicios registrados.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                    const SizedBox(height: 4),
                    const Text('Toca el botón + para agregar el primero.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: servicios.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final s = servicios[i];
                return Card(
                  child: ListTile(
                    onTap: () => _abrirFormulario(context, servicio: s),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.fuchsia.withValues(alpha: 0.15),
                      child: Text(s.emoji, style: const TextStyle(fontSize: 18)),
                    ),
                    title: Text(s.nombre, style: const TextStyle(color: Colors.white)),
                    subtitle: Text(
                      '${s.cat.isNotEmpty ? '${s.cat} · ' : ''}${s.duracion} min',
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('\$${s.precio.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.white38),
                          onPressed: () => _confirmarEliminar(context, s),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
