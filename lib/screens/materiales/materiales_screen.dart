import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/material.dart';
import '../../state/materiales_controller.dart';
import '../../theme/app_theme.dart';
import 'material_form_sheet.dart';

class MaterialesScreen extends StatelessWidget {
  const MaterialesScreen({super.key});

  void _abrirFormulario(BuildContext context, {MaterialItem? material}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => ChangeNotifierProvider.value(
        value: context.read<MaterialesController>(),
        child: MaterialFormSheet(material: material),
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, MaterialItem m) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Eliminar material', style: TextStyle(color: Colors.white)),
        content: Text('¿Eliminar "${m.nombre}"? Esta acción no se puede deshacer.', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              context.read<MaterialesController>().eliminar(m.id);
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
    final materiales = context.watch<MaterialesController>().materiales;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        heroTag: 'materiales_fab',
        backgroundColor: AppColors.fuchsia,
        foregroundColor: Colors.white,
        onPressed: () => _abrirFormulario(context),
        tooltip: 'Agregar material',
        child: const Icon(Icons.add),
      ),
      body: materiales.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.science, size: 56, color: Colors.white24),
                    const SizedBox(height: 12),
                    const Text('Sin materiales en inventario.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                    const SizedBox(height: 4),
                    const Text('Toca el botón + para agregar el primero.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: materiales.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final m = materiales[i];
                return Card(
                  child: ListTile(
                    onTap: () => _abrirFormulario(context, material: m),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.fuchsia.withValues(alpha: 0.15),
                      child: const Icon(Icons.science, color: AppColors.fuchsia, size: 18),
                    ),
                    title: Text(m.nombre, style: const TextStyle(color: Colors.white)),
                    subtitle: Text(
                      '${m.cat} · Stock: ${m.stock.toStringAsFixed(m.stock.truncateToDouble() == m.stock ? 0 : 1)} ${m.unidad}',
                      style: TextStyle(color: m.stockBajo ? Colors.orangeAccent : Colors.white54, fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('\$${m.costo.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.white38),
                          onPressed: () => _confirmarEliminar(context, m),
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
