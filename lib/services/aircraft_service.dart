// // lib/services/aircraft_service.dart
// // Abstraction layer between provider and data source.
// // Currently returns mock data. Replace the body of each method with
// // real HTTP calls (using the `http` package) when backend is ready.

// import '../models/aircraft_model.dart';

// class AircraftService {
//   // Future base URL — swap with real endpoint.
//   // static const String _baseUrl = 'https://your-api.example.com/api/v1';

//   /// Fetch all currently active aircraft.
//   Future<List<AircraftInfo>> fetchActiveAircraft() async {
//     // Simulate network latency.
//     await Future.delayed(const Duration(milliseconds: 600));

//     // ── Replace below with: ────────────────────────────────────────────────
//     // final response = await http.get(Uri.parse('$_baseUrl/aircraft'));
//     // if (response.statusCode == 200) {
//     //   final List<dynamic> data = jsonDecode(response.body);
//     //   return data.map((e) => AircraftInfo.fromJson(e)).toList();
//     // }
//     // throw Exception('Failed to load aircraft: ${response.statusCode}');
//     // ─────────────────────────────────────────────────────────────────────
//     return [mockAircraftData];
//   }

//   /// Fetch a single aircraft by MAC address.
//   Future<AircraftInfo> fetchAircraftDetail(String macAddress) async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     // Replace with: GET $_baseUrl/aircraft/$macAddress
//     return mockAircraftData;
//   }

//   /// Fetch historical flight records for an aircraft.
//   Future<List<FlightRecord>> fetchFlightHistory(String macAddress) async {
//     await Future.delayed(const Duration(milliseconds: 400));
//     // Replace with: GET $_baseUrl/aircraft/$macAddress/history
//     return mockAircraftData.previousFlights;
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/aircraft_model.dart';

class AircraftService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<AircraftInfo>> streamActiveAircraft() {
    return _firestore
        .collection('adsb')
        .doc('latest')
        .collection('messages')
        .snapshots()
        .asyncMap((snapshot) async {
      
      print('ICAO docs found: ${snapshot.docs.length}');

      final aircraftList = <AircraftInfo>[];

      for (final aircraftDoc in snapshot.docs) {
        final icao = aircraftDoc.id;

        try {
          print('\n==============================');
          print('Loading aircraft: $icao');

          // Load all message types
          final typesSnapshot = await _firestore
              .collection('adsb')
              .doc('latest')
              .collection('messages')
              .doc(icao)
              .collection('types')
              .get();

          print(
            'Types: ${typesSnapshot.docs.map((d) => d.id).toList()}',
          );

          final Map<String, Map<String, dynamic>> messagesByType = {};

          // Flattened merged data
          final Map<String, dynamic> merged = {
            'icao': icao,
          };

          // Collect all message types
          for (final typeDoc in typesSnapshot.docs) {
            final type = typeDoc.id;
            final data = typeDoc.data();

            messagesByType[type] = data;

            // Merge fields into root
            merged.addAll(data);
          }

          // Keep original nested messages
          merged['messages_by_type'] = messagesByType;

          // Determine best message type
          if (messagesByType.containsKey('AIRBORNE_POSITION')) {
            merged['messageType'] = 'AIRBORNE_POSITION';
          } else if (messagesByType.containsKey('SURFACE_POSITION')) {
            merged['messageType'] = 'SURFACE_POSITION';
          } else if (messagesByType.containsKey('AIRBORNE_VELOCITY')) {
            merged['messageType'] = 'AIRBORNE_VELOCITY';
          } else if (messagesByType.containsKey('AIRCRAFT_IDENTIFICATION')) {
            merged['messageType'] = 'AIRCRAFT_IDENTIFICATION';
          } else if (messagesByType.isNotEmpty) {
            merged['messageType'] = messagesByType.keys.first;
          } else {
            merged['messageType'] = 'UNKNOWN';
          }

          print('Merged data for $icao:');
          print(merged);

          // Parse aircraft safely
          final aircraft = AircraftInfo.fromJson(merged);

          aircraftList.add(aircraft);

          print('SUCCESS: Added aircraft $icao');
        } catch (e, st) {
          print('ERROR parsing aircraft $icao');
          print(e);
          print(st);
        }
      }

      print('\nFINAL AIRCRAFT COUNT: ${aircraftList.length}');

      // REMOVE fake aircraft for debugging
      return _fakeAircraft() + aircraftList;
    });
  }

  List<AircraftInfo> parseMessages(dynamic messages) {
    if (messages == null) return [];

    final items = messages is List ? messages : [messages];

    return items
        .map(_asMap)
        .whereType<Map<String, dynamic>>()
        .map(AircraftInfo.fromJson)
        .toList();
  }

  Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.fromEntries(
        value.entries.map(
          (entry) => MapEntry(entry.key.toString(), entry.value),
        ),
      );
    }

    return null;
  }
}

//   AircraftInfo? _mapAdsbToAircraft(Map<String, dynamic> json) {

//   final lat = _readDouble(json['latitude']);
//   final lon = _readDouble(json['longitude']);

//   if (lat == 0 || lon == 0) {
//     return null;
//   }

//   return AircraftInfo(
//   icao: json['icao']?.toString() ?? 'Unknown',
//   callsign: json['callsign']?.toString() ?? 'Unknown',

//   registration: json['registration']?.toString() ?? 'Unknown',
//   manufacturerName: json['manufacturername']?.toString() ?? 'Unknown',
//   model: json['model']?.toString() ?? 'Unknown',
//   operatorName: json['operator']?.toString() ?? 'Unknown',

//   aircraftType: json['typecode_db']?.toString() ?? 'Unknown',

//   latitude: _readDouble(json['latitude']),
//   longitude: _readDouble(json['longitude']),

//   altitudeFt: _readDouble(json['altitude_ft'] ?? json['altitude']),
//   altitudeM: _readDouble(json['altitude_m']),

//   groundspeedKmh: _readDouble(json['groundspeed_kmh']),
//   headingDeg: _readDouble(json['track_angle_deg'] ?? json['heading_deg']),
//   verticalRateFpm: _readDouble(json['vertical_rate_fpm']),

//   messageType: json['type']?.toString() ?? 'Unknown',
//   positionSource: json['position_source']?.toString() ?? 'Unknown',

//   snrDb: _readDouble(json['snr_db']),
//   crcValid: json['crc_valid'] == true,

//   df: json['df'],
//   typecode: json['typecode'],

//   shiftIndex: json['shift_index'],
//   hexMessage: json['hex_message'] ?? '',
//   capturedAt: json['captured_at'] ?? '',
//   lastUpdate: json['last_update'] ?? '',
// );
// }

 List<AircraftInfo> _fakeAircraft() {
  return [
    AircraftInfo(
      icao: '738A12',
      callsign: 'DAH123',
      messageType: 'POSITION',

      messagesByType: {
        'POSITION': {
          'latitude': 36.7538,
          'longitude': 3.0588,
          'altitude_ft': 35000,
        },
        'VELOCITY': {
          'groundspeed_kmh': 820,
          'heading_deg': 90,
          'vertical_rate_fpm': 0,
        },
        'IDENTIFICATION': {
          'registration': '7T-VKD',
          'manufacturerName': 'Boeing',
          'model': '737-800',
          'operatorName': 'Air Algérie',
          'aircraftType': 'B738',
        },
        'SIGNAL': {
          'snr_db': 18.5,
          'crc_valid': true,
        }
      },
    ),

    AircraftInfo(
      icao: '4CA123',
      callsign: 'RYR45AB',
      messageType: 'VELOCITY',

      messagesByType: {
        'POSITION': {
          'latitude': 36.85,
          'longitude': 3.20,
          'altitude_ft': 28000,
        },
        'VELOCITY': {
          'groundspeed_kmh': 760,
          'heading_deg': 45,
          'vertical_rate_fpm': 500,
        },
        'IDENTIFICATION': {
          'registration': 'EI-HEN',
          'manufacturerName': 'Boeing',
          'model': '737 MAX 8',
          'operatorName': 'Ryanair',
          'aircraftType': 'B38M',
        },
        'SIGNAL': {
          'snr_db': 15.1,
          'crc_valid': true,
        }
      },

      // ⚠️ fallback (optional for now)

    ),
  ];
}