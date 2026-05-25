

// import 'package:cloud_firestore/cloud_firestore.dart';

// class AircraftInfo {
//   final String macAddress;
//   final String serialNumber;
//   final String operatorId;
//   final String aircraftType;
//   final String flightPurpose;
//   final GpsCoordinate aircraftPosition;
//   final GpsCoordinate pilotPosition;
//   final GpsCoordinate homePosition;
//   final SpeedVector speedXyz;
//   final double altitude;
//   final double pilotHeight;
//   final List<FlightRecord> previousFlights;

//   const AircraftInfo({
//     required this.macAddress,
//     required this.serialNumber,
//     required this.operatorId,
//     required this.aircraftType,
//     required this.flightPurpose,
//     required this.aircraftPosition,
//     required this.pilotPosition,
//     required this.homePosition,
//     required this.speedXyz,
//     required this.altitude,
//     required this.pilotHeight,
//     required this.previousFlights,
//   });

//   factory AircraftInfo.fromJson(Map<String, dynamic> json) {
//     return AircraftInfo(
//       macAddress: json['mac_address']?.toString() ?? '',
//       serialNumber: json['serial_number']?.toString() ?? '',
//       operatorId: json['operator_id']?.toString() ?? 'Not Specified',
//       aircraftType: json['aircraft_type']?.toString() ?? 'Unknown',
//       flightPurpose: json['flight_purpose']?.toString() ?? 'Not specified',

//       aircraftPosition: GpsCoordinate.fromJson(
//         _safeMap(json['aircraft_position']),
//       ),
//       pilotPosition: GpsCoordinate.fromJson(
//         _safeMap(json['pilot_position']),
//       ),
//       homePosition: GpsCoordinate.fromJson(
//         _safeMap(json['home_position']),
//       ),
//       speedXyz: SpeedVector.fromJson(
//         _safeMap(json['speed_xyz']),
//       ),

//       altitude: _toDouble(json['altitude']),
//       pilotHeight: _toDouble(json['pilot_height']),

//       previousFlights: (json['previous_flights'] as List?)
//               ?.map((e) => FlightRecord.fromJson(_safeMap(e)))
//               .toList() ??
//           [],
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'mac_address': macAddress,
//         'serial_number': serialNumber,
//         'operator_id': operatorId,
//         'aircraft_type': aircraftType,
//         'flight_purpose': flightPurpose,
//         'aircraft_position': aircraftPosition.toJson(),
//         'pilot_position': pilotPosition.toJson(),
//         'home_position': homePosition.toJson(),
//         'speed_xyz': speedXyz.toJson(),
//         'altitude': altitude,
//         'pilot_height': pilotHeight,
//         'previous_flights': previousFlights.map((e) => e.toJson()).toList(),
//       };

//   /// Helpers
//   static Map<String, dynamic> _safeMap(dynamic value) {
//     if (value is Map<String, dynamic>) return value;
//     return {};
//   }

//   static double _toDouble(dynamic value) {
//     if (value is num) return value.toDouble();
//     return double.tryParse(value?.toString() ?? '') ?? 0.0;
//   }
// }




// class GpsCoordinate {
//   final double latitude;
//   final double longitude;

//   const GpsCoordinate({
//     required this.latitude,
//     required this.longitude,
//   });

//   factory GpsCoordinate.fromJson(Map<String, dynamic> json) {
//     return GpsCoordinate(
//       latitude: _toDouble(json['latitude']),
//       longitude: _toDouble(json['longitude']),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'latitude': latitude,
//         'longitude': longitude,
//       };

//   String toDmsString() {
//     String convert(double value, String pos, String neg) {
//       final direction = value >= 0 ? pos : neg;
//       final absVal = value.abs();

//       final deg = absVal.truncate();
//       final minFloat = (absVal - deg) * 60;
//       final min = minFloat.truncate();
//       final sec = (minFloat - min) * 60;

//       return "$deg° $min' ${sec.toStringAsFixed(2)}\" $direction";
//     }

//     return "${convert(latitude, 'N', 'S')}, ${convert(longitude, 'E', 'W')}";
//   }

//   static double _toDouble(dynamic value) {
//     if (value is num) return value.toDouble();
//     return double.tryParse(value?.toString() ?? '') ?? 0.0;
//   }
// }

// class FlightRecord {
//   final DateTime timestamp;
//   final String? flightId;

//   const FlightRecord({
//     required this.timestamp,
//     this.flightId,
//   });

//   factory FlightRecord.fromJson(Map<String, dynamic> json) {
//     final raw = json['timestamp'];

//     DateTime parsed;

//     if (raw is Timestamp) {
//       parsed = raw.toDate(); // ✅ Firestore
//     } else if (raw is String) {
//       parsed = DateTime.tryParse(raw) ?? DateTime.now(); // ✅ API
//     } else {
//       parsed = DateTime.now(); // fallback
//     }

//     return FlightRecord(
//       timestamp: parsed,
//       flightId: json['flight_id']?.toString(),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'timestamp': timestamp,
//         if (flightId != null) 'flight_id': flightId,
//       };
// }

// class SpeedVector {
//   final double x;
//   final double y;
//   final double z;

//   const SpeedVector({
//     required this.x,
//     required this.y,
//     required this.z,
//   });

//   factory SpeedVector.fromJson(Map<String, dynamic> json) {
//     return SpeedVector(
//       x: _toDouble(json['x']),
//       y: _toDouble(json['y']),
//       z: _toDouble(json['z']),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'x': x,
//         'y': y,
//         'z': z,
//       };

//   @override
//   String toString() =>
//       '${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} ${z.toStringAsFixed(1)}';

//   static double _toDouble(dynamic value) {
//     if (value is num) return value.toDouble();
//     return double.tryParse(value?.toString() ?? '') ?? 0.0;
//   }
// }


class AircraftInfo {

  final String icao;
  final String callsign;

  final String registration;
  final String manufacturer;
  final String model;
  final String operatorName;

  final String aircraftType;

  final double latitude;
  final double longitude;

  final double altitudeFt;
  final double velocityKmh;

  final double headingDeg;
  final double verticalRate;

  final String messageType;
  final String positionSource;

  final double snr;

  final bool crcValid;

  AircraftInfo({
    required this.icao,
    required this.callsign,
    required this.registration,
    required this.manufacturer,
    required this.model,
    required this.operatorName,
    required this.aircraftType,
    required this.latitude,
    required this.longitude,
    required this.altitudeFt,
    required this.velocityKmh,
    required this.headingDeg,
    required this.verticalRate,
    required this.messageType,
    required this.positionSource,
    required this.snr,
    required this.crcValid,
  });
}