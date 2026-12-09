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
  final double? latitud;
  final double? longitud;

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
    // 1. Buscar el estado
    String estadoStr = 'desconocido';
    if (json['estado'] != null)
      estadoStr = json['estado'].toString();
    else if (json['estado_dgii'] != null)
      estadoStr = json['estado_dgii'].toString();

    // 2. Buscar el nombre del cliente (puede venir como objeto o string)
    String nombreCliente = 'Consumidor Final';
    if (json['cliente'] != null && json['cliente'] is Map) {
      final c = json['cliente'];
      nombreCliente = c['razon_social']?.toString() ??
          c['nombre']?.toString() ??
          'Sin Nombre';
    } else if (json['receptor'] != null) {
      nombreCliente = json['receptor'].toString();
    }

    return Factura(
      id: json['id']?.toString() ?? '',
      encf: json['encf']?.toString(),
      estado: estadoStr,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      esFinal: json['es_final'] == true ||
          estadoStr.toLowerCase().contains('aceptado'),
      mensajeDgii: json['mensaje']?.toString(),
      pdfUrl: json['pdf_url']?.toString() ?? json['pdf']?.toString(),
      fecha: json['fecha'] != null
          ? DateTime.tryParse(json['fecha'].toString())
          : null,
      clienteNombre: nombreCliente,
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
    );
  }
}
