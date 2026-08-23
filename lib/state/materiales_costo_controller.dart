import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/material_costo.dart';

/// Catálogo de "Mis Costos" — separado del inventario general de
/// Materiales, usado por el calculador de tarifa y de presupuestos.
class MaterialesCostoController extends ChangeNotifier {
  final List<MaterialCosto> materiales = [];

  Future<void> cargar() async {
    await AppDatabase.init();
    final json = AppDatabase.getJson('materiales_costos') as List?;
    materiales
      ..clear()
      ..addAll((json ?? []).map((m) => MaterialCosto.fromJson(m)));
    notifyListeners();
  }

  Future<void> _guardar() async {
    await AppDatabase.setJson('materiales_costos', materiales.map((m) => m.toJson()).toList());
  }

  Future<void> guardar(MaterialCosto material) async {
    final i = materiales.indexWhere((m) => m.id == material.id);
    if (i >= 0) {
      materiales[i] = material;
    } else {
      materiales.add(material);
    }
    await _guardar();
    notifyListeners();
  }

  Future<void> eliminar(String id) async {
    materiales.removeWhere((m) => m.id == id);
    await _guardar();
    notifyListeners();
  }
}
