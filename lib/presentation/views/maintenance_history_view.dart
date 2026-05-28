import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/presentation/views/maintenance_detail_view.dart';

class MaintenanceHistoryScreen extends StatefulWidget {
  const MaintenanceHistoryScreen({super.key});

  @override
  State<MaintenanceHistoryScreen> createState() => _MaintenanceHistoryScreenState();
}

class _MaintenanceHistoryScreenState extends State<MaintenanceHistoryScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'Todos';
  final List<String> _filters = ['Todos', 'Este Mes', 'Últimos 3 Meses', 'Este Año'];

  // Datos de ejemplo - En producción vendrían de un servicio
  final List<Map<String, dynamic>> _maintenanceHistory = [
    {
      'title': 'Revisión General',
      'date': '01/03/2024',
      'type': 'Preventivo',
      'services': [
        'Revisión de batería',
        'Actualización de software',
        'Inspección de frenos',
      ],
      'observations': 'Todo en orden',
      'nextService': '01/04/2024',
    },
    {
      'title': 'Mantenimiento Programado',
      'date': '01/02/2024',
      'type': 'Programado',
      'services': [
        'Rotación de neumáticos',
        'Alineación y balanceo',
        'Revisión de suspensión',
      ],
      'observations': 'Se recomienda cambio de neumáticos en próximo servicio',
      'nextService': '01/03/2024',
    },
    // Más registros de mantenimiento...
  ];

  List<Map<String, dynamic>> get filteredHistory {
    return _maintenanceHistory.where((maintenance) {
      final title = maintenance['title'].toString().toLowerCase();
      final date = maintenance['date'].toString();
      final type = maintenance['type'].toString().toLowerCase();
      
      if (!title.contains(_searchQuery.toLowerCase()) &&
          !type.contains(_searchQuery.toLowerCase())) {
        return false;
      }

      if (_selectedFilter == 'Todos') return true;

      final maintenanceDate = DateTime.parse(
        date.split('/').reversed.join('-'),
      );
      final now = DateTime.now();

      switch (_selectedFilter) {
        case 'Este Mes':
          return maintenanceDate.year == now.year &&
              maintenanceDate.month == now.month;
        case 'Últimos 3 Meses':
          final threeMonthsAgo = now.subtract(const Duration(days: 90));
          return maintenanceDate.isAfter(threeMonthsAgo);
        case 'Este Año':
          return maintenanceDate.year == now.year;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Historial de Mantenimiento',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Barra de búsqueda
                TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Buscar mantenimiento...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Filtros
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            filter,
                            style: GoogleFonts.poppins(
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() => _selectedFilter = filter);
                          },
                          backgroundColor: Colors.grey[200],
                          selectedColor: Colors.blue.shade900,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: filteredHistory.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.build_circle_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No se encontraron registros',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredHistory.length,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (context, index) {
                        final maintenance = filteredHistory[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            title: Text(
                              maintenance['title'] as String,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  'Fecha: ${maintenance['date']}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  'Tipo: ${maintenance['type']}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.arrow_forward_ios),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MaintenanceDetailScreen(
                                      maintenance: maintenance,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implementar exportación de historial
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Exportando historial...'),
              duration: Duration(seconds: 2),
            ),
          );
        },
        child: const Icon(Icons.download),
      ),
    );
  }
} 
