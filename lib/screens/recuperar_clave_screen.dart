import 'package:flutter/material.dart';
import '../api/api_service.dart';

class RecuperarClaveScreen extends StatefulWidget {
  const RecuperarClaveScreen({super.key});

  @override
  State<RecuperarClaveScreen> createState() => _RecuperarClaveScreenState();
}

class _RecuperarClaveScreenState extends State<RecuperarClaveScreen> {
  final _correoController = TextEditingController();
  bool _cargando = false;
  String? _claveTemporal;

  Future<void> _recuperar() async {
    setState(() => _cargando = true);
    final resultado = await ApiService.recuperarClave(
      _correoController.text.trim(),
    );
    setState(() => _cargando = false);

    if (resultado['ok'] == true) {
      setState(
        () =>
            _claveTemporal = resultado['clave_temporal'] ?? 'Revisa tu correo',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Clave temporal generada. Cámbiala al iniciar sesión.'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resultado['error'] ?? 'Error al recuperar clave'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color colorPrimario = Color(0xFF1A237E);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recuperar Clave'),
        backgroundColor: colorPrimario,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _correoController,
              decoration: InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _cargando ? null : _recuperar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorPrimario,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _cargando
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Recuperar'),
              ),
            ),
            if (_claveTemporal != null) ...[
              const SizedBox(height: 24),
              Card(
                color: Colors.amber[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Clave temporal: $_claveTemporal\n\nInicia sesión y cámbiala inmediatamente.',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
