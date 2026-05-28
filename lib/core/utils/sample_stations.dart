// import 'package:cloud_firestore/cloud_firestore.dart';

class SampleStations {
  static final List<Map<String, dynamic>> stations = [
    {
      'name': 'Cupet 23 y Malecón',
      'location': {'latitude': 23.1451, 'longitude': -82.3802},
      'connectors': ['Tipo 2', 'CCS'],
      'totalSpots': 6,
      'availableSpots': 3,
      'estimatedWaitTime': 10,
      'status': 'available',
      'isFastCharging': true,
      'allowsReservation': true,
      'address': 'Calle 23 y Malecón, Vedado, La Habana',
      'rating': 4.2,
      'pricePerKwh': 0.15,
      'operatingHours': {
        'monday': '24/7',
        'tuesday': '24/7',
        'wednesday': '24/7',
        'thursday': '24/7',
        'friday': '24/7',
        'saturday': '24/7',
        'sunday': '24/7',
      },
    },
    {
      'name': 'Cupet 25 y G',
      'location': {'latitude': 23.1355, 'longitude': -82.3901},
      'connectors': ['Tipo 2', 'CHAdeMO'],
      'totalSpots': 4,
      'availableSpots': 2,
      'estimatedWaitTime': 20,
      'status': 'partiallyOccupied',
      'isFastCharging': false,
      'allowsReservation': false,
      'address': 'Calle 25 y G, Vedado, La Habana',
      'rating': 3.9,
      'pricePerKwh': 0.13,
      'operatingHours': {
        'monday': '06:00-22:00',
        'tuesday': '06:00-22:00',
        'wednesday': '06:00-22:00',
        'thursday': '06:00-22:00',
        'friday': '06:00-22:00',
        'saturday': '07:00-20:00',
        'sunday': '07:00-20:00',
      },
    },
    {
      'name': 'Cupet Infanta y Manglar',
      'location': {'latitude': 23.1207, 'longitude': -82.3932},
      'connectors': ['Tipo 1', 'Tipo 2'],
      'totalSpots': 5,
      'availableSpots': 1,
      'estimatedWaitTime': 30,
      'status': 'partiallyOccupied',
      'isFastCharging': false,
      'allowsReservation': false,
      'address': 'Infanta y Manglar, Cerro, La Habana',
      'rating': 3.7,
      'pricePerKwh': 0.12,
      'operatingHours': {
        'monday': '07:00-21:00',
        'tuesday': '07:00-21:00',
        'wednesday': '07:00-21:00',
        'thursday': '07:00-21:00',
        'friday': '07:00-21:00',
        'saturday': '08:00-18:00',
        'sunday': '08:00-18:00',
      },
    },
    {
      'name': 'Cupet Línea y L',
      'location': {'latitude': 23.1421, 'longitude': -82.3907},
      'connectors': ['Tipo 2', 'CCS', 'CHAdeMO'],
      'totalSpots': 8,
      'availableSpots': 6,
      'estimatedWaitTime': 0,
      'status': 'available',
      'isFastCharging': true,
      'allowsReservation': true,
      'address': 'Línea y L, Vedado, La Habana',
      'rating': 4.5,
      'pricePerKwh': 0.16,
      'operatingHours': {
        'monday': '24/7',
        'tuesday': '24/7',
        'wednesday': '24/7',
        'thursday': '24/7',
        'friday': '24/7',
        'saturday': '24/7',
        'sunday': '24/7',
      },
    },
    {
      'name': 'Cupet Boyeros y Camagüey',
      'location': {'latitude': 23.0991, 'longitude': -82.3837},
      'connectors': ['Tipo 2', 'CCS'],
      'totalSpots': 7,
      'availableSpots': 4,
      'estimatedWaitTime': 15,
      'status': 'available',
      'isFastCharging': true,
      'allowsReservation': true,
      'address': 'Boyeros y Camagüey, Plaza, La Habana',
      'rating': 4.0,
      'pricePerKwh': 0.14,
      'operatingHours': {
        'monday': '06:00-23:00',
        'tuesday': '06:00-23:00',
        'wednesday': '06:00-23:00',
        'thursday': '06:00-23:00',
        'friday': '06:00-23:00',
        'saturday': '07:00-22:00',
        'sunday': '07:00-22:00',
      },
    },
    {
      'name': 'Cupet 100 y Boyeros',
      'location': {'latitude': 23.0702, 'longitude': -82.3661},
      'connectors': ['Tipo 2', 'CCS', 'CHAdeMO'],
      'totalSpots': 10,
      'availableSpots': 8,
      'estimatedWaitTime': 0,
      'status': 'available',
      'isFastCharging': true,
      'allowsReservation': true,
      'address': '100 y Boyeros, Boyeros, La Habana',
      'rating': 4.6,
      'pricePerKwh': 0.17,
      'operatingHours': {
        'monday': '24/7',
        'tuesday': '24/7',
        'wednesday': '24/7',
        'thursday': '24/7',
        'friday': '24/7',
        'saturday': '24/7',
        'sunday': '24/7',
      },
    },
  ];

  static Future<void> addSampleStations() async {
    /*
    final firestore = FirebaseFirestore.instance;
    
    for (final station in stations) {
      try {
        await firestore.collection('stations').add({
          ...station,
          'createdAt': FieldValue.serverTimestamp(),
          'lastUpdated': FieldValue.serverTimestamp(),
        });
        print('Estación agregada: ${station['name']}');
      } catch (e) {
        print('Error al agregar estación ${station['name']}: $e');
      }
    }
    */
  }
} 
