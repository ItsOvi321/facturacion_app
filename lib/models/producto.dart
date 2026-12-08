class Producto {
  final String id;
  final String nombre;
  final double precio;
  final double tasaItbis;

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.tasaItbis,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? 'Sin nombre',
      precio: (json['precio'] as num?)?.toDouble() ?? 0.0,
      tasaItbis: (json['tasa_itbis'] as num?)?.toDouble() ?? 18.0,
    );
  }
}
