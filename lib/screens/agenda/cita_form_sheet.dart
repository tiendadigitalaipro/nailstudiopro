import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/cita.dart';
import '../../state/agenda_controller.dart';
import '../../state/clientas_controller.dart';
import '../../state/servicios_controller.dart';
import '../../theme/app_theme.dart';

class CitaFormSheet extends StatefulWidget {
  final Cita? cita;
  const CitaFormSheet({super.key, this.cita});

  @override
  State<CitaFormSheet> createState() => _CitaFormSheetState();
}

class _CitaFormSheetState extends State<CitaFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _notaCtrl = TextEditingController();
  final _tecnicaCtrl = TextEditingController();
  String? _clientaId;
  String? _servicioId;
  double _precio = 0;
  int _duracion = 60;
  EstadoCita _estado = EstadoCita.pendiente;
  late DateTime _fecha;
  late TimeOfDay _hora;

  @override
  void initState() {
    super.initState();
    final c = widget.cita;
    _clientaId = c?.clientaId;
    _servicioId = c?.servicioId;
    _precio = c?.precio ?? 0;
    _duracion = c?.duracion ?? 60;
    _estado = c?.estado ?? EstadoCita.pendiente;
    _notaCtrl.text = c?.nota ?? '';
    _tecnicaCtrl.text = c?.tecnica ?? '';
    _fecha = c?.fechaHora ?? DateTime.now();
    _hora = c != null ? TimeOfDay.fromDateTime(c.fechaHora) : TimeOfDay.now();
  }

  @override
  void dispose() {
    _notaCtrl.dispose();
    _tecnicaCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final resultado = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (resultado != null) setState(() => _fecha = resultado);
  }

  Future<void> _elegirHora() async {
    final resultado = await showTimePicker(context: context, initialTime: _hora);
    if (resultado != null) setState(() => _hora = resultado);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_clientaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona una clienta')));
      return;
    }
    final fechaHora = DateTime(_fecha.year, _fecha.month, _fecha.day, _hora.hour, _hora.minute);
    final cita = Cita(
      id: widget.cita?.id ?? 'cita${DateTime.now().millisecondsSinceEpoch}',
      clientaId: _clientaId!,
      servicioId: _servicioId ?? '',
      fechaHora: fechaHora,
      precio: _precio,
      duracion: _duracion,
      nota: _notaCtrl.text.trim(),
      tecnica: _tecnicaCtrl.text.trim(),
      estado: _estado,
    );
    await context.read<AgendaController>().guardar(cita);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final clientas = context.watch<ClientasController>().clientas;
    final servicios = context.watch<ServiciosController>().servicios;
    final editando = widget.cita != null;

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
                Text(editando ? 'Editar cita' : 'Nueva cita', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _clientaId,
                  dropdownColor: AppColors.surfaceLight,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Clienta *'),
                  items: clientas.map((c) => DropdownMenuItem(value: c.id, child: Text(c.nombre))).toList(),
                  onChanged: (v) => setState(() => _clientaId = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _servicioId,
                  dropdownColor: AppColors.surfaceLight,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Servicio'),
                  items: servicios.map((s) => DropdownMenuItem(value: s.id, child: Text('${s.emoji} ${s.nombre} — \$${s.precio.toStringAsFixed(2)}'))).toList(),
                  onChanged: (v) {
                    final s = servicios.where((s) => s.id == v);
                    setState(() {
                      _servicioId = v;
                      if (s.isNotEmpty) {
                        _precio = s.first.precio;
                        _duracion = s.first.duracion;
                      }
                    });
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _elegirFecha,
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text('${_fecha.day}/${_fecha.month}/${_fecha.year}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _elegirHora,
                        icon: const Icon(Icons.access_time, size: 16),
                        label: Text(_hora.format(context)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _tecnicaCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Técnica / responsable'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notaCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Nota'),
                  maxLines: 2,
                ),
                if (editando) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<EstadoCita>(
                    initialValue: _estado,
                    dropdownColor: AppColors.surfaceLight,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Estado'),
                    items: const [
                      DropdownMenuItem(value: EstadoCita.pendiente, child: Text('Pendiente')),
                      DropdownMenuItem(value: EstadoCita.completada, child: Text('Completada')),
                      DropdownMenuItem(value: EstadoCita.cancelada, child: Text('Cancelada')),
                    ],
                    onChanged: (v) => setState(() => _estado = v ?? EstadoCita.pendiente),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.fuchsia, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: _guardar,
                    child: Text(editando ? 'Guardar cambios' : 'Agendar cita'),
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
