import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Preguntas Frecuentes',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildFAQCard(
            'Cómo reservar una estación de carga',
            'Para reservar una estación, selecciona la estación deseada en el mapa, '
            'verifica su disponibilidad y presiona el botón "Reservar". Podrás elegir '
            'la fecha y hora de tu reserva.',
          ),
          _buildFAQCard(
            'Métodos de pago aceptados',
            'Aceptamos pagos a través de ENZONA y Transfermóvil. También puedes '
            'vincular tu tarjeta de crédito o débito para pagos automáticos.',
          ),
          _buildFAQCard(
            'Problemas con la carga',
            'Si experimentas problemas durante la carga, primero verifica la conexión '
            'del cable. Si el problema persiste, contacta a nuestro soporte técnico '
            'desde la sección de Soporte.',
          ),
          _buildFAQCard(
            'Cancelar una reserva',
            'Puedes cancelar tu reserva hasta 1 hora antes del horario programado. '
            'Ve a la sección "Mis Reservas" en tu perfil y selecciona la reserva que '
            'deseas cancelar.',
          ),
          _buildFAQCard(
            'Tipos de conectores disponibles',
            'Nuestras estaciones soportan los siguientes tipos de conectores:\n'
            '• Tipo 1 (SAE J1772)\n'
            '• Tipo 2 (Mennekes)\n'
            '• CCS (Combo)\n'
            '• CHAdeMO\n'
            '• GB/T',
          ),
          _buildFAQCard(
            'Horario de atención',
            'Nuestras estaciones están disponibles las 24 horas del día, los 7 días '
            'de la semana. El soporte técnico está disponible de 8:00 AM a 8:00 PM.',
          ),
          _buildFAQCard(
            'Reportar una estación fuera de servicio',
            'Si encuentras una estación que no funciona correctamente, repórtala '
            'usando el botón "Reportar Problema" en la pantalla de detalles de la '
            'estación o contacta a soporte técnico.',
          ),
        ],
      ),
    );
  }

  Widget _buildFAQCard(String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: GoogleFonts.poppins(
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 
