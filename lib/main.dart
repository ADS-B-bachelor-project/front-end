// lib/main.dart
// Entry point. Sets up Provider tree and runs the app.

import 'package:adsb_tracker/firebase_options.dart';
import 'package:adsb_tracker/providers/aircraft_provider.dart';
import 'package:adsb_tracker/screens/home_screen.dart';
import 'package:adsb_tracker/screens/test.dart';
import 'package:adsb_tracker/utils/app_theme.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(DevicePreview(
    enabled: true,
    builder: (context) => const AdsbTrackerApp()));
}

class AdsbTrackerApp extends StatelessWidget {
  const AdsbTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // AircraftProvider drives the entire data layer.
        // Add more providers here as features grow (e.g., MapStateProvider,
        // FilterProvider, AuthProvider).
        ChangeNotifierProvider(create: (_) => AircraftProvider()),
      ],
      child: MaterialApp(
        title: 'ADS-B Aircraft Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.themeData,
        home: const HomeScreen(), // ← Set to HomeScreen() when ready.
        // Route table — expand when adding more screens.
        // routes: {
        //   '/': (_) => const HomeScreen(),
        // },
      ),
    );
  }
}
