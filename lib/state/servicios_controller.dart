import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/servicio.dart';

class ServiciosController extends ChangeNotifier {
  final List<Servicio> servicios = [];

  Future<void> cargar() async {
    await AppDatabase.init();
    final json = AppDatabase.getJson('servicios') as List?;
    servicios
      ..clear()
      ..addAll((json ?? []).map((s) => Servicio.fromJson(s)));
    notifyListeners();
  }

  Future<void> _guardar() async {
    await AppDatabase.setJson('servicios', servicios.map((s) => s.toJson()).toList());
  }

  List<String> get categorias =>
      servicios.map((s) => s.cat).where((c) => c.isNotEmpty).toSet().toList()..sort();

  Future<void> guardar(Servicio servicio) async {
    final i = servicios.indexWhere((s) => s.id == servicio.id);
    if (i >= 0) {
      servicios[i] = servicio;
    } else {
      servicios.add(servicio);
    }
    await _guardar();
    notifyListeners();
  }

  Future<void> eliminar(String id) async {
    servicios.removeWhere((s) => s.id == id);
    await _guardar();
    notifyListeners();
  }
}
