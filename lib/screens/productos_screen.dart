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
  List<Producto> _productosFiltrados = [];
  bool _cargando = true;
  final _busquedaController = TextEditingController();
  final formatoMoneda = NumberFormat.currency(locale: 'es_DO', symbol: 'RD\$');

  @override
  void initState() {
    super.initState();
    _cargarProductos();
    _busquedaController.addListener(_filtrarProductos);
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _cargarProductos() async {
    setState(() => _cargando = true);
    final productos = await ApiService.getProductos();
    setState(() {
      _productos = productos;
      _productosFiltrados = productos;
      _cargando = false;
    });
  }

  void _filtrarProductos() {
    final query = _busquedaController.text.toLowerCase();
    setState(() {
      _productosFiltrados = _productos.where((p) {
        return p.nombre.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _mostrarFormulario({Producto? producto}) {
    final nombreCtrl = TextEditingController(text: producto?.nombre ?? '');
    final precioCtrl =
        TextEditingController(text: producto?.precio.toString() ?? '');
    bool guardando = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title:
                Text(producto == null ? 'Nuevo Producto' : 'Editar Producto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nombreCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Nombre del Producto'),
                  ),
                  TextField(
                    controller: precioCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Precio (RD\$)'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar')),
              ElevatedButton(
                onPressed: guardando
                    ? null
                    : () async {
                        final precio = double.tryParse(precioCtrl.text) ?? 0.0;
                        setStateDialog(() => guardando = true);

                        Map<String, dynamic> res;
                        if (producto == null) {
                          res = await ApiService.crearProducto(
                            nombre: nombreCtrl.text.trim(),
                            precio: precio,
                          );
                        } else {
                          res = await ApiService.editarProducto(
                            id: producto.id,
                            nombre: nombreCtrl.text.trim(),
                            precio: precio,
                          );
                        }

                        if (res['ok'] == true) {
                          if (context.mounted) Navigator.pop(context);
                          _cargarProductos();
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text(res['error'] ?? 'Error al guardar')),
                            );
                          }
                        }
                        setStateDialog(() => guardando = false);
                      },
                child: guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmarEliminar(Producto producto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Producto'),
        content: Text('¿Estás seguro de eliminar ${producto.nombre}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final ok = await ApiService.eliminarProducto(producto.id);
              if (context.mounted) {
                Navigator.pop(context);
                if (ok) {
                  _cargarProductos();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No se pudo eliminar')),
                  );
                }
              }
            },
            child:
                const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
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
        onPressed: () => _mostrarFormulario(),
        backgroundColor: const Color(0xFF1A237E),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _busquedaController,
              decoration: InputDecoration(
                hintText: 'Buscar producto...',
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _productosFiltrados.isEmpty
                    ? const Center(
                        child: Text(
                            'No hay productos o no coinciden con la búsqueda.'))
                    : ListView.builder(
                        itemCount: _productosFiltrados.length,
                        itemBuilder: (context, index) {
                          final p = _productosFiltrados[index];
                          return ListTile(
                            leading: const Icon(Icons.inventory_2),
                            title: Text(p.nombre),
                            subtitle: Text('ITBIS: ${p.tasaItbis}%'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  formatoMoneda.format(p.precio),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 16),
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.blue),
                                  onPressed: () =>
                                      _mostrarFormulario(producto: p),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () => _confirmarEliminar(p),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
