import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/servicio.dart';
import '../../state/servicios_controller.dart';
import '../../theme/app_theme.dart';

class ServicioFormSheet extends StatefulWidget {
  final Servicio? servicio;
  const ServicioFormSheet({super.key, this.servicio});

  @override
  State<ServicioFormSheet> createState() => _ServicioFormSheetState();
}

class _ServicioFormSheetState extends State<ServicioFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emojiCtrl;
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _catCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _duracionCtrl;
  late final TextEditingController _descCtrl;

  bool get _esEdicion => widget.servicio != null;

  @override
  void initState() {
    super.initState();
    _emojiCtrl = TextEditingController(text: widget.servicio?.emoji ?? '💅');
    _nombreCtrl = TextEditingController(text: widget.servicio?.nombre ?? '');
    _catCtrl = TextEditingController(text: widget.servicio?.cat ?? '');
    _precioCtrl = TextEditingController(text: widget.servicio != null ? widget.servicio!.precio.toStringAsFixed(2) : '');
    _duracionCtrl = TextEditingController(text: widget.servicio?.duracion.toString() ?? '60');
    _descCtrl = TextEditingController(text: widget.servicio?.desc ?? '');
  }

  @override
  void dispose() {
    _emojiCtrl.dispose();
    _nombreCtrl.dispose();
    _catCtrl.dispose();
    _precioCtrl.dispose();
    _duracionCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = context.read<ServiciosController>();
    final servicio = Servicio(
      id: widget.servicio?.id ?? 's${DateTime.now().millisecondsSinceEpoch}',
      emoji: _emojiCtrl.text.trim().isEmpty ? '💅' : _emojiCtrl.text.trim(),
      nombre: _nombreCtrl.text.trim(),
      cat: _catCtrl.text.trim(),
      precio: double.tryParse(_precioCtrl.text.trim().replaceAll(',', '.')) ?? 0,
      duracion: int.tryParse(_duracionCtrl.text.trim()) ?? 60,
      desc: _descCtrl.text.trim(),
    );
    await controller.guardar(servicio);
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
                Text(_esEdicion ? 'Editar servicio' : 'Nuevo servicio', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    SizedBox(
                      width: 70,
                      child: TextFormField(
                        controller: _emojiCtrl,
                        style: const TextStyle(color: Colors.white, fontSize: 20),
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(labelText: 'Emoji'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _nombreCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Nombre del servicio *'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Escribe el nombre' : null,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _catCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Categoría'),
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
                        validator: (v) {
                          final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                          if (n == null || n <= 0) return 'Precio inválido';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _duracionCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Duración (min)'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Descripción (opcional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.fuchsia, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: _guardar,
                    child: Text(_esEdicion ? 'Guardar cambios' : 'Agregar servicio'),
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
