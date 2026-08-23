import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/material_costo.dart';
import '../../state/materiales_costo_controller.dart';
import '../../theme/app_theme.dart';

const _categorias = ['Polvos', 'Gel', 'Decoraciones', 'Herramientas', 'Consumibles', 'Otros'];

class MaterialCostoFormSheet extends StatefulWidget {
  final MaterialCosto? material;
  const MaterialCostoFormSheet({super.key, this.material});

  @override
  State<MaterialCostoFormSheet> createState() => _MaterialCostoFormSheetState();
}

class _MaterialCostoFormSheetState extends State<MaterialCostoFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _unidadCtrl;
  late final TextEditingController _rendimientoCtrl;
  late final TextEditingController _restantesCtrl;
  late String _categoria;

  bool get _esEdicion => widget.material != null;
  double get _preview {
    final precio = double.tryParse(_precioCtrl.text) ?? 0;
    final rend = int.tryParse(_rendimientoCtrl.text) ?? 1;
    return rend > 0 ? precio / rend : 0;
  }

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.material?.nombre ?? '');
    _precioCtrl = TextEditingController(text: widget.material?.precio.toString() ?? '');
    _unidadCtrl = TextEditingController(text: widget.material?.unidad ?? 'unidad');
    _rendimientoCtrl = TextEditingController(text: widget.material?.rendimiento.toString() ?? '');
    _restantesCtrl = TextEditingController(text: widget.material?.restantes.toString() ?? '');
    _categoria = widget.material?.categoria ?? _categorias.first;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _unidadCtrl.dispose();
    _rendimientoCtrl.dispose();
    _restantesCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = context.read<MaterialesCostoController>();
    final rendimiento = int.tryParse(_rendimientoCtrl.text) ?? 1;
    final restantes = _restantesCtrl.text.trim().isEmpty ? rendimiento : (int.tryParse(_restantesCtrl.text) ?? rendimiento);
    final material = MaterialCosto(
      id: widget.material?.id ?? 'mc${DateTime.now().millisecondsSinceEpoch}',
      nombre: _nombreCtrl.text.trim(),
      categoria: _categoria,
      precio: double.tryParse(_precioCtrl.text) ?? 0,
      unidad: _unidadCtrl.text.trim().isEmpty ? 'unidad' : _unidadCtrl.text.trim(),
      rendimiento: rendimiento,
      restantes: restantes,
    );
    await controller.guardar(material);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _eliminar() async {
    await context.read<MaterialesCostoController>().eliminar(widget.material!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_esEdicion ? '✏️ Editar Material' : '➕ Agregar Material', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombreCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Escribe el nombre' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _categoria,
                  dropdownColor: AppColors.surfaceLight,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _categoria = v ?? _categoria),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _precioCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Precio (\$) *'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          if (n == null || n <= 0) return 'Precio inválido';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _unidadCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Unidad'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _rendimientoCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Rinde (clientas) *'),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Requerido' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _restantesCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Usos restantes'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(8)),
                  child: Text('Costo por clienta: \$${_preview.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (_esEdicion)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _eliminar,
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent)),
                          child: const Text('Eliminar'),
                        ),
                      ),
                    if (_esEdicion) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.fuchsia, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                        onPressed: _guardar,
                        child: const Text('Guardar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
