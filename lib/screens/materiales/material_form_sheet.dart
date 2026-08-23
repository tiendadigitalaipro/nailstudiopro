import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/material.dart' as m;
import '../../state/materiales_controller.dart';
import '../../theme/app_theme.dart';

const _categorias = ['Polvos Acrilicos', 'Gel', 'Decoraciones', 'Herramientas', 'Consumibles', 'Otros'];

class MaterialFormSheet extends StatefulWidget {
  final m.MaterialItem? material;
  const MaterialFormSheet({super.key, this.material});

  @override
  State<MaterialFormSheet> createState() => _MaterialFormSheetState();
}

class _MaterialFormSheetState extends State<MaterialFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _stockMinCtrl;
  late final TextEditingController _unidadCtrl;
  late final TextEditingController _costoCtrl;
  late String _cat;

  bool get _esEdicion => widget.material != null;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.material?.nombre ?? '');
    _stockCtrl = TextEditingController(text: widget.material?.stock.toString() ?? '0');
    _stockMinCtrl = TextEditingController(text: widget.material?.stockMin.toString() ?? '2');
    _unidadCtrl = TextEditingController(text: widget.material?.unidad ?? 'Unidad');
    _costoCtrl = TextEditingController(text: widget.material?.costo.toString() ?? '');
    _cat = widget.material?.cat ?? _categorias.first;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _stockCtrl.dispose();
    _stockMinCtrl.dispose();
    _unidadCtrl.dispose();
    _costoCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = context.read<MaterialesController>();
    final material = m.MaterialItem(
      id: widget.material?.id ?? 'mat${DateTime.now().millisecondsSinceEpoch}',
      nombre: _nombreCtrl.text.trim(),
      cat: _cat,
      stock: double.tryParse(_stockCtrl.text.trim().replaceAll(',', '.')) ?? 0,
      stockMin: double.tryParse(_stockMinCtrl.text.trim().replaceAll(',', '.')) ?? 2,
      unidad: _unidadCtrl.text.trim().isEmpty ? 'Unidad' : _unidadCtrl.text.trim(),
      costo: double.tryParse(_costoCtrl.text.trim().replaceAll(',', '.')) ?? 0,
    );
    await controller.guardar(material);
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
                Text(_esEdicion ? 'Editar material' : 'Nuevo material', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombreCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Escribe el nombre' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _cat,
                  dropdownColor: AppColors.surfaceLight,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _cat = v ?? _cat),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Stock'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stockMinCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Stock mínimo'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _unidadCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Unidad'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _costoCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Costo (\$)'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.fuchsia, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: _guardar,
                    child: Text(_esEdicion ? 'Guardar cambios' : 'Agregar material'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
