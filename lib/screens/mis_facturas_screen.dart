import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/factura.dart';
import 'detalle_factura_screen.dart';

class MisFacturasScreen extends StatefulWidget {
  const MisFacturasScreen({super.key});

  @override
  State<MisFacturasScreen> createState() => _MisFacturasScreenState();
}

class _MisFacturasScreenState extends State<MisFacturasScreen> {
  List<Factura> _facturas = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarFacturas();
  }

  Future<void> _cargarFacturas() async {
    setState(() => _cargando = true);
    final facturas = await ApiService.getFacturas();
    setState(() {
      _facturas = facturas;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Facturas'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _facturas.isEmpty
              ? const Center(child: Text('No hay facturas emitidas aún.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _facturas.length,
                  itemBuilder: (context, index) {
                    final factura = _facturas[index];
                    Color chipColor = Colors.grey;
                    if (factura.estado.toLowerCase().contains('aceptado')) {
                      chipColor = Colors.green;
                    } else if (factura.estado
                            .toLowerCase()
                            .contains('enviado') ||
                        factura.estado.toLowerCase().contains('pendiente')) {
                      chipColor = Colors.orange;
                    } else if (factura.estado
                        .toLowerCase()
                        .contains('rechazado')) {
                      chipColor = Colors.red;
                    }

                    return Card(
                      elevation: 2,
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long,
                            color: Color(0xFF1A237E), size: 32),
                        title: Text('Factura: ${factura.encf ?? factura.id}'),
                        // Aquí usamos el clienteNombre que ya corregimos en el modelo
                        subtitle: Text(
                            'Cliente: ${factura.clienteNombre ?? "Consumidor Final"}\nTotal: RD\$ ${factura.total.toStringAsFixed(2)}'),
                        trailing: Chip(
                          label: Text(factura.estado.toUpperCase()),
                          backgroundColor: chipColor.withOpacity(0.2),
                          labelStyle: TextStyle(
                              color: chipColor, fontWeight: FontWeight.bold),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetalleFacturaScreen(facturaId: factura.id),
                            ),
                          ).then((_) => _cargarFacturas());
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
