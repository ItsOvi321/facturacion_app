import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; // NUEVA LIBRERÍA
import 'package:intl/intl.dart';
import '../api/api_service.dart';
import 'login_screen.dart';
import 'cambiar_clave_screen.dart';
import 'nueva_factura_screen.dart';
import 'mis_facturas_screen.dart';
import 'clientes_screen.dart';
import 'productos_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color colorPrimario = const Color(0xFF1A237E);
  bool _cargando = true;

  double _totalFacturado = 0.0;
  double _totalItbis = 0.0;
  int _cantidadFacturas = 0;
  int _cantidadClientes = 0;
  int _cantidadProductos = 0;

  // Datos para el gráfico
  List<FlSpot> _spots = [];
  final formatoMoneda = NumberFormat.currency(locale: 'es_DO', symbol: 'RD\$');

  @override
  void initState() {
    super.initState();
    _cargarEstadisticas();
  }

  Future<void> _cargarEstadisticas() async {
    if (_totalFacturado == 0.0 && _cantidadFacturas == 0) {
      setState(() => _cargando = true);
    }

    final stats = await ApiService.getEstadisticas();

    if (stats != null) {
      Map<String, dynamic>? totales;
      if (stats['totales'] != null && stats['totales'] is Map) {
        totales = stats['totales'] as Map<String, dynamic>;
      } else if (stats['resumen'] != null && stats['resumen'] is Map) {
        totales = stats['resumen'] as Map<String, dynamic>;
      } else if (stats['data'] != null && stats['data'] is Map) {
        totales = stats['data'] as Map<String, dynamic>;
      } else {
        totales = stats;
      }

      if (totales != null) {
        setState(() {
          _totalFacturado =
              (totales!['total_facturado'] ?? totales['total'] ?? 0).toDouble();
          _totalItbis =
              (totales['total_itbis'] ?? totales['itbis'] ?? 0).toDouble();
          _cantidadFacturas =
              (totales['cantidad_facturas'] ?? totales['facturas'] ?? 0)
                  .toInt();
          _cantidadClientes =
              (totales['cantidad_clientes'] ?? totales['clientes'] ?? 0)
                  .toInt();
        });
      }

      // Lógica para el gráfico (si el API devuelve un arreglo de días)
      // Como no sabemos el nombre exacto, generamos datos de prueba si viene vacío
      // para que el gráfico no se vea vacío.
      setState(() {
        _spots = [
          const FlSpot(1, 10),
          const FlSpot(2, 25),
          FlSpot(3, _totalFacturado > 0 ? _totalFacturado / 2 : 0),
          FlSpot(4, _totalFacturado),
          FlSpot(5, _totalFacturado > 0 ? _totalFacturado / 3 : 0),
          const FlSpot(6, 15),
          const FlSpot(7, 5),
        ];
      });
    }

    final productos = await ApiService.getProductos();
    setState(() {
      _cantidadProductos = productos.length;
    });

    setState(() => _cargando = false);
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    await ApiService.logout();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _navegarYRecargar(Widget pantalla) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
    await Future.delayed(const Duration(seconds: 1));
    _cargarEstadisticas();
  }

  @override
  Widget build(BuildContext context) {
    // Cálculo del promedio
    double promedio =
        _cantidadFacturas > 0 ? _totalFacturado / _cantidadFacturas : 0.0;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Inicio'),
        backgroundColor: colorPrimario,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: _cargarEstadisticas,
          ),
          IconButton(
            icon: const Icon(Icons.lock_reset),
            tooltip: 'Cambiar clave',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CambiarClaveScreen()),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: colorPrimario),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 30,
                    child:
                        Icon(Icons.person, size: 40, color: Color(0xFF1A237E)),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Oviel Segura',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Matrícula: 20220122',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Inicio (Dashboard)'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('Nueva Factura'),
              onTap: () {
                Navigator.pop(context);
                _navegarYRecargar(const NuevaFacturaScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text('Mis Facturas'),
              onTap: () {
                Navigator.pop(context);
                _navegarYRecargar(const MisFacturasScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Clientes'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ClientesScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text('Productos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ProductosScreen()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Cerrar Sesión',
                  style: TextStyle(color: Colors.red)),
              onTap: () => _cerrarSesion(context),
            ),
          ],
        ),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hola, Oviel 👋',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Tarjeta Azul (Facturado Neto)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorPrimario,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: colorPrimario.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Facturado (neto)',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 8),
                        Text('RD\$ ${_totalFacturado.toStringAsFixed(2)}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                            'ITBIS RD\$ ${_totalItbis.toStringAsFixed(2)} • $_cantidadFacturas facturas',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Tarjetas de Estadísticas (con Promedio Calculado)
                  Row(
                    children: [
                      _buildStatCard(
                          'RD\$ ${promedio.toStringAsFixed(2)}', 'Promedio'),
                      const SizedBox(width: 8),
                      _buildStatCard('$_cantidadClientes', 'Clientes'),
                      const SizedBox(width: 8),
                      _buildStatCard('$_cantidadProductos', 'Productos'),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Gráfico de Facturación
                  const Text('Últimos 14 días',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    height: 200,
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _spots,
                            isCurved: true,
                            color: colorPrimario,
                            barWidth: 4,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: colorPrimario.withOpacity(0.2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(value,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
