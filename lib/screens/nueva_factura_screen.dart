import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../api/api_service.dart';
import '../models/cliente.dart';
import '../models/producto.dart';
import '../models/factura.dart';

class NuevaFacturaScreen extends StatefulWidget {
  const NuevaFacturaScreen({super.key});

  @override
  State<NuevaFacturaScreen> createState() => _NuevaFacturaScreenState();
}

class _NuevaFacturaScreenState extends State<NuevaFacturaScreen> {
  List<Cliente> _clientes = [];
  List<Producto> _productos = [];
  Cliente? _clienteSeleccionado;
  final List<Map<String, dynamic>> _items = [];
  String _tipoEcf = '32';
  bool _cargando = false;
  bool _emitiendo = false;
  Map<String, dynamic>? _totales;
  String? _resultadoEmision;
  final _formatoMoneda = NumberFormat.currency(locale: 'es_DO', symbol: 'RD\$');

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    _clientes = await ApiService.getClientes();
    _productos = await ApiService.getProductos();
    setState(() => _cargando = false);
  }

  void _agregarProducto(Producto producto) {
    setState(() {
      final existente =
          _items.indexWhere((i) => i['producto_id'] == producto.id);
      if (existente >= 0) {
        _items[existente]['cantidad'] =
            (_items[existente]['cantidad'] as int) + 1;
      } else {
        // Sacamos el ITBIS del precio para enviar la base imponible al API
        double precioBase = producto.precio;
        if (producto.tasaItbis > 0) {
          precioBase = producto.precio / (1 + (producto.tasaItbis / 100));
        }

        _items.add({
          'producto_id': producto.id,
          'cantidad': 1,
          'descripcion': producto.nombre,
          'precio_unitario': precioBase,
          'tasa_itbis': producto.tasaItbis,
        });
      }
    });
    _calcular();
  }

  Future<void> _calcular() async {
    if (_items.isEmpty) {
      setState(() => _totales = null);
      return;
    }
    final resultado =
        await ApiService.calcularFactura(tipoEcf: _tipoEcf, items: _items);

    if (resultado['ok'] == true) {
      // CORRECCIÓN DEL ERROR: Usamos 'as Map<String, dynamic>?' para forzar el tipo correcto
      Map<String, dynamic>? t = resultado['totales'] as Map<String, dynamic>? ??
          resultado['data'] as Map<String, dynamic>? ??
          resultado;

      // Si el API no nos da los totales, los calculamos nosotros matemáticamente
      if (t['total'] == null && t['subtotal'] == null) {
        double subtotal = 0;
        double itbis = 0;
        for (var item in _items) {
          double base = (item['precio_unitario'] as num).toDouble();
          int cant = item['cantidad'] as int;
          double tasa = (item['tasa_itbis'] as num).toDouble();

          subtotal += base * cant;
          itbis += (base * cant) * (tasa / 100);
        }
        t = {
          'subtotal': subtotal,
          'itbis': itbis,
          'total': subtotal + itbis,
        };
      }
      setState(() => _totales = t);
    } else {
      setState(() => _totales = null);
    }
  }

  Future<Position?> _obtenerUbicacion() async {
    bool servicioActivo = await Geolocator.isLocationServiceEnabled();
    if (!servicioActivo) {
      _mostrarError('Activa la ubicación del teléfono');
      return null;
    }
    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.denied) {
        _mostrarError('Permiso de ubicación denegado');
        return null;
      }
    }
    if (permiso == LocationPermission.deniedForever) {
      _mostrarError('Permiso de ubicación denegado permanentemente');
      return null;
    }
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  Future<void> _emitir() async {
    if (_clienteSeleccionado == null) {
      _mostrarError('Selecciona un cliente');
      return;
    }
    if (_items.isEmpty) {
      _mostrarError('Agrega al menos un producto');
      return;
    }

    setState(() => _emitiendo = true);

    final posicion = await _obtenerUbicacion();
    if (posicion == null) {
      setState(() => _emitiendo = false);
      return;
    }

    final resultado = await ApiService.emitirFactura(
      tipoEcf: _tipoEcf,
      latitud: posicion.latitude,
      longitud: posicion.longitude,
      items: _items,
    );

    if (resultado['ok'] == true && resultado['factura'] != null) {
      final facturaId = resultado['factura']['id']?.toString() ?? '';
      setState(
          () => _resultadoEmision = 'Factura enviada. Consultando estado...');
      await _consultarEstadoHastaFinal(facturaId);
    } else {
      setState(() {
        _emitiendo = false;
        _resultadoEmision =
            'Error: ${resultado['error'] ?? 'No se pudo emitir'}';
      });
    }
  }

  Future<void> _consultarEstadoHastaFinal(String facturaId) async {
    for (int i = 0; i < 20; i++) {
      await Future.delayed(const Duration(seconds: 3));
      final factura = await ApiService.consultarEstadoFactura(facturaId);
      if (factura != null) {
        setState(() {
          _resultadoEmision =
              'Estado: ${factura.estado}${factura.mensajeDgii != null ? ' - ${factura.mensajeDgii}' : ''}';
        });
        if (factura.esFinal) {
          setState(() => _emitiendo = false);
          return;
        }
      }
    }
    setState(() {
      _emitiendo = false;
      _resultadoEmision = 'La factura sigue en proceso. Consulta más tarde.';
    });
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color colorPrimario = Color(0xFF1A237E);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Factura'),
        backgroundColor: colorPrimario,
        foregroundColor: Colors.white,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: _tipoEcf,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de Factura',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: '31', child: Text('31 - Crédito Fiscal')),
                      DropdownMenuItem(
                          value: '32', child: Text('32 - Consumo')),
                    ],
                    onChanged: (v) => setState(() => _tipoEcf = v!),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Cliente>(
                    decoration: const InputDecoration(
                      labelText: 'Cliente',
                      border: OutlineInputBorder(),
                    ),
                    items: _clientes
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(
                                  '${c.nombre}${c.rnc != null ? ' - ${c.rnc}' : ''}'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _clienteSeleccionado = v),
                  ),
                  const SizedBox(height: 16),
                  const Text('Productos',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _productos
                        .map((p) => ActionChip(
                              label: Text(
                                  '${p.nombre} (${_formatoMoneda.format(p.precio)})'),
                              onPressed: () => _agregarProducto(p),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  if (_items.isNotEmpty) ...[
                    const Text('Items agregados',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._items.map((item) => Card(
                          child: ListTile(
                            title: Text(item['descripcion'] ?? ''),
                            subtitle: Text(
                                'Cantidad: ${item['cantidad']} x ${_formatoMoneda.format(item['precio_unitario'])}'),
                            trailing: Text(_formatoMoneda.format(
                                (item['cantidad'] as int) *
                                    (item['precio_unitario'] as num))),
                          ),
                        )),
                  ],
                  if (_totales != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      color: Colors.blue[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                                'Subtotal: ${_formatoMoneda.format((_totales!['subtotal'] as num?)?.toDouble() ?? 0)}'),
                            Text(
                                'ITBIS: ${_formatoMoneda.format((_totales!['itbis'] as num?)?.toDouble() ?? 0)}'),
                            Text(
                                'Total: ${_formatoMoneda.format((_totales!['total'] as num?)?.toDouble() ?? 0)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _emitiendo ? null : _emitir,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrimario,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _emitiendo
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Emitir Factura'),
                    ),
                  ),
                  if (_resultadoEmision != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      color: Colors.amber[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(_resultadoEmision!),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
