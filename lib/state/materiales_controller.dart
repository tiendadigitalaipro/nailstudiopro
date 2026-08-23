import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/material.dart';

class MaterialesController extends ChangeNotifier {
  final List<MaterialItem> materiales = [];

  Future<void> cargar() async {
    await AppDatabase.init();
    final json = AppDatabase.getJson('materiales') as List?;
    materiales
      ..clear()
      ..addAll((json ?? []).map((m) => MaterialItem.fromJson(m)));
    notifyListeners();
  }

  Future<void> _guardar() async {
    await AppDatabase.setJson('materiales', materiales.map((m) => m.toJson()).toList());
  }

  List<MaterialItem> get stockBajo => materiales.where((m) => m.stockBajo).toList();

  Future<void> guardar(MaterialItem material) async {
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
