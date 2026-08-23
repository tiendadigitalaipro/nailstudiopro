/// Catálogo de materiales para el calculador de costos (Mis Costos) —
/// distinto de Material (inventario general): aquí cada material lleva
/// cuántas clientas rinde, para derivar el costo por clienta.
class MaterialCosto {
  final String id;
  final String nombre;
  final String categoria;
  final double precio;
  final String unidad;
  final int rendimiento;
  final int restantes;

  const MaterialCosto({
    required this.id,
    required this.nombre,
    this.categoria = 'Otros',
    required this.precio,
    this.unidad = 'unidad',
    this.rendimiento = 1,
    required this.restantes,
  });

  double get costoPorClienta => rendimiento > 0 ? precio / rendimiento : 0;
  double get stockPct => rendimiento > 0 ? (restantes / rendimiento * 100).clamp(0, 100) : 0;

  MaterialCosto copyWith({
    String? nombre,
    String? categoria,
    double? precio,
    String? unidad,
    int? rendimiento,
    int? restantes,
  }) {
    return MaterialCosto(
      id: id,
      nombre: nombre ?? this.nombre,
      categoria: categoria ?? this.categoria,
      precio: precio ?? this.precio,
      unidad: unidad ?? this.unidad,
      rendimiento: rendimiento ?? this.rendimiento,
      restantes: restantes ?? this.restantes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'categoria': categoria,
        'precio': precio,
        'unidad': unidad,
        'rendimiento': rendimiento,
        'restantes': restantes,
      };

  factory MaterialCosto.fromJson(Map<String, dynamic> json) => MaterialCosto(
        id: json['id'],
        nombre: json['nombre'] ?? '',
        categoria: json['categoria'] ?? 'Otros',
        precio: (json['precio'] as num?)?.toDouble() ?? 0,
        unidad: json['unidad'] ?? 'unidad',
        rendimiento: json['rendimiento'] ?? 1,
        restantes: json['restantes'] ?? 0,
      );
}
