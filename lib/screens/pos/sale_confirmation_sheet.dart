import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/metodo_pago.dart';
import '../../services/analytics_service.dart';
import '../../state/cart_controller.dart';
import '../../theme/app_theme.dart';

class SaleConfirmationSheet extends StatelessWidget {
  final MetodoPago metodo;

  const SaleConfirmationSheet({super.key, required this.metodo});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(metodo.icon, color: AppColors.fuchsia),
                  const SizedBox(width: 8),
                  Text(metodo.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              const Divider(color: Colors.white12, height: 24),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: cart.items.length,
                  itemBuilder: (context, i) {
                    final item = cart.items[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('${item.emoji} ${item.nombre}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                          ),
                          Text('x${item.qty}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                          const SizedBox(width: 8),
                          Text('\$${item.total.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 13)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Divider(color: Colors.white12, height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal', style: TextStyle(color: Colors.white70)),
                  Text('\$${cart.subtotal.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
                ],
              ),
              if (cart.montoDescuento > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Descuento', style: TextStyle(color: Colors.redAccent)),
                      Text('-\$${cart.montoDescuento.toStringAsFixed(2)}', style: const TextStyle(color: Colors.redAccent)),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TOTAL A COBRAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('\$${cart.total.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.bold, fontSize: 20)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white24),
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () async {
                        final venta = await context.read<CartController>().confirmarVenta(metodo.nombre);
                        AnalyticsService.track('venta_registrada', {
                          'metodo_pago': metodo.nombre,
                          'total_usd': venta.total,
                          'cantidad_items': cart.items.length,
                        });
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('✅ Venta registrada — Ticket #${venta.numero.toString().padLeft(4, '0')}'),
                              backgroundColor: Colors.green.shade700,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.fuchsia,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('✅ Confirmar Venta', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
