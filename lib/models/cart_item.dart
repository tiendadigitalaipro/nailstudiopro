class CartItem {
  final String id;
  final String nombre;
  final double precio;
  final String emoji;
  int qty;

  CartItem({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.emoji,
    this.qty = 1,
  });

  double get total => precio * qty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'precio': precio,
        'emoji': emoji,
        'qty': qty,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        id: json['id'],
        nombre: json['nombre'],
        precio: (json['precio'] as num).toDouble(),
        emoji: json['emoji'],
        qty: json['qty'],
      );
}
