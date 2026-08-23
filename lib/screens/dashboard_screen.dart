import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cita.dart';
import '../state/agenda_controller.dart';
import '../state/cart_controller.dart';
import '../state/clientas_controller.dart';
import '../state/materiales_controller.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  bool _esHoy(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final clientas = context.watch<ClientasController>().clientas;
    final citas = context.watch<AgendaController>().citas;
    final stockBajo = context.watch<MaterialesController>().stockBajo;

    final ventasHoy = cart.historialVentas.where((v) => _esHoy(v.fecha)).fold<double>(0, (s, v) => s + v.total);
    final citasHoy = citas.where((c) => _esHoy(c.fechaHora) && c.estado != EstadoCita.cancelada).length;

    final stats = [
      _StatCardData('Ventas hoy', '\$${ventasHoy.toStringAsFixed(2)}', Icons.point_of_sale),
      _StatCardData('Citas hoy', '$citasHoy', Icons.calendar_month),
      _StatCardData('Clientas', '${clientas.length}', Icons.people),
      _StatCardData('Stock bajo', '${stockBajo.length}', Icons.inventory_2),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Resumen del negocio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: stats.map((s) => _StatCard(data: s)).toList(),
          ),
          if (stockBajo.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Materiales con stock bajo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...stockBajo.take(5).map((m) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
                    title: Text(m.nombre, style: const TextStyle(color: Colors.white)),
                    trailing: Text('${m.stock} ${m.unidad}', style: const TextStyle(color: Colors.orangeAccent)),
                  ),
                )),
          ],
        ],
      ),
    );
  }
}

class _StatCardData {
  final String label;
  final String value;
  final IconData icon;
  const _StatCardData(this.label, this.value, this.icon);
}

class _StatCard extends StatelessWidget {
  final _StatCardData data;
  const _StatCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(data.icon, color: AppColors.fuchsia),
            Text(data.value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(data.label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
