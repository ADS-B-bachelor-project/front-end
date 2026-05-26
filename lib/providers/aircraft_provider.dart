// lib/providers/aircraft_provider.dart
// Provider-based state management.
// Replace _loadMockData() with real API calls when backend is ready.

import 'package:flutter/foundation.dart';
import '../models/aircraft_model.dart';
import '../services/aircraft_service.dart';

import 'dart:async';
import 'package:flutter/material.dart';

enum LoadingState { idle, loading, loaded, error }

class AircraftProvider extends ChangeNotifier {
  // ── State ─────────────────────────────────────────
  LoadingState _loadingState = LoadingState.idle;
  String? _errorMessage;
  List<AircraftInfo> _activeAircraft = [];
  AircraftInfo? _selectedAircraft;
  bool _isPanelOpen = false;

  StreamSubscription<List<AircraftInfo>>? _subscription;
  Timer? _loadingTimeout;

  // ── Getters ───────────────────────────────────────
  LoadingState get loadingState => _loadingState;
  String? get errorMessage => _errorMessage;
  List<AircraftInfo> get activeAircraft => _activeAircraft;
  AircraftInfo? get selectedAircraft => _selectedAircraft;
  bool get isPanelOpen => _isPanelOpen;
  bool get isLoading => _loadingState == LoadingState.loading;

  final AircraftService _service = AircraftService();

  // ── INIT (REAL-TIME) ──────────────────────────────
  void initialize() {
    _setLoading();

    _loadingTimeout?.cancel();
    _loadingTimeout = Timer(const Duration(seconds: 2), () {
      if (_loadingState == LoadingState.loading) {
        _loadingState = LoadingState.loaded;
        notifyListeners();
      }
    });

    _subscription = _service.streamActiveAircraft().listen(
      (data) {
        _activeAircraft = data;

        // ✅ keep selected aircraft updated
        if (_selectedAircraft != null) {
          _selectedAircraft = _activeAircraft.firstWhere(
            (a) => a.icao == _selectedAircraft!.icao,
            orElse: () => _selectedAircraft!,
          );
        }

        _loadingState = LoadingState.loaded;
        _loadingTimeout?.cancel();
        notifyListeners();
      },
      onError: (e) {
        _loadingState = LoadingState.error;
        _errorMessage = e.toString();
        _loadingTimeout?.cancel();
        notifyListeners();
      },
    );
  }

  // ── SELECTION ─────────────────────────────────────
  void selectAircraft(AircraftInfo aircraft) {
    _selectedAircraft = aircraft;
    _isPanelOpen = true;
    notifyListeners();
  }

  void closePanel() {
    _isPanelOpen = false;
    _selectedAircraft = null;
    notifyListeners();
  }

  // ── REFRESH (NOT NEEDED ANYMORE) ──────────────────
  Future<void> refresh() async {
    // ❌ Not needed with streams
    // Keep for manual fallback if you want
  }

  // ── CLEANUP ───────────────────────────────────────
  @override
  void dispose() {
    _loadingTimeout?.cancel();
    _subscription?.cancel(); // 🔴 VERY IMPORTANT
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────
  void _setLoading() {
    _loadingState = LoadingState.loading;
    _errorMessage = null;
    notifyListeners();
  }
}