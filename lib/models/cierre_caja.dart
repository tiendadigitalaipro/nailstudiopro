class CierreCaja {
  final String id;
  final DateTime fecha;
  final double montoApertura;
  final double totalVentas;
  final double montoEsperado;
  final double montoContado;
  final double diferencia;

  const CierreCaja({
    required this.id,
    required this.fecha,
    required this.montoApertura,
    required this.totalVentas,
    required this.montoEsperado,
    required this.montoContado,
    required this.diferencia,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fecha': fecha.millisecondsSinceEpoch,
        'montoApertura': montoApertura,
        'totalVentas': totalVentas,
        'montoEsperado': montoEsperado,
        'montoContado': montoContado,
        'diferencia': diferencia,
      };

  factory CierreCaja.fromJson(Map<String, dynamic> json) => CierreCaja(
        id: json['id'],
        fecha: DateTime.fromMillisecondsSinceEpoch(json['fecha']),
        montoApertura: (json['montoApertura'] as num).toDouble(),
        totalVentas: (json['totalVentas'] as num).toDouble(),
        montoEsperado: (json['montoEsperado'] as num).toDouble(),
        montoContado: (json['montoContado'] as num).toDouble(),
        diferencia: (json['diferencia'] as num).toDouble(),
      );
}
