import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/cart_controller.dart';
import '../../state/clientas_controller.dart';
import '../../theme/app_theme.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  String? _metodoFiltro;

  @override
  Widget build(BuildContext context) {
    final ventas = context.watch<CartController>().historialVentas;
    final clientas = context.watch<ClientasController>().clientas;

    final metodos = ventas.map((v) => v.metodo).toSet().toList()..sort();
    final filtradas = (_metodoFiltro == null ? ventas : ventas.where((v) => v.metodo == _metodoFiltro).toList())
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    final total = filtradas.fold<double>(0, (s, v) => s + v.total);
    final promedio = filtradas.isEmpty ? 0.0 : total / filtradas.length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _StatBox('Total', '\$${total.toStringAsFixed(2)}')),
                const SizedBox(width: 10),
                Expanded(child: _StatBox('Ventas', '${filtradas.length}')),
                const SizedBox(width: 10),
                Expanded(child: _StatBox('Promedio', '\$${promedio.toStringAsFixed(2)}')),
              ],
            ),
            const SizedBox(height: 16),
            if (metodos.isNotEmpty)
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _MetodoChip(label: 'Todos', selected: _metodoFiltro == null, onTap: () => setState(() => _metodoFiltro = null)),
                    for (final m in metodos)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _MetodoChip(label: m, selected: _metodoFiltro == m, onTap: () => setState(() => _metodoFiltro = m)),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            if (filtradas.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text('Sin ventas en este período', style: TextStyle(color: Colors.white38))),
              )
            else
              ...filtradas.map((v) {
                final cliente = v.clientaId != null ? clientas.where((c) => c.id == v.clientaId) : const Iterable.empty();
                final nombreCli = cliente.isNotEmpty ? cliente.first.nombre : 'Cobro rápido';
                final servDesc = v.items.map((i) => '${i.emoji} ${i.nombre}${i.qty > 1 ? ' x${i.qty}' : ''}').join(', ');
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.fuchsia.withValues(alpha: 0.15),
                      child: Text('#${v.numero}', style: const TextStyle(color: AppColors.fuchsia, fontSize: 11)),
                    ),
                    title: Text('$nombreCli · \$${v.total.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
                    subtitle: Text(
                      '$servDesc\n${v.fecha.day}/${v.fecha.month} ${v.fecha.hour.toString().padLeft(2, '0')}:${v.fecha.minute.toString().padLeft(2, '0')} · ${v.metodo}',
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    isThreeLine: true,
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(value, style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _MetodoChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _MetodoChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.fuchsia.withValues(alpha: 0.25),
      backgroundColor: AppColors.surfaceLight,
      labelStyle: TextStyle(color: selected ? AppColors.fuchsia : Colors.white70, fontSize: 12),
      side: BorderSide(color: selected ? AppColors.fuchsia : Colors.transparent),
    );
  }
}
