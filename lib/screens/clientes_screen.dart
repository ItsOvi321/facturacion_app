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
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarClientes();
  }

  Future<void> _cargarClientes() async {
    setState(() => _cargando = true);
    final clientes = await ApiService.getClientes();
    setState(() {
      _clientes = clientes;
      _cargando = false;
    });
  }

  void _mostrarFormularioCrear() {
    final nombreCtrl = TextEditingController();
    final rncCtrl = TextEditingController();
    final correoCtrl = TextEditingController();
    bool guardando = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Nuevo Cliente'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre / Razón Social',
                    ),
                  ),
                  TextField(
                    controller: rncCtrl,
                    decoration: const InputDecoration(
                      labelText: 'RNC / Cédula',
                    ),
                  ),
                  TextField(
                    controller: correoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Correo (opcional)',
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
                        setStateDialog(() => guardando = true);
                        final res = await ApiService.crearCliente(
                          nombre: nombreCtrl.text.trim(),
                          rnc: rncCtrl.text.trim(),
                          correo: correoCtrl.text.trim(),
                        );
                        if (res['ok'] == true) {
                          if (context.mounted) Navigator.pop(context);
                          _cargarClientes();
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
        title: const Text('Clientes'),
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
          : _clientes.isEmpty
          ? const Center(
              child: Text('No hay clientes. Crea uno con el botón +'),
            )
          : ListView.builder(
              itemCount: _clientes.length,
              itemBuilder: (context, index) {
                final c = _clientes[index];
                return ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(c.nombre),
                  subtitle: Text('RNC: ${c.rnc ?? "N/A"}'),
                );
              },
            ),
    );
  }
}
