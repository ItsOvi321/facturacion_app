import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/cliente.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  List<Cliente> _clientes = [];
  List<Cliente> _clientesFiltrados = [];
  bool _cargando = true;
  final _busquedaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarClientes();
    _busquedaController.addListener(_filtrarClientes);
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _cargarClientes() async {
    setState(() => _cargando = true);
    final clientes = await ApiService.getClientes();
    setState(() {
      _clientes = clientes;
      _clientesFiltrados = clientes;
      _cargando = false;
    });
  }

  void _filtrarClientes() {
    final query = _busquedaController.text.toLowerCase();
    setState(() {
      _clientesFiltrados = _clientes.where((c) {
        return c.nombre.toLowerCase().contains(query) ||
            (c.rnc?.toLowerCase().contains(query) ?? false);
      }).toList();
    });
  }

  void _mostrarFormulario({Cliente? cliente}) {
    final nombreCtrl = TextEditingController(text: cliente?.nombre ?? '');
    final rncCtrl = TextEditingController(text: cliente?.rnc ?? '');
    final correoCtrl = TextEditingController(text: cliente?.correo ?? '');
    bool guardando = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text(cliente == null ? 'Nuevo Cliente' : 'Editar Cliente'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Nombre / Razón Social'),
                  ),
                  TextField(
                    controller: rncCtrl,
                    decoration:
                        const InputDecoration(labelText: 'RNC / Cédula'),
                  ),
                  TextField(
                    controller: correoCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Correo (opcional)'),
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
                        setStateDialog(() => guardando = true);

                        Map<String, dynamic> res;
                        if (cliente == null) {
                          res = await ApiService.crearCliente(
                            nombre: nombreCtrl.text.trim(),
                            rnc: rncCtrl.text.trim(),
                            correo: correoCtrl.text.trim(),
                          );
                        } else {
                          res = await ApiService.editarCliente(
                            id: cliente.id,
                            nombre: nombreCtrl.text.trim(),
                            rnc: rncCtrl.text.trim(),
                            correo: correoCtrl.text.trim(),
                          );
                        }

                        if (res['ok'] == true) {
                          if (context.mounted) Navigator.pop(context);
                          _cargarClientes();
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

  void _confirmarEliminar(Cliente cliente) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Cliente'),
        content: Text('¿Estás seguro de eliminar a ${cliente.nombre}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final ok = await ApiService.eliminarCliente(cliente.id);
              if (context.mounted) {
                Navigator.pop(context);
                if (ok) {
                  _cargarClientes();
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
        title: const Text('Clientes'),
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
                hintText: 'Buscar por nombre o RNC...',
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
                : _clientesFiltrados.isEmpty
                    ? const Center(
                        child: Text(
                            'No hay clientes o no coinciden con la búsqueda.'))
                    : ListView.builder(
                        itemCount: _clientesFiltrados.length,
                        itemBuilder: (context, index) {
                          final c = _clientesFiltrados[index];
                          return ListTile(
                            leading: const Icon(Icons.person),
                            title: Text(c.nombre),
                            subtitle: Text('RNC: ${c.rnc ?? "N/A"}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.blue),
                                  onPressed: () =>
                                      _mostrarFormulario(cliente: c),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () => _confirmarEliminar(c),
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
