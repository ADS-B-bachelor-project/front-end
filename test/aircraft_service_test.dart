import 'package:adsb_tracker/services/aircraft_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'test-api-key',
        appId: '1:123456789:web:abcdef',
        messagingSenderId: '123456789',
        projectId: 'test-project',
      ),
    );
  });

  late AircraftService service;

  setUp(() {
    service = AircraftService();
  });

  test('returns fallback aircraft when payload is empty', () {
    final result = service.parseMessages(null);

    expect(result, hasLength(1));
    expect(result.first.macAddress, 'DEMO-001');
    expect(result.first.aircraftPosition.latitude, 36.7538);
    expect(result.first.aircraftPosition.longitude, 3.0588);
  });

  test('parses a single aircraft payload map', () {
    final result = service.parseMessages({
      'icao': 'ABC123',
      'latitude': '36.7600',
      'longitude': '3.0700',
      'altitude_ft': '12000',
      'type': 'A320',
    });

    expect(result, hasLength(1));
    expect(result.first.macAddress, 'ABC123');
    expect(result.first.aircraftPosition.latitude, 36.76);
    expect(result.first.aircraftPosition.longitude, 3.07);
    expect(result.first.altitude, 3657.6);
    expect(result.first.aircraftType, 'A320');
  });

  test('parses aircraft from a list payload', () {
    final result = service.parseMessages([
      {
        'icao': 'DEF456',
        'latitude': 36.7800,
        'longitude': 3.0900,
        'altitude_ft': 9000,
        'type': 'B737',
      },
    ]);

    expect(result, hasLength(1));
    expect(result.first.macAddress, 'DEF456');
    expect(result.first.aircraftPosition.latitude, 36.78);
    expect(result.first.aircraftPosition.longitude, 3.09);
    expect(result.first.altitude, 2743.2);
  });
}
