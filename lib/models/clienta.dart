class Clienta {
  final String id;
  final String nombre;
  final String telefono;
  final String nacimiento;
  final String formaFav;
  final String largoFav;
  final String colorFav;
  final String notas;

  const Clienta({
    required this.id,
    required this.nombre,
    this.telefono = '',
    this.nacimiento = '',
    this.formaFav = 'Almendra',
    this.largoFav = 'Media',
    this.colorFav = '',
    this.notas = '',
  });

  Clienta copyWith({
    String? nombre,
    String? telefono,
    String? nacimiento,
    String? formaFav,
    String? largoFav,
    String? colorFav,
    String? notas,
  }) {
    return Clienta(
      id: id,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      nacimiento: nacimiento ?? this.nacimiento,
      formaFav: formaFav ?? this.formaFav,
      largoFav: largoFav ?? this.largoFav,
      colorFav: colorFav ?? this.colorFav,
      notas: notas ?? this.notas,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'telefono': telefono,
        'nacimiento': nacimiento,
        'formaFav': formaFav,
        'largoFav': largoFav,
        'colorFav': colorFav,
        'notas': notas,
      };

  factory Clienta.fromJson(Map<String, dynamic> json) => Clienta(
        id: json['id'],
        nombre: json['nombre'] ?? '',
        telefono: json['telefono'] ?? '',
        nacimiento: json['nacimiento'] ?? '',
        formaFav: json['formaFav'] ?? 'Almendra',
        largoFav: json['largoFav'] ?? 'Media',
        colorFav: json['colorFav'] ?? '',
        notas: json['notas'] ?? '',
      );
}
