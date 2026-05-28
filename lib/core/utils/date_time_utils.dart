class DateTimeUtils {
  static DateTime get currentUtc => DateTime.now().toUtc();
  
  static bool isValidOperatingHour(String timeRange) {
    if (timeRange == 'closed') return true;
    
    final parts = timeRange.split('-');
    if (parts.length != 2) return false;
    
    try {
      final start = _parseTimeString(parts[0]);
      final end = _parseTimeString(parts[1]);
      return start != null && end != null;
    } catch (_) {
      return false;
    }
  }
  
  static DateTime? _parseTimeString(String time) {
    final parts = time.trim().split(':');
    if (parts.length != 2) return null;
    
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }
  
  static bool isWithinOperatingHours(String timeRange, DateTime dateTime) {
    if (timeRange == 'closed') return false;
    
    final parts = timeRange.split('-');
    if (parts.length != 2) return false;
    
    final start = _parseTimeString(parts[0]);
    final end = _parseTimeString(parts[1]);
    
    if (start == null || end == null) return false;
    
    final time = DateTime(start.year, start.month, start.day, 
      dateTime.hour, dateTime.minute);
      
    return time.isAfter(start) && time.isBefore(end);
  }
} 
