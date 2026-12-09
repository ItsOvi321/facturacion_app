import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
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
  File? _pdfLocal;
  bool _cargandoPdf = false;
  final formatoMoneda = NumberFormat.currency(locale: 'es_DO', symbol: 'RD\$');

  @override
  void initState() {
    super.initState();
    _cargarDetalle();
  }

  Future<void> _cargarDetalle() async {
    setState(() => _cargando = true);
    final factura = await ApiService.getFacturaDetalle(widget.facturaId);
    setState(() {
      _factura = factura;
      _cargando = false;
    });
  }

  Future<void> _descargarYMostrarPdf() async {
    if (_factura?.pdfUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Esta factura no tiene PDF disponible')),
      );
      return;
    }

    setState(() => _cargandoPdf = true);

    try {
      final token = await ApiService.getAuthHeaders();
      final response = await http.get(
        Uri.parse(_factura!.pdfUrl!),
        headers: {
          'Authorization': token['Authorization']!,
          'Accept': 'application/pdf',
        },
      );

      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/factura_${_factura!.id}.pdf');
        await file.writeAsBytes(response.bodyBytes);
        setState(() {
          _pdfLocal = file;
          _cargandoPdf = false;
        });
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _cargandoPdf = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al descargar PDF: $e')),
        );
      }
    }
  }

  Future<void> _abrirMapa() async {
    if (_factura?.latitud == null || _factura?.longitud == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Esta factura no tiene ubicación registrada')),
      );
      return;
    }

    final lat = _factura!.latitud!;
    final lng = _factura!.longitud!;
    final url =
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'No se pudo abrir el mapa. Verifica que Google Maps esté instalado.')),
        );
      }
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
              : _pdfLocal != null
                  ? Column(
                      children: [
                        AppBar(
                          title: const Text('Visor PDF'),
                          leading: IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => setState(() => _pdfLocal = null),
                          ),
                          backgroundColor: Colors.grey[800],
                        ),
                        Expanded(
                          child: PDFView(
                            filePath: _pdfLocal!.path,
                            onError: (error) =>
                                Center(child: Text('Error PDF: $error')),
                          ),
                        ),
                      ],
                    )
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
                                    Text(_factura!.mensajeDgii!,
                                        textAlign: TextAlign.center),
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
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const Divider(),
                          SizedBox(
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed:
                                  _cargandoPdf ? null : _descargarYMostrarPdf,
                              icon: _cargandoPdf
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white))
                                  : const Icon(Icons.picture_as_pdf),
                              label: Text(
                                  _cargandoPdf ? 'Descargando...' : 'Ver PDF'),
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
