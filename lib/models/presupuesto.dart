/// Presupuesto/cotización generado por el calculador de precios — guarda
/// tanto las selecciones del cliente (tipo de servicio, largo, forma,
/// extras, materiales usados) como el resultado calculado en ese momento,
/// para que quede como registro aunque cambien las tarifas después.
class Presupuesto {
  final String id;
  final String? clientaId;
  final String clientaNombre;
  final String tipoServicio;
  final String sistema;
  final String largo;
  final String forma;
  final List<String> extras;
  final double precioBase;
  final double costoMateriales;
  final double costoLabor;
  final double totalExtras;
  final double subtotal;
  final double margen;
  final double totalConMargen;
  final double horasEstimadas;
  final String notas;
  final DateTime fecha;

  const Presupuesto({
    required this.id,
    this.clientaId,
    required this.clientaNombre,
    required this.tipoServicio,
    required this.sistema,
    required this.largo,
    required this.forma,
    this.extras = const [],
    required this.precioBase,
    required this.costoMateriales,
    required this.costoLabor,
    required this.totalExtras,
    required this.subtotal,
    required this.margen,
    required this.totalConMargen,
    required this.horasEstimadas,
    this.notas = '',
    required this.fecha,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'clientaId': clientaId,
        'clientaNombre': clientaNombre,
        'tipoServicio': tipoServicio,
        'sistema': sistema,
        'largo': largo,
        'forma': forma,
        'extras': extras,
        'precioBase': precioBase,
        'costoMateriales': costoMateriales,
        'costoLabor': costoLabor,
        'totalExtras': totalExtras,
        'subtotal': subtotal,
        'margen': margen,
        'totalConMargen': totalConMargen,
        'horasEstimadas': horasEstimadas,
        'notas': notas,
        'fecha': fecha.millisecondsSinceEpoch,
      };

  factory Presupuesto.fromJson(Map<String, dynamic> json) => Presupuesto(
        id: json['id'],
        clientaId: json['clientaId'] as String?,
        clientaNombre: json['clientaNombre'] ?? '',
        tipoServicio: json['tipoServicio'] ?? '',
        sistema: json['sistema'] ?? '',
        largo: json['largo'] ?? '',
        forma: json['forma'] ?? '',
        extras: (json['extras'] as List?)?.map((e) => e.toString()).toList() ?? [],
        precioBase: (json['precioBase'] as num?)?.toDouble() ?? 0,
        costoMateriales: (json['costoMateriales'] as num?)?.toDouble() ?? 0,
        costoLabor: (json['costoLabor'] as num?)?.toDouble() ?? 0,
        totalExtras: (json['totalExtras'] as num?)?.toDouble() ?? 0,
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
        margen: (json['margen'] as num?)?.toDouble() ?? 30,
        totalConMargen: (json['totalConMargen'] as num?)?.toDouble() ?? 0,
        horasEstimadas: (json['horasEstimadas'] as num?)?.toDouble() ?? 0,
        notas: json['notas'] ?? '',
        fecha: DateTime.fromMillisecondsSinceEpoch(json['fecha'] ?? DateTime.now().millisecondsSinceEpoch),
      );
}
