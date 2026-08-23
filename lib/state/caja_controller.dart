import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/cierre_caja.dart';

/// Estado de apertura/cierre de caja del turno actual.
/// El monto "esperado" se calcula como apertura + ventas del día
/// (ver CajaScreen, que combina esto con CartController.historialVentas).
class CajaController extends ChangeNotifier {
  bool estaAbierta = false;
  double montoApertura = 0;
  DateTime? fechaApertura;
  final List<CierreCaja> historialCierres = [];

  Future<void> cargar() async {
    await AppDatabase.init();
    estaAbierta = (AppDatabase.getJson('caja_abierta') as bool?) ?? false;
    montoApertura = AppDatabase.getDouble('caja_monto_apertura') ?? 0;
    final fechaMs = AppDatabase.getInt('caja_fecha_apertura');
    fechaApertura = fechaMs != null ? DateTime.fromMillisecondsSinceEpoch(fechaMs) : null;
    final json = AppDatabase.getJson('cierres_caja') as List?;
    historialCierres
      ..clear()
      ..addAll((json ?? []).map((c) => CierreCaja.fromJson(c)));
    notifyListeners();
  }

  Future<void> abrir(double montoInicial) async {
    estaAbierta = true;
    montoApertura = montoInicial;
    fechaApertura = DateTime.now();
    await AppDatabase.setJson('caja_abierta', true);
    await AppDatabase.setDouble('caja_monto_apertura', montoApertura);
    await AppDatabase.setInt('caja_fecha_apertura', fechaApertura!.millisecondsSinceEpoch);
    notifyListeners();
  }

  Future<void> cerrar({required double totalVentasDelDia, required double montoContado}) async {
    final esperado = montoApertura + totalVentasDelDia;
    final cierre = CierreCaja(
      id: 'cz${DateTime.now().millisecondsSinceEpoch}',
      fecha: DateTime.now(),
      montoApertura: montoApertura,
      totalVentas: totalVentasDelDia,
      montoEsperado: esperado,
      montoContado: montoContado,
      diferencia: montoContado - esperado,
    );
    historialCierres.insert(0, cierre);
    await AppDatabase.setJson(
      'cierres_caja',
      historialCierres.map((c) => c.toJson()).toList(),
    );

    estaAbierta = false;
    montoApertura = 0;
    fechaApertura = null;
    await AppDatabase.setJson('caja_abierta', false);
    await AppDatabase.setDouble('caja_monto_apertura', 0);
    notifyListeners();
  }
}
