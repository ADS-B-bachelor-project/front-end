# ADS-B Aircraft Tracker — Flutter Frontend

Bachelor Project UI · Amine Benafla · 2025-2026

---

## Project Structure

```
adsb_tracker/
├── lib/
│   ├── main.dart                        ← App entry point + Provider setup
│   ├── models/
│   │   └── aircraft_model.dart          ← AircraftInfo, GpsCoordinate, FlightRecord
│   ├── providers/
│   │   └── aircraft_provider.dart       ← ChangeNotifier state management
│   ├── services/
│   │   └── aircraft_service.dart        ← Data layer (swap mock → HTTP)
│   ├── screens/
│   │   └── home_screen.dart             ← Root screen, responsive layout
│   ├── widgets/
│   │   ├── aircraft_detail_panel.dart   ← Left info panel
│   │   ├── airplane_marker.dart         ← Custom-painted ✈ marker
│   │   ├── info_row.dart                ← Label/value row widget
│   │   └── map_view.dart               ← Map + markers
│   └── utils/
│       ├── app_theme.dart               ← Colors, typography, ThemeData
│       └── formatters.dart             ← DMS, timestamp formatters
├── assets/images/                       ← Airplane PNGs if needed
├── preview.html                         ← Standalone HTML preview
└── pubspec.yaml
```

## How to Run

```bash
# Web
flutter run -d chrome

# Android / iOS (needs emulator/device)
flutter run

# Desktop
flutter run -d macos   # or windows / linux
```

## Backend Integration Checklist

1. Open `lib/services/aircraft_service.dart`
2. Uncomment the `http.get(...)` block and remove the mock delay
3. Set `_baseUrl` to your API endpoint
4. The `fromJson` methods in `aircraft_model.dart` handle deserialization

## State Management

Uses **Provider** (`ChangeNotifier`). The `AircraftProvider` holds:
- `activeAircraft` — list of all visible aircraft
- `selectedAircraft` — currently tapped aircraft
- `isPanelOpen` — drives panel animation
- `loadingState` — `idle | loading | loaded | error`

## Responsive Breakpoints

| Width | Layout |
|-------|--------|
| ≥ 700 px | Side-by-side (panel + map) — tablet/web |
| < 700 px | Full-screen map + bottom sheet — mobile |

## Key Design Decisions

- **No external map API key needed** — uses OpenStreetMap tiles via `flutter_map`
- **Airplane drawn with `CustomPainter`** — no raster asset required
- **All text sizes/colors centralised** in `AppTheme` — change once, update everywhere
- **`fromJson`/`toJson`** on every model — drop-in ready for REST or WebSocket
