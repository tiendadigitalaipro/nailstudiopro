import '../models/material_costo.dart';

/// Tablas de referencia del calculador de precios — portadas tal cual del
/// original (PRECIOS_SERVICIO, MOD_LARGO, MOD_FORMA, HORAS_SERVICIO,
/// HORAS_EXTRAS, EXTRAS_LIST de nail-studio-pro.html).
class ExtraServicio {
  final String id;
  final String nombre;
  final double precio;
  const ExtraServicio(this.id, this.nombre, this.precio);
}

const kPreciosServicio = {
  'acrilicas': 15.0, 'gel': 15.0, 'encapsulado': 18.0, 'polygel': 18.0,
  'relleno': 10.0, 'natural': 8.0, 'retiro': 5.0,
};

const kHorasServicio = {
  'acrilicas': 2.5, 'gel': 2.0, 'encapsulado': 2.5, 'polygel': 2.0,
  'relleno': 1.5, 'natural': 1.5, 'retiro': 0.75,
};

const kModLargo = {'S': 1.0, 'M': 1.15, 'L': 1.30, 'XL': 1.50};
const kModForma = {'cuadrada': 1.0, 'redonda': 1.0, 'coffin': 1.20, 'almendra': 1.15, 'ovalada': 1.05};

const kExtras = [
  ExtraServicio('cristales', 'Cristales regulares', 2),
  ExtraServicio('swarovski', 'Swarovski', 5),
  ExtraServicio('chrome', 'Efecto Espejo/Chrome', 3),
  ExtraServicio('humo', 'Efecto Humo', 4),
  ExtraServicio('dibujo', 'Dibujo a mano', 5),
  ExtraServicio('franjas', 'Franjas', 2),
  ExtraServicio('pepita', 'Pepita/Confetti', 1.5),
  ExtraServicio('charms', 'Charms', 3),
  ExtraServicio('ombre', 'Ombre/Baby Boomer', 3),
  ExtraServicio('3d', 'Diseño en 3D', 6),
  ExtraServicio('stickers', 'Pegatinas/Stickers', 1),
  ExtraServicio('bullon', 'Bullón', 2),
  ExtraServicio('fluorescente', 'Fluorescente/UV', 2),
  ExtraServicio('cuticulas', 'Retoque de cutículas', 1),
  ExtraServicio('rusa', 'Manicura rusa', 2),
];

const kHorasExtras = {
  'cristales': 0.15, 'swarovski': 0.15, 'chrome': 0.15, 'humo': 0.15,
  'dibujo': 0.3, 'franjas': 0.15, 'pepita': 0.1, 'charms': 0.1,
  'ombre': 0.2, '3d': 0.3, 'stickers': 0.1, 'bullon': 0.1,
  'fluorescente': 0.1, 'cuticulas': 0.1, 'rusa': 0.15,
};

class ResultadoPresupuesto {
  final double precioBase;
  final double costoMateriales;
  final double costoLabor;
  final double totalExtras;
  final double subtotal;
  final double margen;
  final double totalConMargen;
  final double horasEstimadas;

  const ResultadoPresupuesto({
    required this.precioBase,
    required this.costoMateriales,
    required this.costoLabor,
    required this.totalExtras,
    required this.subtotal,
    required this.margen,
    required this.totalConMargen,
    required this.horasEstimadas,
  });
}

/// Selección manual de materiales (id + cantidad de usos) en vez de la
/// auto-selección por MATS_POR_SERVICIO del original — evita depender de
/// IDs de materiales fijos que el usuario tendría que recrear exactamente.
class MaterialSeleccionado {
  final String materialId;
  final double cantidad;
  const MaterialSeleccionado(this.materialId, this.cantidad);
}

ResultadoPresupuesto calcularPresupuesto({
  required String tipoServicio,
  required String sistema,
  required String largo,
  required String forma,
  required List<String> extrasSeleccionados,
  required List<MaterialSeleccionado> materialesSeleccionados,
  required List<MaterialCosto> catalogoMateriales,
  required double tarifaHora,
  required double margenPct,
}) {
  final precioBase = kPreciosServicio[tipoServicio] ?? 0;
  final modLargo = kModLargo[largo] ?? 1.0;
  final modForma = kModForma[forma] ?? 1.0;
  final modSistema = sistema == 'completo' ? 1.0 : (sistema == 'media' ? 0.7 : 0.5);

  var totalExtras = 0.0;
  for (final id in extrasSeleccionados) {
    final ex = kExtras.where((e) => e.id == id);
    if (ex.isNotEmpty) totalExtras += ex.first.precio;
  }

  var costoMateriales = 0.0;
  for (final sel in materialesSeleccionados) {
    final mats = catalogoMateriales.where((m) => m.id == sel.materialId);
    if (mats.isNotEmpty && mats.first.rendimiento > 0) {
      costoMateriales += mats.first.costoPorClienta * sel.cantidad;
    }
  }

  var horasEstimadas = kHorasServicio[tipoServicio] ?? 2.0;
  for (final id in extrasSeleccionados) {
    horasEstimadas += kHorasExtras[id] ?? 0;
  }

  final costoLabor = horasEstimadas * tarifaHora;
  final subtotal = precioBase * modLargo * modForma * modSistema + costoMateriales + costoLabor + totalExtras;
  final totalConMargen = subtotal * (1 + margenPct / 100);

  return ResultadoPresupuesto(
    precioBase: precioBase,
    costoMateriales: costoMateriales,
    costoLabor: costoLabor,
    totalExtras: totalExtras,
    subtotal: subtotal,
    margen: margenPct,
    totalConMargen: totalConMargen,
    horasEstimadas: horasEstimadas,
  );
}
