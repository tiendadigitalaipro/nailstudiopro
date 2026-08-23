import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/clienta.dart';

class ClientasController extends ChangeNotifier {
  final List<Clienta> clientas = [];

  Future<void> cargar() async {
    await AppDatabase.init();
    final json = AppDatabase.getJson('clientas') as List?;
    clientas
      ..clear()
      ..addAll((json ?? []).map((c) => Clienta.fromJson(c)));
    notifyListeners();
  }

  Future<void> _guardar() async {
    await AppDatabase.setJson('clientas', clientas.map((c) => c.toJson()).toList());
  }

  Clienta? porId(String id) {
    final i = clientas.indexWhere((c) => c.id == id);
    return i >= 0 ? clientas[i] : null;
  }

  Future<void> guardar(Clienta clienta) async {
    final i = clientas.indexWhere((c) => c.id == clienta.id);
    if (i >= 0) {
      clientas[i] = clienta;
    } else {
      clientas.add(clienta);
    }
    await _guardar();
    notifyListeners();
  }

  Future<void> eliminar(String id) async {
    clientas.removeWhere((c) => c.id == id);
    await _guardar();
    notifyListeners();
  }
}
