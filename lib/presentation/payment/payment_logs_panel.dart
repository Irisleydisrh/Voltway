import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:voltway/data/datasources/payment/payment_webhook_handler.dart';

class PaymentLogsPanel extends StatefulWidget {
  const PaymentLogsPanel({super.key});

  @override
  State<PaymentLogsPanel> createState() => _PaymentLogsPanelState();
}

class _PaymentLogsPanelState extends State<PaymentLogsPanel> {
  final PaymentWebhookHandler _webhookHandler = PaymentWebhookHandler();
  final ScrollController _scrollController = ScrollController();

  LogLevel? _filterLevel;
  final List<LogEntry> _logs = [];

  @override
  void initState() {
    super.initState();

    _webhookHandler.logStream.listen((log) {
      if (_filterLevel == null || log.level == _filterLevel) {
        setState(() => _logs.add(log));
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent + 60,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Color _colorByLevel(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return Colors.grey;
      case LogLevel.info:
        return Colors.blue;
      case LogLevel.warning:
        return Colors.orange;
      case LogLevel.error:
        return Colors.red;
    }
  }

  IconData _iconByLevel(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return Icons.bug_report;
      case LogLevel.info:
        return Icons.info;
      case LogLevel.warning:
        return Icons.warning;
      case LogLevel.error:
        return Icons.error;
    }
  }

  Future<void> _exportLogsToCSV() async {
    if (_logs.isEmpty) return;

    final csvLines = <String>[];
    csvLines.add('timestamp,paymentId,status,errorMessage,level,message');
    for (final log in _logs) {
      final line = [
        log.timestamp.toIso8601String(),
        log.paymentId ?? '',
        log.status ?? '',
        log.errorMessage?.replaceAll(',', ';') ?? '',
        log.level.name,
        log.message.replaceAll(',', ';'),
      ].join(',');
      csvLines.add(line);
    }

    final csvString = csvLines.join('\n');
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/payment_logs.csv');
    await file.writeAsString(csvString);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logs exportados a ${file.path}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Botones de filtro + exportar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _filterButton(LogLevel.info, 'Info', Colors.blue),
              _filterButton(LogLevel.warning, 'Warning', Colors.orange),
              _filterButton(LogLevel.error, 'Error', Colors.red),
              _filterButton(null, 'Todos', Colors.grey),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: _exportLogsToCSV,
                icon: const Icon(Icons.download),
                label: const Text('Exportar CSV'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(8),
            color: Colors.black12,
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final log = _logs[index];
                return Card(
                  color: _colorByLevel(log.level).withValues(alpha: 0.1),
                  child: ListTile(
                    leading: Icon(_iconByLevel(log.level), color: _colorByLevel(log.level)),
                    title: Text(
                      log.message,
                      style: TextStyle(color: _colorByLevel(log.level), fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (log.paymentId != null) Text('Payment ID: ${log.paymentId}'),
                        if (log.status != null) Text('Status: ${log.status}'),
                        if (log.errorMessage != null) Text('Error: ${log.errorMessage}'),
                        Text('Timestamp: ${log.timestamp.toIso8601String()}'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(
                          text:
                              '${log.timestamp.toIso8601String()} | ${log.paymentId ?? ''} | ${log.status ?? ''} | ${log.errorMessage ?? ''} | ${log.message}',
                        ));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Log copiado al portapapeles')),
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
    );
  }

  Widget _filterButton(LogLevel? level, String label, Color color) {
    final isSelected = _filterLevel == level;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton(
        onPressed: () => setState(() => _filterLevel = level),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? color : color.withValues(alpha: 0.5),
        ),
        child: Text(label),
      ),
    );
  }
}
