import 'package:flutter/material.dart';
import '../api/api_service.dart';

class CambiarClaveScreen extends StatefulWidget {
  const CambiarClaveScreen({super.key});

  @override
  State<CambiarClaveScreen> createState() => _CambiarClaveScreenState();
}

class _CambiarClaveScreenState extends State<CambiarClaveScreen> {
  final _actualController = TextEditingController();
  final _nuevaController = TextEditingController();
  bool _cargando = false;

  Future<void> _cambiar() async {
    setState(() => _cargando = true);
    final resultado = await ApiService.cambiarClave(
      _actualController.text,
      _nuevaController.text,
    );
    setState(() => _cargando = false);

    if (resultado['ok'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Clave cambiada exitosamente')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(resultado['error'] ?? 'Error al cambiar clave')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color colorPrimario = Color(0xFF1A237E);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cambiar Clave'),
        backgroundColor: colorPrimario,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _actualController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Clave actual',
                prefixIcon: const Icon(Icons.lock_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nuevaController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Nueva clave',
                prefixIcon: const Icon(Icons.lock_reset),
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
                onPressed: _cargando ? null : _cambiar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorPrimario,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _cargando
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Cambiar Clave'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
