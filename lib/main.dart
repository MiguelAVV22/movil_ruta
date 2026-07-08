import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong2.dart';
import 'api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MicroRuta Movil',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF38BDF8), // Sky blue neon accent
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Dark slate blue
        cardColor: const Color(0xFF1E293B), // Card slate
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          secondary: Color(0xFF0EA5E9),
          surface: Color(0xFF1E293B),
          background: const Color(0xFF0F172A),
        ),
        useMaterial3: true,
      ),
      home: const MainContainer(),
    );
  }
}

class MainContainer extends StatefulWidget {
  const MainContainer({super.key});

  @override
  State<MainContainer> createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  int _selectedIndex = 0;
  final List<Widget> _screens = [
    const HomeScreen(),
    const PlannerScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.white.withOpacity(0.05),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: const Color(0xFF0F172A),
          selectedItemColor: const Color(0xFF38BDF8),
          unselectedItemColor: Colors.white.withOpacity(0.4),
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.directions_bus_filled_outlined),
              activeIcon: Icon(Icons.directions_bus_filled),
              label: 'Líneas',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.route_outlined),
              activeIcon: Icon(Icons.route),
              label: 'Planificador',
            ),
          ],
        ),
      ),
    );
  }
}

// Helper to convert HEX colors safely
Color hexToColor(String? hexString) {
  if (hexString == null || hexString.isEmpty) return const Color(0xFF38BDF8);
  final buffer = StringBuffer();
  if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
  buffer.write(hexString.replaceFirst('#', ''));
  try {
    return Color(int.parse(buffer.toString(), radix: 16));
  } catch (_) {
    return const Color(0xFF38BDF8);
  }
}

// SCREEN 1: HOME / LINES
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _lineas = [];
  bool _loading = true;
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchLineas();
  }

  Future<void> _fetchLineas() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.getLineas(search: _searchQuery);
      setState(() {
        _lineas = res;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _showSettingsDialog() {
    final controller = TextEditingController(text: ApiService.baseUrl);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configurar Servidor API'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Configura la dirección de tu backend (usar 10.0.2.2 en Emuladores de Android, localhost en iOS o la IP de tu PC en dispositivos físicos).',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'URL base del API',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.dns),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              ApiService.customBaseUrl = controller.text;
              Navigator.pop(context);
              _fetchLineas();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF38BDF8).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.directions_transit, color: Color(0xFF38BDF8)),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MicroRuta',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  'Transporte Urbano',
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettingsDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchLineas,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),
              // Search bar
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar línea de microbús...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = "");
                            _fetchLineas();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF1E293B),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (val) {
                  setState(() => _searchQuery = val);
                },
                onSubmitted: (_) => _fetchLineas(),
              ),
              const SizedBox(height: 20),
              const Text(
                'Líneas Disponibles',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _lineas.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off, size: 64, color: Colors.grey.withOpacity(0.5)),
                                const SizedBox(height: 10),
                                const Text('No se encontraron líneas', style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _lineas.length,
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final l = _lineas[index];
                              final color = hexToColor(l['color_linea']);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E293B),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: color.withOpacity(0.3),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: color.withOpacity(0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  leading: CircleAvatar(
                                    backgroundColor: color.withOpacity(0.15),
                                    radius: 24,
                                    child: Icon(Icons.directions_bus, color: color, size: 28),
                                  ),
                                  title: Text(
                                    l['nombre_linea'] ?? 'Línea Sin Nombre',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  subtitle: Row(
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l['color_linea'] ?? '',
                                        style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => LineDetailScreen(lineaId: l['id']),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SCREEN 2: LINE DETAIL WITH MAP
class LineDetailScreen extends StatefulWidget {
  final int lineaId;
  const LineDetailScreen({super.key, required this.lineaId});

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _detalle;
  List<dynamic> _recorridos = [];
  bool _loading = true;
  int _activeRutaIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final detail = await ApiService.getLineaDetalle(widget.lineaId);
      final recorrido = await ApiService.getRecorridoLinea(widget.lineaId);
      setState(() {
        _detalle = detail;
        _recorridos = recorrido;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_detalle == null) {
      return const Scaffold(
        body: Center(child: Text('Error al cargar datos.')),
      );
    }

    final color = hexToColor(_detalle!['color_linea']);
    final rutas = _detalle!['rutas'] as List<dynamic>;

    // Gather points for active route
    List<LatLng> polylinePoints = [];
    List<Marker> markers = [];
    List<dynamic> activeStops = [];

    if (rutas.isNotEmpty && _activeRutaIndex < rutas.length) {
      final activeRuta = rutas[_activeRutaIndex];
      activeStops = activeRuta['puntos'] as List<dynamic>;
      for (var p in activeStops) {
        final lat = p['latitud'] as double;
        final lon = p['longitud'] as double;
        final pos = LatLng(lat, lon);
        polylinePoints.add(pos);

        if (p['stop'] == true) {
          markers.add(
            Marker(
              point: pos,
              width: 32,
              height: 32,
              child: GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => Container(
                      padding: const EdgeInsets.all(20),
                      color: const Color(0xFF1E293B),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.place, color: color),
                              const SizedBox(width: 10),
                              const Text('Parada de Microbús', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Text(
                            p['descripcion'] ?? 'Parada sin descripción',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 10),
                          Text('Lat: $lat, Lon: $lon', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.5),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.place, color: Colors.white, size: 16),
                ),
              ),
            ),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_detalle!['nombre_linea'] ?? 'Detalle'),
        backgroundColor: const Color(0xFF0F172A),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAll,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: color,
          tabs: const [
            Tab(icon: Icon(Icons.map), text: 'Ver Mapa'),
            Tab(icon: Icon(Icons.list), text: 'Paradas'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Select route type (Salida / Retorno)
          if (rutas.length > 1)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              color: const Color(0xFF1E293B).withOpacity(0.5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  rutas.length,
                  (index) => ChoiceChip(
                    label: Text(rutas[index]['tipo_ruta'] ?? 'Ruta'),
                    selected: _activeRutaIndex == index,
                    selectedColor: color,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _activeRutaIndex = index;
                        });
                      }
                    },
                  ),
                ),
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // MAP TAB
                polylinePoints.isEmpty
                    ? const Center(child: Text('Sin datos geográficos'))
                    : FlutterMap(
                        options: MapOptions(
                          initialCenter: polylinePoints[polylinePoints.length ~/ 2],
                          initialZoom: 13.5,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.microruta.movil',
                          ),
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: polylinePoints,
                                strokeWidth: 5.0,
                                color: color,
                              ),
                            ],
                          ),
                          MarkerLayer(markers: markers),
                        ],
                      ),
                // STOPS LIST TAB
                activeStops.isEmpty
                    ? const Center(child: Text('No hay paradas registradas'))
                    : ListView.builder(
                        itemCount: activeStops.length,
                        itemBuilder: (context, index) {
                          final stop = activeStops[index];
                          final isStop = stop['stop'] == true;
                          return ListTile(
                            leading: Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isStop ? color.withOpacity(0.15) : Colors.grey.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${stop['orden']}',
                                style: TextStyle(
                                  color: isStop ? color : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              stop['descripcion'] ?? 'Punto ${stop['orden']}',
                              style: TextStyle(
                                fontWeight: isStop ? FontWeight.bold : FontWeight.normal,
                                color: isStop ? Colors.white : Colors.white.withOpacity(0.6),
                              ),
                            ),
                            subtitle: Text('Distancia: ${stop['distancia_acumulada']} m'),
                            trailing: isStop
                                ? Icon(Icons.place, color: color)
                                : const Icon(Icons.lens, size: 8, color: Colors.grey),
                          );
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// SCREEN 3: TRIP PLANNER
class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  List<dynamic> _stops = [];
  bool _loadingStops = true;
  dynamic _origen;
  dynamic _destino;

  List<dynamic> _planes = [];
  bool _calculating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStops();
  }

  Future<void> _loadStops() async {
    setState(() => _loadingStops = true);
    try {
      final res = await ApiService.getPuntos(stopOnly: true);
      setState(() {
        _stops = res;
        _loadingStops = false;
      });
    } catch (e) {
      setState(() => _loadingStops = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _calcularPlan() async {
    if (_origen == null || _destino == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione origen y destino')),
      );
      return;
    }
    setState(() {
      _calculating = true;
      _planes = [];
      _errorMessage = null;
    });

    try {
      final res = await ApiService.calcularRuta(_origen['id'], _destino['id']);
      setState(() {
        _planes = res;
        _calculating = false;
      });
    } catch (e) {
      setState(() {
        _calculating = false;
        _errorMessage = e.toString().replaceAll("Exception: ", "");
      });
    }
  }

  void _showStopSelector(bool isOrigen) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        List<dynamic> filteredStops = List.from(_stops);
        return StatefulBuilder(
          builder: (context, setModalState) => Container(
            height: MediaQuery.of(context).size.height * 0.75,
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF1E293B),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOrigen ? 'Seleccionar Origen' : 'Seleccionar Destino',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Filtrar paradas...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    setModalState(() {
                      filteredStops = _stops
                          .where((s) => (s['descripcion'] as String)
                              .toLowerCase()
                              .contains(val.toLowerCase()))
                          .toList();
                    });
                  },
                ),
                const SizedBox(height: 15),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredStops.length,
                    itemBuilder: (context, index) {
                      final stop = filteredStops[index];
                      return ListTile(
                        leading: const Icon(Icons.place, color: Color(0xFF38BDF8)),
                        title: Text(stop['descripcion'] ?? 'Parada'),
                        subtitle: Text('ID: ${stop['id']}'),
                        onTap: () {
                          setState(() {
                            if (isOrigen) {
                              _origen = stop;
                            } else {
                              _destino = stop;
                            }
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Planificador de Viajes'),
        backgroundColor: const Color(0xFF0F172A),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Stop Selection Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => _showStopSelector(true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.my_location, color: Colors.green),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              _origen != null ? _origen['descripcion'] : 'Punto de Origen...',
                              style: TextStyle(
                                color: _origen != null ? Colors.white : Colors.white.withOpacity(0.5),
                              ),
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _showStopSelector(false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.place, color: Colors.red),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              _destino != null ? _destino['descripcion'] : 'Punto de Destino...',
                              style: TextStyle(
                                color: _destino != null ? Colors.white : Colors.white.withOpacity(0.5),
                              ),
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF38BDF8),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.alt_route),
                      label: const Text('Calcular Ruta Óptima', style: TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: _calculating ? null : _calcularPlan,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Results list
            Expanded(
              child: _calculating
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 15),
                          Text('Calculando el mejor camino...', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : _errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline, color: Colors.red, size: 48),
                              const SizedBox(height: 10),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        )
                      : _planes.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.route, size: 64, color: Colors.white.withOpacity(0.1)),
                                  const SizedBox(height: 10),
                                  const Text('Define un origen y destino para empezar.', style: TextStyle(color: Colors.grey)),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: _planes.length,
                              itemBuilder: (context, index) {
                                final plan = _planes[index];
                                final lines = plan['lineas_utilizadas'] as List<dynamic>;
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  color: const Color(0xFF1E293B),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(16),
                                    title: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('Opción ${plan['plan']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                        Text(
                                          '${plan['tiempo_total_minutos']} mins',
                                          style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ],
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 8),
                                        Text('Distancia: ${plan['distancia_total_metros']} m'),
                                        Text('Transbordos: ${plan['numero_transbordos']}'),
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 8,
                                          children: lines
                                              .map(
                                                (l) => Chip(
                                                  label: Text(l, style: const TextStyle(fontSize: 10)),
                                                  backgroundColor: const Color(0xFF38BDF8).withOpacity(0.15),
                                                  side: BorderSide.none,
                                                  padding: EdgeInsets.zero,
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      ],
                                    ),
                                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => PlanDetailScreen(plan: plan),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

// SCREEN 4: DETAILED PLAN TIMELINE & MAP
class PlanDetailScreen extends StatelessWidget {
  final Map<String, dynamic> plan;
  const PlanDetailScreen({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final pasos = plan['pasos'] as List<dynamic>;

    // Prepare points for map
    List<LatLng> mapPoints = [];
    List<Marker> markers = [];

    for (var i = 0; i < pasos.length; i++) {
      final p = pasos[i];
      final pos = LatLng(p['latitud'], p['longitud']);
      mapPoints.add(pos);

      // Add markers for key points (start, end, transfer)
      if (i == 0 || i == pasos.length - 1 || p['es_transferencia'] == true) {
        markers.add(
          Marker(
            point: pos,
            width: 32,
            height: 32,
            child: Container(
              decoration: BoxDecoration(
                color: i == 0
                    ? Colors.green
                    : i == pasos.length - 1
                        ? Colors.red
                        : Colors.orange,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                i == 0
                    ? Icons.play_arrow
                    : i == pasos.length - 1
                        ? Icons.flag
                        : Icons.alt_route,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Itinerario de Viaje ${plan['plan']}'),
        backgroundColor: const Color(0xFF0F172A),
      ),
      body: Column(
        children: [
          // MINI MAP PREVIEW
          SizedBox(
            height: 250,
            child: mapPoints.isEmpty
                ? const Center(child: Text('Sin datos geográficos'))
                : FlutterMap(
                    options: MapOptions(
                      initialCenter: mapPoints[mapPoints.length ~/ 2],
                      initialZoom: 14.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.microruta.movil',
                      ),
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: mapPoints,
                            strokeWidth: 5.0,
                            color: const Color(0xFF38BDF8),
                          ),
                        ],
                      ),
                      MarkerLayer(markers: markers),
                    ],
                  ),
          ),
          // SUMMARY
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF1E293B),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timer, color: Color(0xFF38BDF8)),
                    const SizedBox(width: 8),
                    Text('${plan['tiempo_total_minutos']} mins', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.space_bar, color: Color(0xFF38BDF8)),
                    const SizedBox(width: 8),
                    Text('${plan['distancia_total_metros']} m', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.compare_arrows, color: Color(0xFF38BDF8)),
                    const SizedBox(width: 8),
                    Text('${plan['numero_transbordos']} trans.', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          // STEPS TIMELINE
          Expanded(
            child: ListView.builder(
              itemCount: pasos.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final paso = pasos[index];
                final bool isStart = index == 0;
                final bool isEnd = index == pasos.length - 1;
                final bool isTransfer = paso['es_transferencia'] == true;

                IconData stepIcon = Icons.place;
                Color stepColor = Colors.grey;

                if (isStart) {
                  stepIcon = Icons.my_location;
                  stepColor = Colors.green;
                } else if (isEnd) {
                  stepIcon = Icons.flag;
                  stepColor = Colors.red;
                } else if (isTransfer) {
                  stepIcon = Icons.transfer_within_a_station;
                  stepColor = Colors.orange;
                } else if (paso['nombre_linea'] != null) {
                  stepIcon = Icons.directions_bus;
                  stepColor = const Color(0xFF38BDF8);
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeline line + dot
                    Column(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: stepColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(stepIcon, color: stepColor, size: 20),
                        ),
                        if (!isEnd)
                          Container(
                            width: 2,
                            height: 60,
                            color: Colors.white.withOpacity(0.1),
                          ),
                      ],
                    ),
                    const SizedBox(width: 15),
                    // Step Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            paso['descripcion'] ?? 'Parada',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          if (paso['nombre_linea'] != null)
                            Row(
                              children: [
                                const Icon(Icons.directions_bus, size: 12, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  'Subir a: ${paso['nombre_linea']}',
                                  style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 13, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          if (isTransfer)
                            const Text(
                              'Realizar transbordo aquí',
                              style: TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                          if (paso['distancia_acumulada'] != null && paso['distancia_acumulada'] > 0)
                            Text(
                              'Distancia parcial: ${paso['distancia_acumulada']} m',
                              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
                            ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
