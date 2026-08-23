import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/clienta.dart';
import '../../state/clientas_controller.dart';
import '../../theme/app_theme.dart';

const _formas = ['Almendra', 'Cuadrada', 'Redonda', 'Coffin', 'Ovalada'];
const _largos = ['Corta', 'Media', 'Larga', 'Extra larga'];

class ClientaFormSheet extends StatefulWidget {
  final Clienta? clienta;
  const ClientaFormSheet({super.key, this.clienta});

  @override
  State<ClientaFormSheet> createState() => _ClientaFormSheetState();
}

class _ClientaFormSheetState extends State<ClientaFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _telefonoCtrl;
  late final TextEditingController _nacimientoCtrl;
  late final TextEditingController _colorCtrl;
  late final TextEditingController _notasCtrl;
  late String _formaFav;
  late String _largoFav;

  bool get _esEdicion => widget.clienta != null;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.clienta?.nombre ?? '');
    _telefonoCtrl = TextEditingController(text: widget.clienta?.telefono ?? '');
    _nacimientoCtrl = TextEditingController(text: widget.clienta?.nacimiento ?? '');
    _colorCtrl = TextEditingController(text: widget.clienta?.colorFav ?? '');
    _notasCtrl = TextEditingController(text: widget.clienta?.notas ?? '');
    _formaFav = widget.clienta?.formaFav ?? 'Almendra';
    _largoFav = widget.clienta?.largoFav ?? 'Media';
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _telefonoCtrl.dispose();
    _nacimientoCtrl.dispose();
    _colorCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = context.read<ClientasController>();
    final clienta = Clienta(
      id: widget.clienta?.id ?? 'c${DateTime.now().millisecondsSinceEpoch}',
      nombre: _nombreCtrl.text.trim(),
      telefono: _telefonoCtrl.text.trim(),
      nacimiento: _nacimientoCtrl.text.trim(),
      formaFav: _formaFav,
      largoFav: _largoFav,
      colorFav: _colorCtrl.text.trim(),
      notas: _notasCtrl.text.trim(),
    );
    await controller.guardar(clienta);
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
                Text(_esEdicion ? 'Editar clienta' : 'Nueva clienta', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombreCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Escribe el nombre' : null,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _telefonoCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Teléfono'),
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _nacimientoCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Cumpleaños', hintText: 'DD/MM'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _formaFav,
                        dropdownColor: AppColors.surfaceLight,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Forma favorita'),
                        items: _formas.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                        onChanged: (v) => setState(() => _formaFav = v ?? _formaFav),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _largoFav,
                        dropdownColor: AppColors.surfaceLight,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Largo favorito'),
                        items: _largos.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                        onChanged: (v) => setState(() => _largoFav = v ?? _largoFav),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _colorCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Color favorito'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notasCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Notas (alergias, preferencias, etc.)'),
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.fuchsia, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: _guardar,
                    child: Text(_esEdicion ? 'Guardar cambios' : 'Agregar clienta'),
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
