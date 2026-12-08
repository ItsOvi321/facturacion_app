class Factura {
  final String id;
  final String? encf;
  final String estado;
  final double total;
  final bool esFinal;
  final String? mensajeDgii;

  Factura({
    required this.id,
    this.encf,
    required this.estado,
    required this.total,
    required this.esFinal,
    this.mensajeDgii,
  });

  factory Factura.fromJson(Map<String, dynamic> json) {
    return Factura(
      id: json['id']?.toString() ?? '',
      encf: json['encf']?.toString(),
      estado: json['estado']?.toString() ?? 'desconocido',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      esFinal: json['es_final'] == true,
      mensajeDgii: json['mensaje']?.toString(),
    );
  }
}
