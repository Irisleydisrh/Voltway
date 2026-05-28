import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:voltway/core/constants/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController _searchController = TextEditingController();
  final String _supportEmail = 'phase_mobile@gmail.com';

  // Controladores para el formulario de reporte
  final TextEditingController _reportTitleController = TextEditingController();
  final TextEditingController _reportDescriptionController =
      TextEditingController();
  String _selectedCategory = 'Estación de carga';
  final List<String> _categories = [
    'Estación de carga',
    'Problema de pago',
    'Error en la aplicación',
    'Otro'
  ];

  final Map<String, List<Map<String, String>>> _categoriesMap = {
    '👤 Cuenta y Perfil': [
      {
        'pregunta': '¿Cómo cambio mi contraseña?',
        'respuesta':
            'Ve a Perfil → Cambiar Contraseña → Ingresa tu contraseña actual y la nueva.'
      },
      {
        'pregunta': '¿Cómo elimino mi cuenta?',
        'respuesta':
            'Ve a Perfil → Configuración → Eliminar cuenta → Confirma la eliminación.'
      },
    ],
    '🔌 Carga del vehículo': [
      {
        'pregunta': '¿Cómo inicio una carga?',
        'respuesta':
            'Selecciona una estación en el mapa → Conecta tu vehículo → Inicia la carga desde la app.'
      },
      {
        'pregunta': '¿Qué hacer si la carga falla?',
        'respuesta':
            'Verifica la conexión → Reintenta la carga → Si persiste, contacta soporte.'
      },
    ],
    '💳 Pagos y facturación': [
      {
        'pregunta': '¿Cómo agrego una tarjeta?',
        'respuesta':
            'Ve a Perfil → Métodos de Pago → Agregar tarjeta → Completa los datos.'
      },
      {
        'pregunta': '¿Dónde veo mis recibos?',
        'respuesta':
            'Ve a Perfil → Historial de cargas → Selecciona una carga → Ver recibo.'
      },
    ],
    '📍 Estaciones de carga': [
      {
        'pregunta': '¿Qué significan los pines?',
        'respuesta':
            'Verde: disponible, Rojo: ocupada, Gris: fuera de servicio.'
      },
      {
        'pregunta': '¿Cómo reservo una estación?',
        'respuesta': 'Selecciona una estación → Reservar → Confirma la reserva.'
      },
    ],
    '📱 Aplicación y errores': [
      {
        'pregunta': 'La app no se abre, ¿qué hago?',
        'respuesta':
            'Verifica tu conexión → Cierra la app → Reinicia el dispositivo.'
      },
      {
        'pregunta': '¿Cómo actualizo la app?',
        'respuesta':
            'Ve a la tienda de aplicaciones → Busca Phase → Actualizar.'
      },
    ],
  };

  Future<void> _sendEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {
        'subject': 'Soporte Phase Mobile',
      },
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo abrir el cliente de correo'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showReportDialog() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: Text('Reportar un Problema',
            style: GoogleFonts.poppins(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                dropdownColor: AppTheme.surfaceColor,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Categoría del problema',
                  labelStyle: GoogleFonts.poppins(color: Colors.white70),
                ),
                items: _categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedCategory = newValue;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _reportTitleController,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Título del problema',
                  labelStyle: GoogleFonts.poppins(color: Colors.white70),
                  hintText: 'Describe brevemente el problema',
                  hintStyle: GoogleFonts.poppins(color: Colors.white38),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _reportDescriptionController,
                style: GoogleFonts.poppins(color: Colors.white),
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Descripción detallada',
                  labelStyle: GoogleFonts.poppins(color: Colors.white70),
                  hintText: 'Proporciona todos los detalles relevantes',
                  hintStyle: GoogleFonts.poppins(color: Colors.white38),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _reportTitleController.clear();
              _reportDescriptionController.clear();
            },
            child: Text('Cancelar',
                style: GoogleFonts.poppins(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen),
            onPressed: () async {
              if (_reportTitleController.text.isEmpty ||
                  _reportDescriptionController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Por favor completa todos los campos'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              // Mocked report insertion
              await Future.delayed(const Duration(seconds: 1));

              if (mounted) {
                Navigator.of(context).pop();
                _reportTitleController.clear();
                _reportDescriptionController.clear();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Reporte enviado exitosamente'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: Text('Enviar Reporte',
                style: GoogleFonts.poppins(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'No se pudo abrir $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Ayuda y Soporte',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        color: AppTheme.darkBackground,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ayuda y Soporte',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                // Buscador
                TextField(
                  controller: _searchController,
                  style: GoogleFonts.poppins(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: '🔍 Buscar en Soporte',
                    hintStyle: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.5)),
                    filled: true,
                    fillColor: AppTheme.surfaceColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Categorías
                ..._categoriesMap.entries.map((category) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.key,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...category.value.map((faq) {
                        return Card(
                          color: AppTheme.surfaceColor,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ExpansionTile(
                            iconColor: AppTheme.primaryBlue,
                            collapsedIconColor: Colors.white54,
                            title: Text(
                              faq['pregunta']!,
                              style: GoogleFonts.poppins(
                                  color: Colors.white, fontSize: 14),
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Text(
                                  faq['respuesta']!,
                                  style: GoogleFonts.poppins(
                                      color: Colors.white70, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                    ],
                  );
                }),
                // Contacto directo
                Center(
                  child: Column(
                    children: [
                      Text(
                        '❓ ¿Aún necesitas ayuda?',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Card(
                        color: AppTheme.surfaceColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue
                                        .withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.email,
                                      color: AppTheme.primaryBlue),
                                ),
                                title: Text(
                                  'Correo de Soporte',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  _supportEmail,
                                  style: GoogleFonts.poppins(
                                      color: Colors.white54, fontSize: 12),
                                ),
                                onTap: _sendEmail,
                              ),
                              const Divider(color: Colors.white10),
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryGreen
                                        .withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.report_problem,
                                      color: AppTheme.primaryGreen),
                                ),
                                title: Text(
                                  'Reportar un Problema',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  'Envía un reporte detallado',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white54, fontSize: 12),
                                ),
                                onTap: _showReportDialog,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                        onPressed: () => _launchUrl('tel:+5358203729'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.support_agent),
                        label: Text(
                          'Contactar Soporte Técnico',
                          style:
                              GoogleFonts.poppins(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _reportTitleController.dispose();
    _reportDescriptionController.dispose();
    super.dispose();
  }
}
