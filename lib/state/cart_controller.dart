import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/cart_item.dart';
import '../models/servicio.dart';
import '../models/venta.dart';

enum TipoDescuento { ninguno, porcentaje, fijo }

/// Estado del carrito y checkout — equivalente a `_nsCart` + cobrar() de
/// nail-studio-pro.html.
class CartController extends ChangeNotifier {
  final List<CartItem> items = [];
  TipoDescuento tipoDescuento = TipoDescuento.ninguno;
  double valorDescuento = 0;
  double tasaCambio = 40;
  String? clientaId;
  int _ticketCounter = 1;
  final List<Venta> historialVentas = [];

  Future<void> cargar() async {
    await AppDatabase.init();
    _ticketCounter = AppDatabase.getInt('ticket_counter') ?? 1;
    tasaCambio = AppDatabase.getDouble('tasa') ?? 40;
    final ventasJson = AppDatabase.getJson('ventas') as List?;
    if (ventasJson != null) {
      historialVentas
        ..clear()
        ..addAll(ventasJson.map((v) => Venta.fromJson(v)));
    }
    notifyListeners();
  }

  int get ticketNumero => _ticketCounter;

  Future<void> actualizarTasa(double nuevaTasa) async {
    tasaCambio = nuevaTasa;
    await AppDatabase.setDouble('tasa', tasaCambio);
    notifyListeners();
  }

  double get subtotal => items.fold(0, (sum, i) => sum + i.total);

  double get montoDescuento {
    if (tipoDescuento == TipoDescuento.porcentaje) {
      return subtotal * valorDescuento / 100;
    } else if (tipoDescuento == TipoDescuento.fijo) {
      return valorDescuento.clamp(0, subtotal);
    }
    return 0;
  }

  double get total => subtotal - montoDescuento;

  double get totalBs => total * tasaCambio;

  void agregarServicio(Servicio s) {
    final existente = items.indexWhere((i) => i.id == s.id);
    if (existente >= 0) {
      items[existente].qty++;
    } else {
      items.add(CartItem(id: s.id, nombre: s.nombre, precio: s.precio, emoji: s.emoji));
    }
    notifyListeners();
  }

  void cambiarCantidad(int index, int delta) {
    items[index].qty += delta;
    if (items[index].qty <= 0) items.removeAt(index);
    notifyListeners();
  }

  void quitar(int index) {
    items.removeAt(index);
    notifyListeners();
  }

  void setClienta(String? id) {
    clientaId = id;
    notifyListeners();
  }

  void vaciar() {
    items.clear();
    tipoDescuento = TipoDescuento.ninguno;
    valorDescuento = 0;
    clientaId = null;
    notifyListeners();
  }

  void aplicarDescuentoPorcentaje(double pct) {
    tipoDescuento = TipoDescuento.porcentaje;
    valorDescuento = pct;
    notifyListeners();
  }

  void aplicarDescuentoFijo(double monto) {
    tipoDescuento = TipoDescuento.fijo;
    valorDescuento = monto;
    notifyListeners();
  }

  void quitarDescuento() {
    tipoDescuento = TipoDescuento.ninguno;
    valorDescuento = 0;
    notifyListeners();
  }

  Future<Venta> confirmarVenta(String metodo) async {
    final venta = Venta(
      id: 'v${DateTime.now().millisecondsSinceEpoch}',
      numero: _ticketCounter,
      items: items.map((i) => CartItem(id: i.id, nombre: i.nombre, precio: i.precio, emoji: i.emoji, qty: i.qty)).toList(),
      subtotal: subtotal,
      descuento: montoDescuento,
      total: total,
      metodo: metodo,
      clientaId: clientaId,
      fecha: DateTime.now(),
      tasa: tasaCambio,
    );

    historialVentas.add(venta);
    _ticketCounter++;

    await AppDatabase.setJson('ventas', historialVentas.map((v) => v.toJson()).toList());
    await AppDatabase.setInt('ticket_counter', _ticketCounter);

    vaciar();
    notifyListeners();
    return venta;
  }
}
