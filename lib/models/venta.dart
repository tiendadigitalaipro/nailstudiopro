import 'cart_item.dart';

class Venta {
  final String id;
  final int numero;
  final List<CartItem> items;
  final double subtotal;
  final double descuento;
  final double total;
  final String metodo;
  final String? clientaId;
  final DateTime fecha;
  final double tasa;

  Venta({
    required this.id,
    required this.numero,
    required this.items,
    required this.subtotal,
    required this.descuento,
    required this.total,
    required this.metodo,
    this.clientaId,
    required this.fecha,
    required this.tasa,
  });

  double get totalBs => total * tasa;

  Map<String, dynamic> toJson() => {
        'id': id,
        'numero': numero,
        'items': items.map((i) => i.toJson()).toList(),
        'subtotal': subtotal,
        'descuento': descuento,
        'total': total,
        'metodo': metodo,
        'clientaId': clientaId,
        'fecha': fecha.millisecondsSinceEpoch,
        'tasa': tasa,
      };

  factory Venta.fromJson(Map<String, dynamic> json) => Venta(
        id: json['id'],
        numero: json['numero'],
        items: (json['items'] as List).map((i) => CartItem.fromJson(i)).toList(),
        subtotal: (json['subtotal'] as num).toDouble(),
        descuento: (json['descuento'] as num).toDouble(),
        total: (json['total'] as num).toDouble(),
        metodo: json['metodo'],
        clientaId: json['clientaId'] as String?,
        fecha: DateTime.fromMillisecondsSinceEpoch(json['fecha']),
        tasa: (json['tasa'] as num).toDouble(),
      );
}
