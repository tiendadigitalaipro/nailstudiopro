import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/cita.dart';
import '../services/analytics_service.dart';

class AgendaController extends ChangeNotifier {
  final List<Cita> citas = [];

  Future<void> cargar() async {
    await AppDatabase.init();
    final json = AppDatabase.getJson('citas') as List?;
    citas
      ..clear()
      ..addAll((json ?? []).map((c) => Cita.fromJson(c)));
    notifyListeners();
  }

  Future<void> _guardar() async {
    await AppDatabase.setJson('citas', citas.map((c) => c.toJson()).toList());
  }

  Future<void> guardar(Cita cita) async {
    final i = citas.indexWhere((c) => c.id == cita.id);
    if (i >= 0) {
      citas[i] = cita;
    } else {
      citas.add(cita);
      AnalyticsService.track('cita_agendada', {'es_primera_cita': citas.length == 1});
    }
    citas.sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
    await _guardar();
    notifyListeners();
  }

  Future<void> cambiarEstado(String id, EstadoCita estado) async {
    final i = citas.indexWhere((c) => c.id == id);
    if (i < 0) return;
    citas[i] = citas[i].copyWith(estado: estado);
    await _guardar();
    notifyListeners();
  }

  Future<void> eliminar(String id) async {
    citas.removeWhere((c) => c.id == id);
    await _guardar();
    notifyListeners();
  }
}
