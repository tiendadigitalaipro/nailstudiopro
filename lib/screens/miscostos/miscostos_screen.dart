import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/material_costo.dart';
import '../../state/configuracion_controller.dart';
import '../../state/materiales_costo_controller.dart';
import '../../theme/app_theme.dart';
import 'material_costo_form_sheet.dart';

class MisCostosScreen extends StatefulWidget {
  const MisCostosScreen({super.key});

  @override
  State<MisCostosScreen> createState() => _MisCostosScreenState();
}

class _MisCostosScreenState extends State<MisCostosScreen> {
  late final TextEditingController _tarifaCtrl;
  final _metaCtrl = TextEditingController(text: '500');
  final _diasCtrl = TextEditingController(text: '24');
  final _horasCtrl = TextEditingController(text: '8');
  String? _catFiltro;

  @override
  void initState() {
    super.initState();
    _tarifaCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _tarifaCtrl.dispose();
    _metaCtrl.dispose();
    _diasCtrl.dispose();
    _horasCtrl.dispose();
    super.dispose();
  }

  double get _tarifaSugerida {
    final meta = double.tryParse(_metaCtrl.text) ?? 0;
    final dias = double.tryParse(_diasCtrl.text) ?? 24;
    final horas = double.tryParse(_horasCtrl.text) ?? 8;
    if (dias <= 0 || horas <= 0) return 0;
    return meta / (dias * horas);
  }

  void _abrirFormulario(BuildContext context, {MaterialCosto? material}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => ChangeNotifierProvider.value(
        value: context.read<MaterialesCostoController>(),
        child: MaterialCostoFormSheet(material: material),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfiguracionController>();
    final materiales = context.watch<MaterialesCostoController>().materiales;
    _tarifaCtrl.text = config.config.tarifaHora.toString();
    final categorias = materiales.map((m) => m.categoria).toSet().toList()..sort();
    final filtrados = _catFiltro == null ? materiales : materiales.where((m) => m.categoria == _catFiltro).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        heroTag: 'miscostos_fab',
        backgroundColor: AppColors.fuchsia,
        foregroundColor: Colors.white,
        onPressed: () => _abrirFormulario(context),
        tooltip: 'Agregar material',
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: AppColors.surfaceLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('💳 TARIFA POR HORA', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text('\$${config.config.tarifaHora.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.fuchsia, fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 100,
                          child: TextField(
                            controller: _tarifaCtrl,
                            textAlign: TextAlign.center,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(labelText: 'USD/hora'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.save, color: AppColors.fuchsia),
                          onPressed: () {
                            final v = double.tryParse(_tarifaCtrl.text) ?? config.config.tarifaHora;
                            config.guardar(config.config.copyWith(tarifaHora: v));
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tarifa actualizada')));
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '💡 En Venezuela, la tarifa por hora se calcula según tus costos de vida. Si trabajas desde casa, considera electricidad, internet, agua y depreciación de equipos.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('🧮 Calculadora rápida de tarifa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _CalcField(label: 'Ganancia mensual (\$)', controller: _metaCtrl, onChanged: () => setState(() {}))),
                const SizedBox(width: 8),
                Expanded(child: _CalcField(label: 'Días/mes', controller: _diasCtrl, onChanged: () => setState(() {}))),
                const SizedBox(width: 8),
                Expanded(child: _CalcField(label: 'Horas/día', controller: _horasCtrl, onChanged: () => setState(() {}))),
              ],
            ),
            const SizedBox(height: 8),
            Text('Tu tarifa sugerida: \$${_tarifaSugerida.toStringAsFixed(2)}/hora', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Catálogo de materiales', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 8),
            if (categorias.isNotEmpty)
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _CatTab(label: 'Todos', selected: _catFiltro == null, onTap: () => setState(() => _catFiltro = null)),
                    for (final c in categorias)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _CatTab(label: c, selected: _catFiltro == c, onTap: () => setState(() => _catFiltro = c)),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            if (filtrados.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Center(child: Text('Sin materiales en esta categoría', style: TextStyle(color: Colors.white38))),
              )
            else
              ...filtrados.map((m) => Card(
                    child: ListTile(
                      onTap: () => _abrirFormulario(context, material: m),
                      title: Text(m.nombre, style: const TextStyle(color: Colors.white)),
                      subtitle: Text(
                        '${m.categoria} · Rinde ${m.rendimiento} clientas · Restan ${m.restantes}',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      trailing: Text('\$${m.costoPorClienta.toStringAsFixed(2)}/clienta', style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.bold)),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class _CalcField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  const _CalcField({required this.label, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(fontSize: 11)),
      onChanged: (_) => onChanged(),
    );
  }
}

class _CatTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CatTab({required this.label, required this.selected, required this.onTap});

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
