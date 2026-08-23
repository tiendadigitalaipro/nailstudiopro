enum EstadoCita { pendiente, completada, cancelada }

class Cita {
  final String id;
  final String clientaId;
  final String servicioId;
  final DateTime fechaHora;
  final double precio;
  final int duracion;
  final String nota;
  final String tecnica;
  final EstadoCita estado;

  const Cita({
    required this.id,
    required this.clientaId,
    required this.servicioId,
    required this.fechaHora,
    required this.precio,
    this.duracion = 60,
    this.nota = '',
    this.tecnica = '',
    this.estado = EstadoCita.pendiente,
  });

  Cita copyWith({
    String? clientaId,
    String? servicioId,
    DateTime? fechaHora,
    double? precio,
    int? duracion,
    String? nota,
    String? tecnica,
    EstadoCita? estado,
  }) {
    return Cita(
      id: id,
      clientaId: clientaId ?? this.clientaId,
      servicioId: servicioId ?? this.servicioId,
      fechaHora: fechaHora ?? this.fechaHora,
      precio: precio ?? this.precio,
      duracion: duracion ?? this.duracion,
      nota: nota ?? this.nota,
      tecnica: tecnica ?? this.tecnica,
      estado: estado ?? this.estado,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'clientaId': clientaId,
        'servicioId': servicioId,
        'fechaHora': fechaHora.millisecondsSinceEpoch,
        'precio': precio,
        'duracion': duracion,
        'nota': nota,
        'tecnica': tecnica,
        'estado': estado.name,
      };

  factory Cita.fromJson(Map<String, dynamic> json) => Cita(
        id: json['id'],
        clientaId: json['clientaId'] ?? '',
        servicioId: json['servicioId'] ?? '',
        fechaHora: DateTime.fromMillisecondsSinceEpoch(json['fechaHora']),
        precio: (json['precio'] as num?)?.toDouble() ?? 0,
        duracion: json['duracion'] ?? 60,
        nota: json['nota'] ?? '',
        tecnica: json['tecnica'] ?? '',
        estado: EstadoCita.values.firstWhere(
          (e) => e.name == json['estado'],
          orElse: () => EstadoCita.pendiente,
        ),
      );
}
