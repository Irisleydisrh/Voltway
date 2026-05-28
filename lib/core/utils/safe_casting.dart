/// Extension methods for safe type casting and map access
extension SafeMapAccess on Map<String, dynamic> {
  /// Gets a value as a specific type, returning null if not present or wrong type
  T? getAs<T>(String key) => this[key] is T ? this[key] as T : null;

  /// Gets a value as a specific type with a default value
  T getAsOrDefault<T>(String key, T defaultValue) =>
      getAs<T>(key) ?? defaultValue;

  /// Gets an int value, handling both int and String representations
  int? getInt(String key) {
    final value = this[key];
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// Gets a double value, handling both double and String representations
  double? getDouble(String key) {
    final value = this[key];
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Gets a bool value, handling various representations
  bool? getBool(String key) {
    final value = this[key];
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return null;
  }

  /// Gets a DateTime from ISO string
  DateTime? getDateTime(String key) {
    final value = this[key];
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
