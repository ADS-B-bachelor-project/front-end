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

  /// 🔴 REAL-TIME aircraft stream
  Stream<List<AircraftInfo>> streamActiveAircraft() {
  return FirebaseFirestore.instance
      .collection('adsb')
      .doc('latest')
      .snapshots()
      .map((doc) {
    final data = doc.data();

    if (data == null) return [];

    final messages = data['messages'];

    if (messages == null) return [];

    final List<AircraftInfo> aircraftList = [];

    // ✅ HANDLE LIST (your real case)
    if (messages is List) {
      for (final item in messages) {
        if (item is Map<String, dynamic>) {
          print("✈️ Parsing aircraft: $item"); // debug

          aircraftList.add(_mapAdsbToAircraft(item));
        }
      }
    }

    print("✅ Aircraft parsed: ${aircraftList.length}");

    return aircraftList;
  });
}
}

AircraftInfo _mapAdsbToAircraft(Map<String, dynamic> json) {
  return AircraftInfo(
    macAddress: json['icao']?.toString() ?? '',
    serialNumber: json['icao']?.toString() ?? '',
    operatorId: 'ADS-B',
    aircraftType: json['type'] ?? 'Unknown',
    flightPurpose: 'Live Tracking',

    aircraftPosition: GpsCoordinate(
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
    ),

    pilotPosition: const GpsCoordinate(latitude: 0, longitude: 0),
    homePosition: const GpsCoordinate(latitude: 0, longitude: 0),

    speedXyz: const SpeedVector(x: 0, y: 0, z: 0),

    // 🔥 Convert feet → meters
    altitude: ((json['altitude_ft'] ?? 0) as num).toDouble() * 0.3048,

    pilotHeight: 0,
    previousFlights: [],
  );
}