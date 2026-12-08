import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../api/api_service.dart';
import '../models/producto.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  List<Producto> _productos = [];
  bool _cargando = true;
  final formatoMoneda = NumberFormat.currency(locale: 'es_DO', symbol: 'RD\$');

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  Future<void> _cargarProductos() async {
    setState(() => _cargando = true);
    final productos = await ApiService.getProductos();
    setState(() {
      _productos = productos;
      _cargando = false;
    });
  }

  void _mostrarFormularioCrear() {
    final nombreCtrl = TextEditingController();
    final precioCtrl = TextEditingController();
    bool guardando = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Nuevo Producto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del Producto',
                    ),
                  ),
                  TextField(
                    controller: precioCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Precio (RD\$)',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: guardando
                    ? null
                    : () async {
                        final precio = double.tryParse(precioCtrl.text) ?? 0.0;
                        setStateDialog(() => guardando = true);
                        final res = await ApiService.crearProducto(
                          nombre: nombreCtrl.text.trim(),
                          precio: precio,
                        );
                        if (res['ok'] == true) {
                          if (context.mounted) Navigator.pop(context);
                          _cargarProductos();
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(res['error'] ?? 'Error al crear'),
                              ),
                            );
                          }
                        }
                        setStateDialog(() => guardando = false);
                      },
                child: guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _mostrarFormularioCrear,
        backgroundColor: const Color(0xFF1A237E),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _productos.isEmpty
          ? const Center(
              child: Text('No hay productos. Crea uno con el botón +'),
            )
          : ListView.builder(
              itemCount: _productos.length,
              itemBuilder: (context, index) {
                final p = _productos[index];
                return ListTile(
                  leading: const Icon(Icons.inventory_2),
                  title: Text(p.nombre),
                  subtitle: Text('ITBIS: ${p.tasaItbis}%'),
                  trailing: Text(
                    formatoMoneda.format(p.precio),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
    );
  }
}
