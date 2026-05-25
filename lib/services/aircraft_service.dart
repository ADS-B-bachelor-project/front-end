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
 /// 🔴 REAL-TIME aircraft stream (FIXED)
Stream<List<AircraftInfo>> streamActiveAircraft() {
  return _firestore
      .collection('adsb')
      .doc('latest')
      .collection('messages')
      .snapshots()
      .asyncMap((snapshot) async {

    final aircraftList = <AircraftInfo>[];
    

    for (final aircraftDoc in snapshot.docs) {
      final icao = aircraftDoc.id;

      final typesSnapshot = await _firestore
          .collection('adsb')
          .doc('latest')
          .collection('messages')
          .doc(icao)
          .collection('types')
          .get();

      // 🔥 KEEP TYPES STRUCTURED
      final Map<String, dynamic> aircraftData = {};

      for (final typeDoc in typesSnapshot.docs) {

        for (final typeDoc in typesSnapshot.docs) {
  final typeName = typeDoc.id;
  final data = typeDoc.data();

  print("========== ADS-B TYPE ==========");
  print("ICAO: $icao");
  print("TYPE: $typeName");
  print("DATA: $data");
  print("================================");

  aircraftData[typeName] = data;
}

        final typeName = typeDoc.id;
        final data = typeDoc.data();

        aircraftData[typeName] = data;
      }

      // attach ICAO
      aircraftData['icao'] = icao;

      final aircraft = _mapAdsbToAircraft(aircraftData);

      if (aircraft != null) {
        aircraftList.add(aircraft);
      }
    }

    return aircraftList;
  });
}
    

  List<AircraftInfo> parseMessages(dynamic messages) {
    final aircraft = <AircraftInfo>[];

    if (messages == null) {
      return aircraft;
    }

    final items = messages is List ? messages : [messages];

    for (final item in items) {
      final map = _asMap(item);
      if (map == null) {
        continue;
      }

      final aircraftInfo = _mapAdsbToAircraft(map);
      if (aircraftInfo != null) {
        aircraft.add(aircraftInfo);
      }
    }

    return aircraft;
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

  AircraftInfo? _mapAdsbToAircraft(Map<String, dynamic> json) {

  final lat = _readDouble(json['latitude']);
  final lon = _readDouble(json['longitude']);

  if (lat == 0 || lon == 0) {
    return null;
  }

  return AircraftInfo(
    icao: json['icao']?.toString() ?? 'Unknown',

    callsign: json['callsign']?.toString() ?? 'Unknown',

    registration:
        json['registration']?.toString() ?? 'Unknown',

    manufacturer:
        json['manufacturername']?.toString() ?? 'Unknown',

    model:
        json['model']?.toString() ?? 'Unknown',

    operatorName:
        json['operator']?.toString() ?? 'Unknown',

    aircraftType:
        json['typecode_db']?.toString() ?? 'Unknown',

    latitude: lat,
    longitude: lon,

    altitudeFt:
        _readDouble(json['altitude_ft']),

    velocityKmh:
        _readDouble(json['groundspeed_kmh']),

    headingDeg:
        _readDouble(json['heading_deg']),

    verticalRate:
        _readDouble(json['vertical_rate_fpm']),

    messageType:
        json['type']?.toString() ?? 'Unknown',

    positionSource:
        json['position_source']?.toString() ?? 'Unknown',

    snr:
        _readDouble(json['snr_db']),

    crcValid:
        json['crc_valid'] == true,
  );
}

  double _readDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }

    return 0.0;
  }

  List<AircraftInfo> _fakeAircraft() {

  return [

    AircraftInfo(

      icao: '738A12',

      callsign: 'DAH123',

      registration: '7T-VKD',

      manufacturer: 'Boeing',

      model: '737-800',

      operatorName: 'Air Algerie',

      aircraftType: 'B738',

      latitude: 36.7538,

      longitude: 3.0588,

      altitudeFt: 35000,

      velocityKmh: 820,

      headingDeg: 90,

      verticalRate: 0,

      messageType: 'Airborne Position',

      positionSource: 'CPR Global',

      snr: 18.5,

      crcValid: true,
    ),

    AircraftInfo(

      icao: '4CA123',

      callsign: 'RYR45AB',

      registration: 'EI-HEN',

      manufacturer: 'Boeing',

      model: '737 MAX 8',

      operatorName: 'Ryanair',

      aircraftType: 'B38M',

      latitude: 36.85,

      longitude: 3.20,

      altitudeFt: 28000,

      velocityKmh: 760,

      headingDeg: 45,

      verticalRate: 500,

      messageType: 'Velocity',

      positionSource: 'CPR Global',

      snr: 15.1,

      crcValid: true,
    ),
  ];
}
}


List<AircraftInfo> _fakeAircraft() {

  return [

    AircraftInfo(
      icao: '738A12',
      callsign: 'DAH123',

      registration: '7T-VKD',
      manufacturer: 'Boeing',
      model: '737-800',

      operatorName: 'Air Algerie',

      aircraftType: 'B738',

      latitude: 36.7538,
      longitude: 3.0588,

      altitudeFt: 35000,
      velocityKmh: 820,

      headingDeg: 90,
      verticalRate: 0,

      messageType: 'Airborne Position',
      positionSource: 'CPR Global',

      snr: 18.5,
      crcValid: true,
    ),

  ];
}