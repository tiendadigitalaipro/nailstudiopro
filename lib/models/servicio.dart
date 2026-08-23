class Servicio {
  final String id;
  final String emoji;
  final String nombre;
  final String cat;
  final double precio;
  final int duracion;
  final String desc;

  const Servicio({
    required this.id,
    required this.emoji,
    required this.nombre,
    required this.cat,
    required this.precio,
    required this.duracion,
    this.desc = '',
  });

  Servicio copyWith({String? emoji, String? nombre, String? cat, double? precio, int? duracion, String? desc}) {
    return Servicio(
      id: id,
      emoji: emoji ?? this.emoji,
      nombre: nombre ?? this.nombre,
      cat: cat ?? this.cat,
      precio: precio ?? this.precio,
      duracion: duracion ?? this.duracion,
      desc: desc ?? this.desc,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'emoji': emoji,
        'nombre': nombre,
        'cat': cat,
        'precio': precio,
        'duracion': duracion,
        'desc': desc,
      };

  factory Servicio.fromJson(Map<String, dynamic> json) => Servicio(
        id: json['id'],
        emoji: json['emoji'] ?? '💅',
        nombre: json['nombre'] ?? '',
        cat: json['cat'] ?? '',
        precio: (json['precio'] as num?)?.toDouble() ?? 0,
        duracion: json['duracion'] ?? 60,
        desc: json['desc'] ?? '',
      );
}
