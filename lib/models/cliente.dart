class Cliente {
  final String id;
  final String nombre;
  final String? rnc;
  final String? correo;

  Cliente({required this.id, required this.nombre, this.rnc, this.correo});

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? 'Sin nombre',
      rnc: json['rnc']?.toString(),
      correo: json['correo']?.toString(),
    );
  }
}
