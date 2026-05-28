import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:voltway/domain/entities/charging_session.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:share_plus/share_plus.dart';

enum PaymentProvider {
  enzona,
  transfermovil
}

class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();

  bool _isInitialized = false;
  final bool _isSimulationMode = true; // Modo simulación activado

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // En modo simulación, no necesitamos cargar variables de entorno
      if (_isSimulationMode) {
        debugPrint('Iniciando servicio de pago en modo simulación');
        _isInitialized = true;
        return;
      }

      // Cargar variables de entorno solo si no estamos en modo simulación
      await dotenv.load();
      _isInitialized = true;
    } catch (e) {
      debugPrint('Error al inicializar el servicio de pagos: $e');
      // En modo simulación, ignoramos los errores de inicialización
      if (_isSimulationMode) {
        _isInitialized = true;
      } else {
        throw Exception('Error al inicializar el servicio de pagos: $e');
      }
    }
  }

  Future<Map<String, dynamic>> createPayment({
    required ChargingSession session,
    required PaymentProvider provider,
    required String returnUrl,
    required String cancelUrl,
  }) async {
    if (!_isInitialized) await initialize();

    // Simular un retraso de red
    await Future.delayed(const Duration(seconds: 1));

    if (_isSimulationMode) {
      // Generar IDs de transacción simulados
      final transactionId = 'SIM_${DateTime.now().millisecondsSinceEpoch}';
      
      if (provider == PaymentProvider.enzona) {
        // Simular URL de pago de ENZONA
        return {
          'payment_url': 'https://enzona.simulacion.com/pay/$transactionId',
          'transaction_uuid': transactionId,
        };
      } else {
        // Simular código QR de Transfermovil
        return {
          'qr_code': 'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=transfermovil.simulacion.com/pay/$transactionId',
          'transaction_id': transactionId,
        };
      }
    }

    // Código real para cuando no estamos en modo simulación
    switch (provider) {
      case PaymentProvider.enzona:
        return await _createEnzonaPayment(session, returnUrl, cancelUrl);
      case PaymentProvider.transfermovil:
        return await _createTransfermovilPayment(session);
    }
  }

  Future<Map<String, dynamic>> checkPaymentStatus({
    required String transactionId,
    required PaymentProvider provider,
  }) async {
    if (_isSimulationMode) {
      // Simular verificación de estado
      await Future.delayed(const Duration(seconds: 1));
      return {
        'status': 'completed',
        'transaction_id': transactionId,
        'amount': 100.0,
        'currency': 'CUP',
      };
    }

    switch (provider) {
      case PaymentProvider.enzona:
        return await _checkEnzonaPaymentStatus(transactionId);
      case PaymentProvider.transfermovil:
        return await _checkTransfermovilPaymentStatus(transactionId);
    }
  }

  Future<void> cancelPayment({
    required String transactionId,
    required PaymentProvider provider,
  }) async {
    if (_isSimulationMode) {
      // Simular cancelación
      await Future.delayed(const Duration(seconds: 1));
      return;
    }

    switch (provider) {
      case PaymentProvider.enzona:
        await _cancelEnzonaPayment(transactionId);
        break;
      case PaymentProvider.transfermovil:
        await _cancelTransfermovilPayment(transactionId);
        break;
    }
  }

  Future<Map<String, dynamic>> _createEnzonaPayment(
    ChargingSession session,
    String returnUrl,
    String cancelUrl,
  ) async {
    throw UnimplementedError('Método no disponible en modo simulación');
  }

  Future<Map<String, dynamic>> _createTransfermovilPayment(ChargingSession session) async {
    throw UnimplementedError('Método no disponible en modo simulación');
  }

  Future<Map<String, dynamic>> _checkEnzonaPaymentStatus(String transactionId) async {
    throw UnimplementedError('Método no disponible en modo simulación');
  }

  Future<Map<String, dynamic>> _checkTransfermovilPaymentStatus(String transactionId) async {
    throw UnimplementedError('Método no disponible en modo simulación');
  }

  Future<void> _cancelEnzonaPayment(String transactionId) async {
    throw UnimplementedError('Método no disponible en modo simulación');
  }

  Future<void> _cancelTransfermovilPayment(String transactionId) async {
    throw UnimplementedError('Método no disponible en modo simulación');
  }

  Future<File> generateReceipt(ChargingSession session) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Recibo de Carga',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Fecha: ${session.startTime.toLocal()}',
                style: pw.TextStyle(fontSize: 14),
              ),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['Concepto', 'Detalle'],
                data: [
                  ['ID de Transacción', session.transactionId],
                  ['Estación', session.stationName],
                  ['Energía Consumida', '${session.energyDelivered} kWh'],
                  ['Duración', '${session.endTime?.difference(session.startTime).inMinutes ?? 0} minutos'],
                  ['Total', '${session.cost} CUP'],
                ],
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 14,
                ),
                cellStyle: pw.TextStyle(fontSize: 12),
                headerDecoration: pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                cellHeight: 30,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerRight,
                },
              ),
              pw.SizedBox(height: 40),
              pw.Text(
                '¡Gracias por su compra!',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          );
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File('${output.path}/recibo_${session.id}.pdf');
    await file.writeAsBytes(await pdf.save());
    
    return file;
  }

  Future<void> shareReceipt(ChargingSession session) async {
    final file = await generateReceipt(session);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Recibo de carga - ${session.stationName}',
    );
  }
} 
