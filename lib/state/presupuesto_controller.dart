import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/presupuesto.dart';

class PresupuestoController extends ChangeNotifier {
  final List<Presupuesto> presupuestos = [];

  Future<void> cargar() async {
    await AppDatabase.init();
    final json = AppDatabase.getJson('presupuestos') as List?;
    presupuestos
      ..clear()
      ..addAll((json ?? []).map((p) => Presupuesto.fromJson(p)));
    notifyListeners();
  }

  Future<void> guardar(Presupuesto presupuesto) async {
    presupuestos.insert(0, presupuesto);
    await AppDatabase.setJson('presupuestos', presupuestos.map((p) => p.toJson()).toList());
    notifyListeners();
  }

  Future<void> eliminar(String id) async {
    presupuestos.removeWhere((p) => p.id == id);
    await AppDatabase.setJson('presupuestos', presupuestos.map((p) => p.toJson()).toList());
    notifyListeners();
  }
}
