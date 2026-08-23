import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/servicio.dart';
import '../../state/cart_controller.dart';
import '../../state/servicios_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pressable_scale.dart';
import 'cart_sheet.dart';

const String _todos = 'Todos';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  String _categoriaActiva = _todos;
  String _busqueda = '';

  List<Servicio> _filtrados(List<Servicio> servicios) {
    return servicios.where((s) {
      final coincideCategoria = _categoriaActiva == _todos || s.cat == _categoriaActiva;
      final coincideBusqueda = _busqueda.isEmpty || s.nombre.toLowerCase().contains(_busqueda.toLowerCase());
      return coincideCategoria && coincideBusqueda;
    }).toList();
  }

  void _abrirCarrito() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const CartSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final serviciosController = context.watch<ServiciosController>();
    final categorias = [_todos, ...serviciosController.categorias];
    final servicios = _filtrados(serviciosController.servicios);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Buscar servicio...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
              prefixIcon: const Icon(Icons.search, color: AppColors.fuchsia),
              filled: true,
              fillColor: AppColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
            style: const TextStyle(color: Colors.white),
            onChanged: (v) => setState(() => _busqueda = v),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: categorias.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final cat = categorias[i];
              final activa = cat == _categoriaActiva;
              return ChoiceChip(
                label: Text(cat),
                selected: activa,
                onSelected: (_) => setState(() => _categoriaActiva = cat),
                selectedColor: AppColors.fuchsia.withValues(alpha: 0.25),
                backgroundColor: AppColors.surfaceLight,
                labelStyle: TextStyle(
                  color: activa ? AppColors.fuchsia : Colors.white70,
                  fontWeight: activa ? FontWeight.bold : FontWeight.normal,
                ),
                side: BorderSide(color: activa ? AppColors.fuchsia : Colors.transparent),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _buildGrid(servicios)),
        if (cart.items.isNotEmpty)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: ElevatedButton(
                onPressed: _abrirCarrito,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.fuchsia,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('🛒 ${cart.items.length}', overflow: TextOverflow.ellipsis),
                    Flexible(
                      child: Text(
                        'Ver ticket — \$${cart.total.toStringAsFixed(2)}',
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildGrid(List<Servicio> servicios) {
    if (servicios.isEmpty) {
      return Center(
        child: Text(
          'No hay servicios.\nAgrégalos desde el módulo Servicios.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.3,
      ),
      itemCount: servicios.length,
      itemBuilder: (context, i) {
        final s = servicios[i];
        return _ServicioCard(
          servicio: s,
          onTap: () => context.read<CartController>().agregarServicio(s),
        );
      },
    );
  }
}

class _ServicioCard extends StatelessWidget {
  final Servicio servicio;
  final VoidCallback onTap;

  const _ServicioCard({required this.servicio, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: const Border(top: BorderSide(color: AppColors.fuchsia, width: 2)),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(servicio.emoji, style: const TextStyle(fontSize: 22)),
            Text(
              servicio.nombre,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${servicio.precio.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text('${servicio.duracion}min', style: const TextStyle(color: Colors.white38, fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
