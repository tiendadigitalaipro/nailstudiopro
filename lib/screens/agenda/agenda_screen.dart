import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/cita.dart';
import '../../state/agenda_controller.dart';
import '../../state/clientas_controller.dart';
import '../../state/servicios_controller.dart';
import '../../theme/app_theme.dart';
import 'cita_form_sheet.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  void _abrirFormulario(BuildContext context, {Cita? cita}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => ChangeNotifierProvider.value(
        value: context.read<AgendaController>(),
        child: CitaFormSheet(cita: cita),
      ),
    );
  }

  Color _colorEstado(EstadoCita e) {
    switch (e) {
      case EstadoCita.pendiente:
        return AppColors.fuchsia;
      case EstadoCita.completada:
        return Colors.greenAccent;
      case EstadoCita.cancelada:
        return Colors.redAccent;
    }
  }

  String _labelEstado(EstadoCita e) {
    switch (e) {
      case EstadoCita.pendiente:
        return 'Pendiente';
      case EstadoCita.completada:
        return 'Completada';
      case EstadoCita.cancelada:
        return 'Cancelada';
    }
  }

  String _formatFecha(DateTime d) {
    const meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    return '${d.day} ${meses[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final citas = context.watch<AgendaController>().citas;
    final clientas = context.watch<ClientasController>().clientas;
    final servicios = context.watch<ServiciosController>().servicios;
    final ordenadas = [...citas]..sort((a, b) => a.fechaHora.compareTo(b.fechaHora));

    final grupos = <String, List<Cita>>{};
    for (final c in ordenadas) {
      grupos.putIfAbsent(_formatFecha(c.fechaHora), () => []).add(c);
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        heroTag: 'agenda_fab',
        backgroundColor: AppColors.fuchsia,
        foregroundColor: Colors.white,
        onPressed: () => _abrirFormulario(context),
        tooltip: 'Nueva cita',
        child: const Icon(Icons.add),
      ),
      body: citas.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_month, size: 56, color: Colors.white24),
                    const SizedBox(height: 12),
                    const Text('No hay citas agendadas.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                    const SizedBox(height: 4),
                    const Text('Toca el botón + para agendar la primera.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: grupos.entries.expand((entry) {
                return [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(entry.key, style: const TextStyle(color: AppColors.fuchsia, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  ...entry.value.map((c) {
                    final cliente = clientas.where((cl) => cl.id == c.clientaId);
                    final servicio = servicios.where((s) => s.id == c.servicioId);
                    final nombreCliente = cliente.isNotEmpty ? cliente.first.nombre : 'Clienta eliminada';
                    final nombreServicio = servicio.isNotEmpty ? '${servicio.first.emoji} ${servicio.first.nombre}' : 'Servicio eliminado';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        onTap: () => _abrirFormulario(context, cita: c),
                        leading: CircleAvatar(
                          backgroundColor: _colorEstado(c.estado).withValues(alpha: 0.15),
                          child: Text(
                            '${c.fechaHora.hour.toString().padLeft(2, '0')}:${c.fechaHora.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(color: _colorEstado(c.estado), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(nombreCliente, style: const TextStyle(color: Colors.white)),
                        subtitle: Text(
                          '$nombreServicio${c.tecnica.isNotEmpty ? ' · ${c.tecnica}' : ''}',
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: PopupMenuButton<EstadoCita>(
                          icon: Icon(Icons.more_vert, color: _colorEstado(c.estado)),
                          color: AppColors.surfaceLight,
                          onSelected: (estado) {
                            if (estado == c.estado) return;
                            context.read<AgendaController>().cambiarEstado(c.id, estado);
                          },
                          itemBuilder: (ctx) => [
                            for (final e in EstadoCita.values)
                              PopupMenuItem(
                                value: e,
                                child: Text(_labelEstado(e), style: TextStyle(color: e == c.estado ? AppColors.fuchsia : Colors.white)),
                              ),
                            PopupMenuItem(
                              onTap: () => context.read<AgendaController>().eliminar(c.id),
                              child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ];
              }).toList(),
            ),
    );
  }
}
