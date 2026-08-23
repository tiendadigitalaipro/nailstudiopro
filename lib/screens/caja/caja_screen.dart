import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/caja_controller.dart';
import '../../state/cart_controller.dart';
import '../../theme/app_theme.dart';

class CajaScreen extends StatelessWidget {
  const CajaScreen({super.key});

  bool _esHoy(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  void _abrirCaja(BuildContext context) {
    final montoCtrl = TextEditingController(text: '0');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apertura de caja',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: montoCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Monto inicial en caja (\$)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.fuchsia,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    final monto =
                        double.tryParse(montoCtrl.text.trim().replaceAll(',', '.')) ?? 0;
                    context.read<CajaController>().abrir(monto);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Abrir caja'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _cerrarCaja(BuildContext context, double ventasHoy) {
    final montoCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final caja = context.read<CajaController>();
        final esperado = caja.montoApertura + ventasHoy;
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cierre de caja',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                _FilaResumen('Apertura', '\$${caja.montoApertura.toStringAsFixed(2)}'),
                _FilaResumen('Ventas de hoy', '\$${ventasHoy.toStringAsFixed(2)}'),
                _FilaResumen('Esperado en caja', '\$${esperado.toStringAsFixed(2)}', destacado: true),
                const SizedBox(height: 16),
                TextField(
                  controller: montoCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Monto contado en caja (\$)'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  autofocus: true,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.fuchsia,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      final contado =
                          double.tryParse(montoCtrl.text.trim().replaceAll(',', '.')) ?? 0;
                      context.read<CajaController>().cerrar(
                            totalVentasDelDia: ventasHoy,
                            montoContado: contado,
                          );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Cerrar caja'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final caja = context.watch<CajaController>();
    final ventas = context.watch<CartController>().historialVentas;
    final ventasHoy = ventas.where((v) => _esHoy(v.fecha)).fold<double>(0, (s, v) => s + v.total);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          caja.estaAbierta ? Icons.lock_open : Icons.lock,
                          color: caja.estaAbierta ? Colors.greenAccent : Colors.white38,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          caja.estaAbierta ? 'Caja abierta' : 'Caja cerrada',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    if (caja.estaAbierta) ...[
                      const SizedBox(height: 16),
                      _FilaResumen('Apertura', '\$${caja.montoApertura.toStringAsFixed(2)}'),
                      _FilaResumen('Ventas de hoy', '\$${ventasHoy.toStringAsFixed(2)}'),
                      _FilaResumen(
                        'Esperado en caja',
                        '\$${(caja.montoApertura + ventasHoy).toStringAsFixed(2)}',
                        destacado: true,
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.fuchsia,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: caja.estaAbierta
                            ? () => _cerrarCaja(context, ventasHoy)
                            : () => _abrirCaja(context),
                        child: Text(caja.estaAbierta ? 'Cerrar caja' : 'Abrir caja'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (caja.historialCierres.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Historial de cierres',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...caja.historialCierres.map((c) => Card(
                    child: ListTile(
                      leading: Icon(
                        c.diferencia == 0
                            ? Icons.check_circle_outline
                            : (c.diferencia > 0 ? Icons.arrow_upward : Icons.arrow_downward),
                        color: c.diferencia == 0
                            ? Colors.greenAccent
                            : (c.diferencia > 0 ? Colors.blueAccent : Colors.redAccent),
                      ),
                      title: Text(
                        '${c.fecha.day}/${c.fecha.month}/${c.fecha.year} · \$${c.montoContado.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        'Esperado \$${c.montoEsperado.toStringAsFixed(2)} · Diferencia \$${c.diferencia.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilaResumen extends StatelessWidget {
  final String label;
  final String value;
  final bool destacado;
  const _FilaResumen(this.label, this.value, {this.destacado = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              color: destacado ? AppColors.fuchsia : Colors.white,
              fontWeight: destacado ? FontWeight.bold : FontWeight.normal,
              fontSize: destacado ? 15 : 13,
            ),
          ),
        ],
      ),
    );
  }
}
