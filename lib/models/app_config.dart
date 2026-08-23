class AppConfig {
  final String nombre;
  final String telefono;
  final String tecnica;
  final double tasa;
  final String moneda;
  final String adminPw;
  final double tarifaHora;

  const AppConfig({
    this.nombre = 'Mi Nail Studio',
    this.telefono = '',
    this.tecnica = '',
    this.tasa = 40,
    this.moneda = 'USD',
    this.adminPw = 'NS2026ADMIN',
    this.tarifaHora = 5,
  });

  AppConfig copyWith({
    String? nombre,
    String? telefono,
    String? tecnica,
    double? tasa,
    String? moneda,
    String? adminPw,
    double? tarifaHora,
  }) {
    return AppConfig(
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      tecnica: tecnica ?? this.tecnica,
      tasa: tasa ?? this.tasa,
      moneda: moneda ?? this.moneda,
      adminPw: adminPw ?? this.adminPw,
      tarifaHora: tarifaHora ?? this.tarifaHora,
    );
  }

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'telefono': telefono,
        'tecnica': tecnica,
        'tasa': tasa,
        'moneda': moneda,
        'adminPw': adminPw,
        'tarifaHora': tarifaHora,
      };

  factory AppConfig.fromJson(Map<String, dynamic> json) => AppConfig(
        nombre: json['nombre'] ?? 'Mi Nail Studio',
        telefono: json['telefono'] ?? '',
        tecnica: json['tecnica'] ?? '',
        tasa: (json['tasa'] as num?)?.toDouble() ?? 40,
        moneda: json['moneda'] ?? 'USD',
        adminPw: json['adminPw'] ?? 'NS2026ADMIN',
        tarifaHora: (json['tarifaHora'] as num?)?.toDouble() ?? 5,
      );
}
