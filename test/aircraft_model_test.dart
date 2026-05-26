import 'package:adsb_tracker/models/aircraft_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AircraftInfo exposes fields from normalized message payloads', () {
    final aircraft = AircraftInfo(
      messagesByType: {
        'POSITION': {
          'latitude': 36.7538,
          'longitude': 3.0588,
          'altitude_ft': 35000,
          'position_source': 'ADS-B',
          'crc_valid': true,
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
        },
      },
      icao: '738A12',
      callsign: 'DAH123',
      messageType: 'POSITION',
    );

    expect(aircraft.latitude, 36.7538);
    expect(aircraft.longitude, 3.0588);
    expect(aircraft.altitudeFt, 35000);
    expect(aircraft.positionSource, 'ADS-B');
    expect(aircraft.groundspeedKmh, 820);
    expect(aircraft.headingDeg, 90);
    expect(aircraft.verticalRateFpm, 0);
    expect(aircraft.registration, '7T-VKD');
    expect(aircraft.manufacturerName, 'Boeing');
    expect(aircraft.model, '737-800');
    expect(aircraft.operatorName, 'Air Algérie');
    expect(aircraft.aircraftType, 'B738');
    expect(aircraft.snrDb, 18.5);
    expect(aircraft.crcValid, true);
  });

  test('AircraftInfo accepts alternate Firebase CRC field names', () {
    final aircraft = AircraftInfo(
      messagesByType: {
        'SIGNAL': {
          'crc': 'true',
          'snr_db': 12.4,
        },
      },
      icao: '4CA123',
      callsign: 'RYR45AB',
      messageType: 'SIGNAL',
    );

    expect(aircraft.crcValid, true);
    expect(aircraft.snrDb, 12.4);
  });

  test('AircraftInfo accepts alternate Firebase SNR field names', () {
    final aircraft = AircraftInfo(
      messagesByType: {
        'SIGNAL': {
          'snr': '12.4',
          'crc_valid': true,
        },
      },
      icao: '4CA123',
      callsign: 'RYR45AB',
      messageType: 'SIGNAL',
    );

    expect(aircraft.snrDb, 12.4);
    expect(aircraft.crcValid, true);
  });
}
