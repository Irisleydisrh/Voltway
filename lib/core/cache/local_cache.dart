import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalCache {
  final SharedPreferences _prefs;
  static const String _stationsKey = 'cached_stations';
  static const String _userReservationsKey = 'user_reservations';
  static const Duration _cacheDuration = Duration(minutes: 30);

  LocalCache(this._prefs);

  Future<void> cacheStations(List<Map<String, dynamic>> stations) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final data = {
      'timestamp': timestamp,
      'data': stations,
    };
    await _prefs.setString(_stationsKey, jsonEncode(data));
  }

  Future<List<Map<String, dynamic>>?> getCachedStations() async {
    final cachedData = _prefs.getString(_stationsKey);
    if (cachedData == null) return null;

    final data = jsonDecode(cachedData) as Map<String, dynamic>;
    final timestamp = data['timestamp'] as int;
    final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;

    if (cacheAge > _cacheDuration.inMilliseconds) {
      await _prefs.remove(_stationsKey);
      return null;
    }

    return List<Map<String, dynamic>>.from(data['data'] as List);
  }

  Future<void> cacheUserReservations(String userId, List<Map<String, dynamic>> reservations) async {
    final key = '${_userReservationsKey}_$userId';
    await _prefs.setString(key, jsonEncode(reservations));
  }

  Future<List<Map<String, dynamic>>?> getCachedUserReservations(String userId) async {
    final key = '${_userReservationsKey}_$userId';
    final cachedData = _prefs.getString(key);
    if (cachedData == null) return null;

    return List<Map<String, dynamic>>.from(jsonDecode(cachedData) as List);
  }

  Future<void> clearCache() async {
    await _prefs.clear();
  }

  Future<void> invalidateStationsCache() async {
    await _prefs.remove(_stationsKey);
  }

  Future<void> invalidateUserReservationsCache(String userId) async {
    final key = '${_userReservationsKey}_$userId';
    await _prefs.remove(key);
  }
} 
