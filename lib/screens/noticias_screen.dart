import 'package:flutter/material.dart';
import '../api/api_service.dart';

class NoticiasScreen extends StatefulWidget {
  const NoticiasScreen({super.key});

  @override
  State<NoticiasScreen> createState() => _NoticiasScreenState();
}

class _NoticiasScreenState extends State<NoticiasScreen> {
  List<Map<String, dynamic>> _noticias = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarNoticias();
  }

  Future<void> _cargarNoticias() async {
    setState(() => _cargando = true);
    final noticias = await ApiService.getNoticias();
    setState(() {
      _noticias = noticias;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Noticias'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _noticias.isEmpty
              ? const Center(child: Text('No hay noticias disponibles.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _noticias.length,
                  itemBuilder: (context, index) {
                    final noticia = _noticias[index];
                    final titulo =
                        noticia['titulo']?.toString() ?? 'Sin título';
                    final imagen = noticia['imagen']?.toString() ?? '';
                    final detalle = noticia['detalle']?.toString() ??
                        noticia['contenido']?.toString() ??
                        '';

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          if (imagen.isNotEmpty)
                            Image.network(
                              imagen,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 150,
                                color: Colors.grey[300],
                                child: const Icon(Icons.image_not_supported),
                              ),
                            ),
                          ListTile(
                            title: Text(titulo,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              detalle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text(titulo),
                                  content: SingleChildScrollView(
                                      child: Text(detalle)),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Cerrar'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
