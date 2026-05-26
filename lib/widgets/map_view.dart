// lib/widgets/map_view.dart
//
// Real map using flutter_map + OpenStreetMap tiles.
// Completely FREE — no API key, no account needed.
// OSM tile usage policy: https://operations.osmfoundation.org/policies/tiles/
// (free for non-commercial / academic use, which covers your bachelor project)

import 'dart:async';
import 'dart:ui' as ui;
import 'package:adsb_tracker/screens/aircraft_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/aircraft_provider.dart';
import '../utils/app_theme.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final MapController _mapController = MapController();

  // Starting position — Algeria
  static const LatLng _initialCenter = LatLng(36.7538, 3.0588);
  static const double _initialZoom = 12.0;

  // Pre-rendered custom airplane bitmaps
  ui.Image? _planeImage;
  ui.Image? _planeImageSelected;

 @override
void initState() {
  super.initState();
  _buildAirplaneImages();

  WidgetsBinding.instance.addPostFrameCallback((_) {
    _mapController.move(
      const LatLng(36.7538, 3.0588),
      12.0,
    );
  });
}

  // ── Build custom airplane images ─────────────────────────────────────────

  Future<void> _buildAirplaneImages() async {
    _planeImage = await _renderAirplane(
      size: 60,
      planeColor: const Color(0xFF2D2D2D),
      bgColor: Colors.transparent,
      shadowColor: Colors.black38,
      selected: false,
    );
    _planeImageSelected = await _renderAirplane(
      size: 70,
      planeColor: AppTheme.primary,
      bgColor: Colors.transparent,
      shadowColor: AppTheme.primary.withOpacity(0.45),
      selected: true,
    );
    if (mounted) setState(() {});
  }

  Future<ui.Image> _renderAirplane({
    required double size,
    required Color planeColor,
    required Color bgColor,
    required Color shadowColor,
    required bool selected,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, size, size));
    final r = size / 2;

    // Drop shadow (only if not transparent background)
    if (bgColor != Colors.transparent) {
      canvas.drawCircle(
        Offset(r, r + 3),
        r * 0.86,
        Paint()
          ..color = shadowColor
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );

      // Circle background
      canvas.drawCircle(Offset(r, r), r * 0.86, Paint()..color = bgColor);

      // White ring when selected
      if (selected) {
        canvas.drawCircle(
          Offset(r, r),
          r * 0.86,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5,
        );
      }
    }

    // ── Airplane silhouette (top-down, modern swept-wing) ─────────────────
    final p = Paint()
      ..color = planeColor
      ..style = PaintingStyle.fill;

    final s = size * 0.58;
    final ox = (size - s) / 2;
    final oy = (size - s) / 2;

    // Fuselage — slim tapered body
    canvas.drawPath(
      ui.Path()
        ..moveTo(ox + s * 0.50, oy + s * 0.03)
        ..cubicTo(
          ox + s * 0.57, oy + s * 0.20,
          ox + s * 0.57, oy + s * 0.45,
          ox + s * 0.54, oy + s * 0.63,
        )
        ..lineTo(ox + s * 0.50, oy + s * 0.69)
        ..lineTo(ox + s * 0.46, oy + s * 0.63)
        ..cubicTo(
          ox + s * 0.43, oy + s * 0.45,
          ox + s * 0.43, oy + s * 0.20,
          ox + s * 0.50, oy + s * 0.03,
        )
        ..close(),
      p,
    );

    // Left main wing — swept leading edge
    canvas.drawPath(
      ui.Path()
        ..moveTo(ox + s * 0.47, oy + s * 0.25)
        ..lineTo(ox + s * 0.01, oy + s * 0.57)
        ..quadraticBezierTo(
            ox + s * 0.04, oy + s * 0.63, ox + s * 0.13, oy + s * 0.60)
        ..lineTo(ox + s * 0.45, oy + s * 0.42)
        ..close(),
      p,
    );

    // Right main wing — swept leading edge
    canvas.drawPath(
      ui.Path()
        ..moveTo(ox + s * 0.53, oy + s * 0.25)
        ..lineTo(ox + s * 0.99, oy + s * 0.57)
        ..quadraticBezierTo(
            ox + s * 0.96, oy + s * 0.63, ox + s * 0.87, oy + s * 0.60)
        ..lineTo(ox + s * 0.55, oy + s * 0.42)
        ..close(),
      p,
    );

    // Left horizontal stabiliser
    canvas.drawPath(
      ui.Path()
        ..moveTo(ox + s * 0.47, oy + s * 0.61)
        ..lineTo(ox + s * 0.23, oy + s * 0.81)
        ..quadraticBezierTo(
            ox + s * 0.26, oy + s * 0.86, ox + s * 0.34, oy + s * 0.83)
        ..lineTo(ox + s * 0.47, oy + s * 0.71)
        ..close(),
      p,
    );

    // Right horizontal stabiliser
    canvas.drawPath(
      ui.Path()
        ..moveTo(ox + s * 0.53, oy + s * 0.61)
        ..lineTo(ox + s * 0.77, oy + s * 0.81)
        ..quadraticBezierTo(
            ox + s * 0.74, oy + s * 0.86, ox + s * 0.66, oy + s * 0.83)
        ..lineTo(ox + s * 0.53, oy + s * 0.71)
        ..close(),
      p,
    );

    // Vertical fin
    canvas.drawPath(
      ui.Path()
        ..moveTo(ox + s * 0.487, oy + s * 0.59)
        ..lineTo(ox + s * 0.477, oy + s * 0.93)
        ..lineTo(ox + s * 0.523, oy + s * 0.93)
        ..lineTo(ox + s * 0.513, oy + s * 0.59)
        ..close(),
      p,
    );

    // Left engine nacelle
    final ep = Paint()
      ..color = planeColor.withOpacity(0.68)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(ox + s * 0.27, oy + s * 0.44),
            width: s * 0.085,
            height: s * 0.16),
        const Radius.circular(4),
      ),
      ep,
    );

    // Right engine nacelle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(ox + s * 0.73, oy + s * 0.44),
            width: s * 0.085,
            height: s * 0.16),
        const Radius.circular(4),
      ),
      ep,
    );

    // Cockpit window highlight
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(ox + s * 0.50, oy + s * 0.12),
          width: s * 0.10,
          height: s * 0.075),
      Paint()
        ..color = bgColor.withOpacity(0.28)
        ..style = PaintingStyle.fill,
    );

    final pic = recorder.endRecording();
    return pic.toImage(size.toInt(), size.toInt());
  }

  // ── Build flutter_map markers ─────────────────────────────────────────────

  // List<Marker> _buildMarkers(
  //   List<AircraftInfo> aircraft,
  //   AircraftInfo? selected,
  //   void Function(AircraftInfo) onTap,
  // ) {
  //   if (_planeImage == null) return [];

  //   return [
  //     for (final a in aircraft)
  //       Marker(
  //         point: LatLng(
  //           a.aircraftPosition.latitude,
  //           a.aircraftPosition.longitude,
  //         ),
  //         width: selected?.macAddress == a.macAddress ? 70 : 60,
  //         height: selected?.macAddress == a.macAddress ? 70 : 60,
  //         alignment: Alignment.center,
  //         child: GestureDetector(
  //           onTap: () => onTap(a),
  //           child: _AircraftMarkerWidget(
  //             image: selected?.macAddress == a.macAddress
  //                 ? _planeImageSelected!
  //                 : _planeImage!,
  //             size: selected?.macAddress == a.macAddress ? 70 : 60,
  //             label: a.serialNumber,
  //             showLabel: false,
  //           ),
  //         ),
  //       ),
  //   ];
  // }

  // // ── Animate map to aircraft ───────────────────────────────────────────────

  // void _moveTo(AircraftInfo a) {
  //   _mapController.move(
  //     LatLng(a.aircraftPosition.latitude, a.aircraftPosition.longitude),
  //     15.5,
  //   );
  // }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AircraftProvider>();

    // if (provider.selectedAircraft != null) {
    //   WidgetsBinding.instance.addPostFrameCallback(
    //     (_) => _moveTo(provider.selectedAircraft!),
    //   );
    // }

    return Stack(
      children: [
        // ── Real OpenStreetMap tiles via flutter_map ──────────────────────
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _initialCenter,
            initialZoom: _initialZoom,
            minZoom: 3,
            maxZoom: 19,
            onTap: (_, __) {
              if (provider.isPanelOpen) provider.closePanel();
            },
          ),
          children: [
            // OSM tile layer — free, no key needed
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.benafla.adsb_tracker',
              maxZoom: 19,
            ),

            // Aircraft markers
            MarkerLayer(
  markers: provider.activeAircraft
      .where((plane) => plane.hasPosition && plane.crcValid == true)
      .map((plane) {
    final lat = plane.latitude!;
    final lon = plane.longitude!;
    final heading = plane.headingDeg ?? 0;

    return Marker(
      point: LatLng(lat, lon),
      width: 80,
      height: 80,
      child: GestureDetector(
        onTap: () => provider.selectAircraft(plane),
        child: Transform.rotate(
          angle: heading * 3.1415926535 / 180,
          child: const Icon(
            Icons.airplanemode_active,
            color: Colors.cyanAccent,
            size: 34,
          ),
        ),
      ),
    );
  }).toList(),
),

            // OSM attribution (required by OSM tile policy)
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution(
                  '© OpenStreetMap contributors',
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),

        // ── Overlay controls ──────────────────────────────────────────────
        Positioned(
          top: 12,
          left: 12,
          child: _MapControls(controller: _mapController),
        ),

        const CydBadge(),

        Positioned(
          bottom: 120,
          right: 12,
          child: _ZoomControls(controller: _mapController),
        ),
      ],
    );
  }
}

// ── Marker widget — renders the pre-drawn airplane image ──────────────────

class _AircraftMarkerWidget extends StatelessWidget {
  final ui.Image image;
  final double size;
  final String label;
  final bool showLabel;

  const _AircraftMarkerWidget({
    required this.image,
    required this.size,
    required this.label,
    required this.showLabel,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ImagePainter(image: image),
      ),
    );
  }
}

class _ImagePainter extends CustomPainter {
  final ui.Image image;
  const _ImagePainter({required this.image});

  @override
  void paint(Canvas canvas, Size size) {
    paintImage(
      canvas: canvas,
      rect: Offset.zero & size,
      image: image,
      fit: BoxFit.contain,
    );
  }

  @override
  bool shouldRepaint(_ImagePainter old) => old.image != image;
}

// ── Map control buttons ───────────────────────────────────────────────────

class _MapControls extends StatelessWidget {
  final MapController controller;
  const _MapControls({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CircleBtn(icon: Icons.settings_outlined, tooltip: 'Settings', onTap: () {}),
        const SizedBox(height: 8),
        _CircleBtn(icon: Icons.history, tooltip: 'History', onTap: () {}),
      ],
    );
  }
}

class _ZoomControls extends StatelessWidget {
  final MapController controller;
  const _ZoomControls({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CircleBtn(
          icon: Icons.add,
          tooltip: 'Zoom in',
          onTap: () => controller.move(
            controller.camera.center,
            controller.camera.zoom + 1,
          ),
        ),
        const SizedBox(height: 6),
        _CircleBtn(
          icon: Icons.remove,
          tooltip: 'Zoom out',
          onTap: () => controller.move(
            controller.camera.center,
            controller.camera.zoom - 1,
          ),
        ),
      ],
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _CircleBtn(
      {required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.22),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF555555)),
        ),
      ),
    );
  }
}

// ── ADS-B badge ────────────────────────────────────────────────────────────

class CydBadge extends StatelessWidget {
  const CydBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).size.height * 0.03,
      right: 12,
      child: GestureDetector(
        onTap: () {
          final provider =
        context.read<AircraftProvider>();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AircraftListScreen()),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.flight, color: Colors.white, size: 15),
              SizedBox(width: 6),
              Text(
                'ADS-B',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
