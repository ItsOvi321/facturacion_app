class Factura {
  final String id;
  final String? encf;
  final String estado;
  final double total;
  final bool esFinal;
  final String? mensajeDgii;
  final String? pdfUrl;
  final DateTime? fecha;
  final String? clienteNombre;
  final double? latitud; // NUEVO
  final double? longitud; // NUEVO

  Factura({
    required this.id,
    this.encf,
    required this.estado,
    required this.total,
    required this.esFinal,
    this.mensajeDgii,
    this.pdfUrl,
    this.fecha,
    this.clienteNombre,
    this.latitud,
    this.longitud,
  });

  factory Factura.fromJson(Map<String, dynamic> json) {
    // Intentamos leer el estado de varias formas posibles
    String estadoStr = 'desconocido';
    if (json['estado'] != null) {
      estadoStr = json['estado'].toString();
    } else if (json['estado_dgii'] != null) {
      estadoStr = json['estado_dgii'].toString();
    } else if (json['dgii'] != null) {
      estadoStr = json['dgii'].toString();
    }

    return Factura(
      id: json['id']?.toString() ?? '',
      encf: json['encf']?.toString(),
      estado: estadoStr,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      esFinal:
          json['es_final'] == true || estadoStr.toLowerCase() == 'aceptado',
      mensajeDgii: json['mensaje']?.toString(),
      pdfUrl: json['pdf_url']?.toString() ?? json['pdf']?.toString(),
      fecha: json['fecha'] != null
          ? DateTime.tryParse(json['fecha'].toString())
          : null,
      clienteNombre:
          json['cliente_nombre']?.toString() ?? json['receptor']?.toString(),
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
    );
  }
}
