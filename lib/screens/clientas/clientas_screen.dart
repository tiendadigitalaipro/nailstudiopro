import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/clienta.dart';
import '../../state/agenda_controller.dart';
import '../../state/clientas_controller.dart';
import '../../theme/app_theme.dart';
import 'clienta_form_sheet.dart';

class ClientasScreen extends StatelessWidget {
  const ClientasScreen({super.key});

  void _abrirFormulario(BuildContext context, {Clienta? clienta}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => ChangeNotifierProvider.value(
        value: context.read<ClientasController>(),
        child: ClientaFormSheet(clienta: clienta),
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, Clienta c) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Eliminar clienta', style: TextStyle(color: Colors.white)),
        content: Text('¿Eliminar a ${c.nombre}? Esta acción no se puede deshacer.', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              context.read<ClientasController>().eliminar(c.id);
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
    final clientas = context.watch<ClientasController>().clientas;
    final citas = context.watch<AgendaController>().citas;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        heroTag: 'clientas_fab',
        backgroundColor: AppColors.fuchsia,
        foregroundColor: Colors.white,
        onPressed: () => _abrirFormulario(context),
        tooltip: 'Agregar clienta',
        child: const Icon(Icons.add),
      ),
      body: clientas.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.people, size: 56, color: Colors.white24),
                    const SizedBox(height: 12),
                    const Text('Todavía no tienes clientas registradas.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                    const SizedBox(height: 4),
                    const Text('Toca el botón + para agregar la primera.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: clientas.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final c = clientas[i];
                final nCitas = citas.where((ci) => ci.clientaId == c.id).length;
                return Card(
                  child: ListTile(
                    onTap: () => _abrirFormulario(context, clienta: c),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.fuchsia.withValues(alpha: 0.15),
                      child: Text(
                        c.nombre.isNotEmpty ? c.nombre[0].toUpperCase() : '?',
                        style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(c.nombre, style: const TextStyle(color: Colors.white)),
                    subtitle: Text(
                      [
                        if (c.telefono.isNotEmpty) c.telefono,
                        '$nCitas citas',
                        if (c.formaFav.isNotEmpty) c.formaFav,
                      ].join(' · '),
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.white38),
                      onPressed: () => _confirmarEliminar(context, c),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
