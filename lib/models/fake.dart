import 'package:adsb_tracker/models/aircraft_model.dart';

final fakeAircraft = [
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