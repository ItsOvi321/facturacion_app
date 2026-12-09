import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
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
  bool _cargandoPdf = false;
  bool _subiendoFoto = false;

  Uint8List? _pdfBytes;
  bool _mostrandoPdf = false;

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

  Future<void> _descargarPdf() async {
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
        setState(() {
          _pdfBytes = response.bodyBytes;
          _mostrandoPdf = true;
          _cargandoPdf = false;
        });
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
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

  Future<void> _adjuntarFoto() async {
    final picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.gallery);

    if (photo == null) return;

    setState(() => _subiendoFoto = true);

    final resultado = await ApiService.adjuntarFotoFactura(
      widget.facturaId,
      File(photo.path),
    );

    setState(() => _subiendoFoto = false);

    if (resultado['ok'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto adjuntada exitosamente')),
      );
      _cargarDetalle();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(resultado['error'] ?? 'Error al adjuntar foto')),
      );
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
    }
  }

  Future<void> _compartir() async {
    if (_factura == null) return;

    final texto = 'Factura ${_factura!.encf ?? _factura!.id}\n'
        'Cliente: ${_factura!.clienteNombre}\n'
        'Total: ${formatoMoneda.format(_factura!.total)}\n'
        'Estado DGII: ${_factura!.estado.toUpperCase()}';

    await Share.share(texto);
  }

  @override
  Widget build(BuildContext context) {
    if (_mostrandoPdf && _pdfBytes != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Visor de PDF'),
          backgroundColor: const Color(0xFF1A237E),
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _mostrandoPdf = false),
          ),
        ),
        body: SfPdfViewer.memory(_pdfBytes!),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Factura'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _compartir,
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
                          onPressed: _cargandoPdf ? null : _descargarPdf,
                          icon: _cargandoPdf
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.picture_as_pdf),
                          label: Text(_cargandoPdf ? 'Cargando...' : 'Ver PDF'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[700],
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _subiendoFoto ? null : _adjuntarFoto,
                          icon: _subiendoFoto
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.camera_alt),
                          label: Text(_subiendoFoto
                              ? 'Subiendo...'
                              : 'Adjuntar Foto a Factura'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[700],
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _abrirMapa,
                          icon: const Icon(Icons.map),
                          label: const Text('Ver Ubicación GPS'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
