import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/cart_controller.dart';
import '../../state/clientas_controller.dart';
import '../../theme/app_theme.dart';
import 'payment_method_sheet.dart';

class CartSheet extends StatelessWidget {
  const CartSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final clientas = context.watch<ClientasController>().clientas;
    final sheetHeight = MediaQuery.of(context).size.height * 0.85;

    return SizedBox(
      height: sheetHeight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.receipt_long, color: AppColors.fuchsia),
                const SizedBox(width: 8),
                Text(
                  'Ticket #${cart.ticketNumero.toString().padLeft(4, '0')}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  tooltip: 'Vaciar carrito',
                  onPressed: cart.items.isEmpty ? null : cart.vaciar,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String?>(
              initialValue: cart.clientaId,
              dropdownColor: AppColors.surface,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Clienta (opcional)'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Sin clienta')),
                ...clientas.map((c) => DropdownMenuItem(value: c.id, child: Text(c.nombre))),
              ],
              onChanged: (v) => context.read<CartController>().setClienta(v),
            ),
          ),
          Expanded(
            child: cart.items.isEmpty
                ? Center(
                    child: Text(
                      'Selecciona servicios del catálogo',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: cart.items.length,
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              Text(item.emoji, style: const TextStyle(fontSize: 20)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                    Text(
                                      '\$${item.precio.toStringAsFixed(2)} c/u',
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              _QtyStepper(
                                qty: item.qty,
                                onDecrement: () => cart.cambiarCantidad(i, -1),
                                onIncrement: () => cart.cambiarCantidad(i, 1),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 60,
                                child: Text(
                                  '\$${item.total.toStringAsFixed(2)}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.bold),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 18, color: Colors.white38),
                                onPressed: () => cart.quitar(i),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (cart.items.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.white12))),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    _SummaryRow('Subtotal', '\$${cart.subtotal.toStringAsFixed(2)}'),
                    if (cart.montoDescuento > 0)
                      _SummaryRow('Descuento', '-\$${cart.montoDescuento.toStringAsFixed(2)}', color: Colors.redAccent),
                    _SummaryRow('Total Bs', 'Bs ${cart.totalBs.toStringAsFixed(2)}', muted: true),
                    const SizedBox(height: 8),
                    _SummaryRow('TOTAL A COBRAR', '\$${cart.total.toStringAsFixed(2)}', bold: true),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: AppColors.surface,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
                          builder: (_) => const PaymentMethodSheet(),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.fuchsia,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        '💵 COBRAR \$${cart.total.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  final int qty;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _QtyStepper({required this.qty, required this.onDecrement, required this.onIncrement});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stepBtn(Icons.remove, onDecrement),
        SizedBox(width: 24, child: Text('$qty', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white))),
        _stepBtn(Icons.add, onIncrement),
      ],
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 14, color: AppColors.fuchsia),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool muted;
  final Color? color;

  const _SummaryRow(this.label, this.value, {this.bold = false, this.muted = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: color ?? (muted ? Colors.white38 : Colors.white70), fontSize: bold ? 15 : 13, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(color: color ?? (bold ? AppColors.fuchsia : Colors.white), fontSize: bold ? 18 : 13, fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
        ],
      ),
    );
  }
}
