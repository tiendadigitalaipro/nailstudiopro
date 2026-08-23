import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/presupuesto.dart';
import '../../state/clientas_controller.dart';
import '../../state/configuracion_controller.dart';
import '../../state/materiales_costo_controller.dart';
import '../../state/presupuesto_controller.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency.dart';
import '../../utils/presupuesto_calculadora.dart';

class PresupuestoScreen extends StatefulWidget {
  const PresupuestoScreen({super.key});

  @override
  State<PresupuestoScreen> createState() => _PresupuestoScreenState();
}

class _PresupuestoScreenState extends State<PresupuestoScreen> {
  String _tipoServicio = 'acrilicas';
  String _sistema = 'completo';
  String _largo = 'M';
  String _forma = 'cuadrada';
  final Set<String> _extras = {};
  final Map<String, double> _materialesSeleccionados = {};
  double _margen = 30;
  String? _clientaId;
  final _nombreNuevoCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();

  @override
  void dispose() {
    _nombreNuevoCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfiguracionController>().config;
    final clientas = context.watch<ClientasController>().clientas;
    final catalogoMateriales = context.watch<MaterialesCostoController>().materiales;

    final resultado = calcularPresupuesto(
      tipoServicio: _tipoServicio,
      sistema: _sistema,
      largo: _largo,
      forma: _forma,
      extrasSeleccionados: _extras.toList(),
      materialesSeleccionados: _materialesSeleccionados.entries.map((e) => MaterialSeleccionado(e.key, e.value)).toList(),
      catalogoMateriales: catalogoMateriales,
      tarifaHora: config.tarifaHora,
      margenPct: _margen,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tipo de servicio', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _tipoServicio,
              dropdownColor: AppColors.surfaceLight,
              style: const TextStyle(color: Colors.white),
              items: kPreciosServicio.keys.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
              onChanged: (v) => setState(() => _tipoServicio = v ?? _tipoServicio),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _sistema,
              dropdownColor: AppColors.surfaceLight,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Sistema'),
              items: const [
                DropdownMenuItem(value: 'completo', child: Text('Set completo')),
                DropdownMenuItem(value: 'media', child: Text('Media set')),
                DropdownMenuItem(value: 'retoque', child: Text('Retoque')),
              ],
              onChanged: (v) => setState(() => _sistema = v ?? _sistema),
            ),
            const SizedBox(height: 16),
            const Text('Largo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: kModLargo.keys.map((l) {
                final activo = l == _largo;
                return ChoiceChip(
                  label: Text(l),
                  selected: activo,
                  onSelected: (_) => setState(() => _largo = l),
                  selectedColor: AppColors.fuchsia.withValues(alpha: 0.25),
                  backgroundColor: AppColors.surfaceLight,
                  labelStyle: TextStyle(color: activo ? AppColors.fuchsia : Colors.white70),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Forma', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kModForma.keys.map((f) {
                final activo = f == _forma;
                return ChoiceChip(
                  label: Text(f),
                  selected: activo,
                  onSelected: (_) => setState(() => _forma = f),
                  selectedColor: AppColors.fuchsia.withValues(alpha: 0.25),
                  backgroundColor: AppColors.surfaceLight,
                  labelStyle: TextStyle(color: activo ? AppColors.fuchsia : Colors.white70),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Extras / diseños', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kExtras.map((e) {
                final activo = _extras.contains(e.id);
                return FilterChip(
                  label: Text('${e.nombre} +\$${e.precio.toStringAsFixed(2)}'),
                  selected: activo,
                  onSelected: (v) => setState(() => v ? _extras.add(e.id) : _extras.remove(e.id)),
                  selectedColor: AppColors.fuchsia.withValues(alpha: 0.25),
                  backgroundColor: AppColors.surfaceLight,
                  labelStyle: TextStyle(color: activo ? AppColors.fuchsia : Colors.white70, fontSize: 12),
                );
              }).toList(),
            ),
            if (catalogoMateriales.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Materiales usados (opcional)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...catalogoMateriales.map((m) {
                final activo = _materialesSeleccionados.containsKey(m.id);
                return CheckboxListTile(
                  value: activo,
                  activeColor: AppColors.fuchsia,
                  contentPadding: EdgeInsets.zero,
                  title: Text(m.nombre, style: const TextStyle(color: Colors.white, fontSize: 14)),
                  subtitle: Text('\$${m.costoPorClienta.toStringAsFixed(2)}/uso', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _materialesSeleccionados[m.id] = 1;
                    } else {
                      _materialesSeleccionados.remove(m.id);
                    }
                  }),
                );
              }),
            ],
            const SizedBox(height: 16),
            const Text('Margen de ganancia (%)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            Slider(
              value: _margen,
              min: 0,
              max: 100,
              divisions: 20,
              activeColor: AppColors.fuchsia,
              label: '${_margen.round()}%',
              onChanged: (v) => setState(() => _margen = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: _clientaId,
              dropdownColor: AppColors.surfaceLight,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Clienta (opcional)'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Cliente nuevo')),
                ...clientas.map((c) => DropdownMenuItem(value: c.id, child: Text(c.nombre))),
              ],
              onChanged: (v) => setState(() => _clientaId = v),
            ),
            if (_clientaId == null) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _nombreNuevoCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Nombre (si es cliente nueva)'),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _notasCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Notas'),
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            Card(
              color: AppColors.surfaceLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fila('Materiales', formatMoney(resultado.costoMateriales)),
                    _fila('Mano de obra', '${formatMoney(resultado.costoLabor)} (${resultado.horasEstimadas.toStringAsFixed(1)}h)'),
                    _fila('Extras', formatMoney(resultado.totalExtras)),
                    const Divider(color: Colors.white12),
                    _fila('Subtotal', formatMoney(resultado.subtotal)),
                    const SizedBox(height: 8),
                    _fila('TOTAL SUGERIDO', formatMoney(resultado.totalConMargen), destacado: true),
                    Text('≈ ${formatBs(resultado.totalConMargen, config.tasa)}', style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.fuchsia, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () async {
                  final clienta = _clientaId != null ? clientas.where((c) => c.id == _clientaId) : const Iterable.empty();
                  final nombreCliente = clienta.isNotEmpty ? clienta.first.nombre : (_nombreNuevoCtrl.text.trim().isEmpty ? 'Cliente nuevo' : _nombreNuevoCtrl.text.trim());
                  await context.read<PresupuestoController>().guardar(Presupuesto(
                        id: 'ppto${DateTime.now().millisecondsSinceEpoch}',
                        clientaId: _clientaId,
                        clientaNombre: nombreCliente,
                        tipoServicio: _tipoServicio,
                        sistema: _sistema,
                        largo: _largo,
                        forma: _forma,
                        extras: _extras.toList(),
                        precioBase: resultado.precioBase,
                        costoMateriales: resultado.costoMateriales,
                        costoLabor: resultado.costoLabor,
                        totalExtras: resultado.totalExtras,
                        subtotal: resultado.subtotal,
                        margen: resultado.margen,
                        totalConMargen: resultado.totalConMargen,
                        horasEstimadas: resultado.horasEstimadas,
                        notas: _notasCtrl.text.trim(),
                        fecha: DateTime.now(),
                      ));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Presupuesto guardado'), backgroundColor: Colors.green));
                  }
                },
                child: const Text('💾 Guardar presupuesto', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 24),
            _HistorialPresupuestos(),
          ],
        ),
      ),
    );
  }

  Widget _fila(String label, String valor, {bool destacado = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: destacado ? Colors.white : Colors.white70, fontWeight: destacado ? FontWeight.bold : FontWeight.normal, fontSize: destacado ? 15 : 13)),
          Text(valor, style: TextStyle(color: destacado ? AppColors.fuchsia : Colors.white, fontWeight: FontWeight.bold, fontSize: destacado ? 18 : 13)),
        ],
      ),
    );
  }
}

class _HistorialPresupuestos extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final presupuestos = context.watch<PresupuestoController>().presupuestos;
    if (presupuestos.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Presupuestos guardados', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...presupuestos.take(10).map((p) => Card(
              child: ListTile(
                title: Text('${p.clientaNombre} · \$${p.totalConMargen.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
                subtitle: Text('${p.tipoServicio} · ${p.fecha.day}/${p.fecha.month}/${p.fecha.year}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white38),
                  onPressed: () => context.read<PresupuestoController>().eliminar(p.id),
                ),
              ),
            )),
      ],
    );
  }
}
