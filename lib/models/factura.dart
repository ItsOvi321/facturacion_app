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
    // 1. Buscar el estado (el API lo envía como 'estado_dgii')
    String estadoStr = 'desconocido';
    if (json['estado_dgii'] != null)
      estadoStr = json['estado_dgii'].toString();
    else if (json['estado'] != null) estadoStr = json['estado'].toString();

    // 2. Buscar el nombre del cliente (viene dentro del objeto 'receptor')
    String nombreCliente = 'Consumidor Final';
    if (json['receptor'] != null && json['receptor'] is Map) {
      final r = json['receptor'];
      nombreCliente = r['razon_social']?.toString() ?? 'Consumidor Final';
    }

    // 3. Buscar las coordenadas (vienen dentro del objeto 'ubicacion')
    double? lat;
    double? lng;
    if (json['ubicacion'] != null && json['ubicacion'] is Map) {
      final u = json['ubicacion'];
      lat = (u['latitud'] as num?)?.toDouble();
      lng = (u['longitud'] as num?)?.toDouble();
    }

    return Factura(
      id: json['id']?.toString() ?? '',
      encf: json['ncf']?.toString() ??
          json['encf']?.toString(), // El API usa 'ncf'
      estado: estadoStr,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      esFinal: estadoStr.toLowerCase().contains('aceptado'),
      mensajeDgii: json['mensaje_dgii']?.toString(),
      pdfUrl: json['pdf_url']?.toString(),
      fecha: json['fecha_emision'] != null
          ? DateTime.tryParse(json['fecha_emision'].toString())
          : null,
      clienteNombre: nombreCliente,
      latitud: lat,
      longitud: lng,
    );
  }
}
