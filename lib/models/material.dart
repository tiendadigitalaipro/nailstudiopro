/// Nombrado "MaterialItem" (no "Material") para no chocar con la clase
/// Material de Flutter, que Dart resuelve por prioridad de import.
class MaterialItem {
  final String id;
  final String nombre;
  final String cat;
  final double stock;
  final double stockMin;
  final String unidad;
  final double costo;

  const MaterialItem({
    required this.id,
    required this.nombre,
    this.cat = 'Otros',
    this.stock = 0,
    this.stockMin = 2,
    this.unidad = 'Unidad',
    this.costo = 0,
  });

  bool get stockBajo => stock <= stockMin;

  MaterialItem copyWith({String? nombre, String? cat, double? stock, double? stockMin, String? unidad, double? costo}) {
    return MaterialItem(
      id: id,
      nombre: nombre ?? this.nombre,
      cat: cat ?? this.cat,
      stock: stock ?? this.stock,
      stockMin: stockMin ?? this.stockMin,
      unidad: unidad ?? this.unidad,
      costo: costo ?? this.costo,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'cat': cat,
        'stock': stock,
        'stockMin': stockMin,
        'unidad': unidad,
        'costo': costo,
      };

  factory MaterialItem.fromJson(Map<String, dynamic> json) => MaterialItem(
        id: json['id'],
        nombre: json['nombre'] ?? '',
        cat: json['cat'] ?? 'Otros',
        stock: (json['stock'] as num?)?.toDouble() ?? 0,
        stockMin: (json['stockMin'] as num?)?.toDouble() ?? 2,
        unidad: json['unidad'] ?? 'Unidad',
        costo: (json['costo'] as num?)?.toDouble() ?? 0,
      );
}
