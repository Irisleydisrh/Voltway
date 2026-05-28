import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voltway/core/constants/app_theme.dart';

class MaintenanceDetailScreen extends StatelessWidget {
  final Map<String, dynamic> maintenance;

  const MaintenanceDetailScreen({
    super.key,
    required this.maintenance,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: Text(
          'Detalles de Mantenimiento',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.darkBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.build_circle,
                          color: AppTheme.primaryGreen,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (maintenance['title'] as String?) ?? 'Revisión General',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Fecha: ${(maintenance['date'] as String?) ?? 'No disponible'}',
                              style: GoogleFonts.poppins(
                                color: AppTheme.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Servicios Realizados'),
                  const SizedBox(height: 16),
                  ..._buildServicesList((maintenance['services'] as List<dynamic>?) ?? []),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Observaciones'),
                  const SizedBox(height: 12),
                  Text(
                    (maintenance['observations'] as String?) ?? 'Sin observaciones',
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Próximo Mantenimiento'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event, color: AppTheme.primaryBlue, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          (maintenance['nextService'] as String?) ?? 'No programado',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if ((maintenance['documents'] as List<dynamic>?)?.isNotEmpty ?? false) ...[
              const SizedBox(height: 32),
              _buildSectionTitle('Documentos Adjuntos'),
              const SizedBox(height: 16),
              ...(maintenance['documents'] as List<dynamic>).map<Widget>((doc) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.description, color: AppTheme.primaryBlue),
                      title: Text(
                        (doc['name'] as String?) ?? 'Documento',
                        style: GoogleFonts.poppins(color: Colors.white),
                      ),
                      trailing: const Icon(Icons.download, color: AppTheme.primaryGreen),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Descargando documento...'),
                            backgroundColor: AppTheme.primaryBlue,
                          ),
                        );
                      },
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryGreen,
      ),
    );
  }

  List<Widget> _buildServicesList(List<dynamic> services) {
    if (services.isEmpty) {
      return [
        Text(
          'No se registraron servicios específicos',
          style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 14),
        )
      ];
    }
    return services.map<Widget>((service) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppTheme.primaryGreen,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                service.toString(),
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 15),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

