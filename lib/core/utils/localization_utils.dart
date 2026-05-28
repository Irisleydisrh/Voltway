import 'package:intl/intl.dart';

class LocalizationUtils {
  static final DateFormat _dateFormatter = DateFormat('dd/MM/yyyy', 'es');
  static final DateFormat _timeFormatter = DateFormat('HH:mm', 'es');
  static final DateFormat _dateTimeFormatter = DateFormat('dd/MM/yyyy HH:mm', 'es');

  static String formatDate(DateTime date) {
    return _dateFormatter.format(date);
  }

  static String formatTime(DateTime date) {
    return _timeFormatter.format(date);
  }

  static String formatDateTime(DateTime date) {
    return _dateTimeFormatter.format(date);
  }

  static String getConnectorTypeName(String type) {
    switch (type.toLowerCase()) {
      case 'type1':
      case 'tipo1':
        return 'Tipo 1';
      case 'type2':
      case 'tipo2':
        return 'Tipo 2';
      case 'ccs':
        return 'CCS';
      case 'chademo':
        return 'CHAdeMO';
      case 'tesla':
        return 'Tesla';
      case 'gb/t':
        return 'GB/T';
      default:
        return type;
    }
  }

  static String getStationStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return 'Disponible';
      case 'occupied':
        return 'Ocupada';
      case 'partially_occupied':
        return 'Parcialmente Ocupada';
      case 'maintenance':
        return 'En Mantenimiento';
      case 'offline':
        return 'Fuera de Servicio';
      default:
        return status;
    }
  }

  static String getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Lunes';
      case 2:
        return 'Martes';
      case 3:
        return 'Miércoles';
      case 4:
        return 'Jueves';
      case 5:
        return 'Viernes';
      case 6:
        return 'Sábado';
      case 7:
        return 'Domingo';
      default:
        return '';
    }
  }

  static String getMonthName(int month) {
    switch (month) {
      case 1:
        return 'Enero';
      case 2:
        return 'Febrero';
      case 3:
        return 'Marzo';
      case 4:
        return 'Abril';
      case 5:
        return 'Mayo';
      case 6:
        return 'Junio';
      case 7:
        return 'Julio';
      case 8:
        return 'Agosto';
      case 9:
        return 'Septiembre';
      case 10:
        return 'Octubre';
      case 11:
        return 'Noviembre';
      case 12:
        return 'Diciembre';
      default:
        return '';
    }
  }

  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month && start.day == end.day) {
      return '${formatDate(start)} ${formatTime(start)} - ${formatTime(end)}';
    }
    return '${formatDateTime(start)} - ${formatDateTime(end)}';
  }

  static String getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Hace un momento';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return 'Hace $minutes ${minutes == 1 ? 'minuto' : 'minutos'}';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'Hace $hours ${hours == 1 ? 'hora' : 'horas'}';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return 'Hace $days ${days == 1 ? 'día' : 'días'}';
    } else {
      return formatDate(date);
    }
  }
} 
