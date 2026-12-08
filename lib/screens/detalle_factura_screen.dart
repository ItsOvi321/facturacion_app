import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api/api_service.dart';
import '../models/factura.dart';
import 'package:intl/intl.dart';

class DetalleFacturaScreen extends StatefulWidget {
  final String facturaId;
  const DetalleFacturaScreen({super.key, required this.facturaId});

  @override
  State<DetalleFacturaScreen> createState() => _DetalleFacturaScreenState();
}

class _DetalleFacturaScreenState extends State<DetalleFacturaScreen> {
  Factura? _factura;
  bool _cargando = true;
  final formatoMoneda = NumberFormat.currency(locale: 'es_DO', symbol: 'RD\$');

  @override
  void initState() {
    super.initState();
    _cargarDetalle();
  }

  Future<void> _cargarDetalle() async {
    setState(() => _cargando = true);
    // IMPORTANTE: Asegúrate de que getFacturaDetalle devuelva latitud/longitud
    final factura = await ApiService.getFacturaDetalle(widget.facturaId);
    setState(() {
      _factura = factura;
      _cargando = false;
    });
  }

  Future<void> _abrirPdf() async {
    if (_factura?.pdfUrl != null) {
      final url = Uri.parse(_factura!.pdfUrl!);
      // Intentar abrir con la app externa
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No se pudo abrir el PDF. El servidor requiere autenticación.',
              ),
            ),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Esta factura aún no tiene PDF generado')),
      );
    }
  }

  Future<void> _abrirMapa() async {
    if (_factura?.latitud != null && _factura?.longitud != null) {
      final url = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${_factura!.latitud},${_factura!.longitud}',
      );
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo abrir el mapa')),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Esta factura no tiene ubicación registrada'),
        ),
      );
    }
  }

  Future<void> _compartir() async {
    final texto =
        'Factura ${_factura?.encf} por un total de ${formatoMoneda.format(_factura?.total ?? 0)}.';
    final url = Uri.parse('whatsapp://send?text=${Uri.encodeComponent(texto)}');
    if (!await launchUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp no está instalado')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Factura'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _compartir,
            tooltip: 'Compartir',
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _factura == null
          ? const Center(child: Text('No se pudo cargar la factura'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'Estado DGII: ${_factura!.estado.toUpperCase()}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _factura!.esFinal
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (_factura!.mensajeDgii != null)
                            Text(
                              _factura!.mensajeDgii!,
                              textAlign: TextAlign.center,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('Total Facturado'),
                    trailing: Text(
                      formatoMoneda.format(_factura!.total),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Divider(),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _abrirPdf,
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('Abrir PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _abrirMapa,
                      icon: const Icon(Icons.map),
                      label: const Text('Ver en Mapa'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
