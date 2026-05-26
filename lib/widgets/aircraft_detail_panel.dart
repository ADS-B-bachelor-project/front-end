// // lib/widgets/aircraft_detail_panel.dart
// // The white slide-in panel that shows aircraft details — mirrors the
// // left panel in the screenshot (header + info rows + flights + active list).

// import 'package:adsb_tracker/widgets/info_row.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../models/aircraft_model.dart';
// import '../providers/aircraft_provider.dart';
// import '../utils/app_theme.dart';
// import '../utils/formatters.dart';
// import 'airplane_marker.dart';

// class AircraftDetailPanel extends StatelessWidget {
//   const AircraftDetailPanel({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final provider = context.watch<AircraftProvider>();
//     final aircraft = provider.selectedAircraft;

//     if (aircraft == null) return const SizedBox.shrink();

//     return Material(
//       elevation: AppTheme.panelElevation,
//       borderRadius: BorderRadius.circular(AppTheme.panelRadius),
//       color: AppTheme.surface,
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             _PanelHeader(aircraft: aircraft),
//             const PanelDivider(),
//             _InfoSection(aircraft: aircraft),
//             const PanelDivider(),
//             _PreviousFlightsSection(aircraft: aircraft),
//             const PanelDivider(),
//             _ActiveAircraftSection(provider: provider),
//             const SizedBox(height: 8),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ── Header ─────────────────────────────────────────────────────────────────

// class _PanelHeader extends StatelessWidget {
//   final AircraftInfo aircraft;
//   const _PanelHeader({required this.aircraft});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
//       child: Row(
//         children: [
//           Expanded(
//             child: Text('Aircraft Information', style: AppTheme.titleStyle),
//           ),
//           // Red close button matching the screenshot's ×
//           InkWell(
//             borderRadius: BorderRadius.circular(4),
//             onTap: () => context.read<AircraftProvider>().closePanel(),
//             child: Container(
//               padding: const EdgeInsets.all(4),
//               child: const Icon(Icons.close,
//                   color: AppTheme.danger, size: 20),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Info rows ──────────────────────────────────────────────────────────────

// class _InfoSection extends StatelessWidget {
//   final AircraftInfo aircraft;
//   const _InfoSection({required this.aircraft});

//   @override
//   Widget build(BuildContext context) {
//     final ap = aircraft.aircraftPosition;
//     final pp = aircraft.pilotPosition;
//     final hp = aircraft.homePosition;

//     return Column(
//       children: [
//         InfoRow(label: 'MAC Address', value: aircraft.macAddress),
//         InfoRow(
//           label: 'Serial Number',
//           value: aircraft.serialNumber,
//           hasBackground: true,
//         ),
//         InfoRow(
//           label: 'Operator ID',
//           value: aircraft.operatorId,
//           isWarning: aircraft.operatorId == 'Not Specified',
//         ),
//         InfoRow(
//           label: 'Aircraft Type',
//           value: aircraft.aircraftType,
//           hasBackground: true,
//         ),
//         InfoRow(
//           label: 'Flight Purpose',
//           value: aircraft.flightPurpose,
//           isWarning: aircraft.flightPurpose == 'Not specified',
//         ),
//         InfoRow(
//           label: 'Aircraft position',
//           value: formatCoordinatePair(ap.latitude, ap.longitude),
//           hasBackground: true,
//         ),
//         InfoRow(
//           label: 'Pilot position',
//           value: formatCoordinatePair(pp.latitude, pp.longitude),
//         ),
//         InfoRow(
//           label: 'Home position',
//           value: formatCoordinatePair(hp.latitude, hp.longitude),
//           hasBackground: true,
//         ),
//         InfoRow(
//           label: 'Speed xyz',
//           value: formatSpeedXy(
//               aircraft.speedXyz.x, aircraft.speedXyz.y),
//         ),
//         InfoRow(
//           label: 'Altitude',
//           value: formatMeters(aircraft.altitude),
//           hasBackground: true,
//         ),
//         InfoRow(
//           label: 'Pilot Height',
//           value: formatMeters(aircraft.pilotHeight),
//         ),
//       ],
//     );
//   }
// }

// // ── Previous flights ───────────────────────────────────────────────────────

// class _PreviousFlightsSection extends StatelessWidget {
//   final AircraftInfo aircraft;
//   const _PreviousFlightsSection({required this.aircraft});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const SectionHeader(title: 'Previous Flights'),
//         ...aircraft.previousFlights.map(
//           (flight) => _FlightRow(record: flight),
//         ),
//       ],
//     );
//   }
// }

// class _FlightRow extends StatelessWidget {
//   final FlightRecord record;
//   const _FlightRow({required this.record});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//       child: Row(
//         children: [
//           Expanded(
//             child: Text(
//               formatFlightTimestamp(record.timestamp),
//               style: AppTheme.valueStyle,
//             ),
//           ),
//           // Play button icon
//           Container(
//             width: 28,
//             height: 28,
//             decoration: BoxDecoration(
//               color: AppTheme.primary.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(4),
//             ),
//             child: const Icon(
//               Icons.play_arrow_rounded,
//               color: AppTheme.primary,
//               size: 18,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Active aircraft table ──────────────────────────────────────────────────

// class _ActiveAircraftSection extends StatelessWidget {
//   final AircraftProvider provider;
//   const _ActiveAircraftSection({required this.provider});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const SectionHeader(title: 'Active Aircraft'),
//         // Table header
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Text('MAC-Address', style: AppTheme.labelStyle),
//               ),
//               // Icon column headers
//               ...List.generate(
//                 5,
//                 (i) => const SizedBox(width: 28),
//               ),
//             ],
//           ),
//         ),
//         const PanelDivider(),
//         // Table rows
//         ...provider.activeAircraft.map(
//           (aircraft) => _ActiveAircraftRow(
//             aircraft: aircraft,
//             isSelected:
//                 provider.selectedAircraft?.macAddress == aircraft.macAddress,
//             onTap: () => provider.selectAircraft(aircraft),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _ActiveAircraftRow extends StatelessWidget {
//   final AircraftInfo aircraft;
//   final bool isSelected;
//   final VoidCallback onTap;

//   const _ActiveAircraftRow({
//     required this.aircraft,
//     required this.isSelected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         color: isSelected
//             ? AppTheme.primary.withOpacity(0.08)
//             : Colors.transparent,
//         padding:
//             const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//         child: Row(
//           children: [
//             Expanded(
//               child: Text(aircraft.macAddress,
//                   style: AppTheme.valueStyle
//                       .copyWith(fontFamily: 'monospace')),
//             ),
//             // Action icon buttons (placeholders matching screenshot icons)
//             _IconBtn(icon: Icons.track_changes, tooltip: 'Track'),
//             _IconBtn(icon: Icons.bar_chart, tooltip: 'Stats'),
//             _IconBtn(
//               icon: Icons.airplanemode_active,
//               tooltip: 'Replay',
//               isCheckbox: true,
//             ),
//             _IconBtn(
//               icon: Icons.person_outline,
//               tooltip: 'Pilot',
//               isCheckbox: true,
//             ),
//             _IconBtn(
//               icon: Icons.home_outlined,
//               tooltip: 'Home',
//               isCheckbox: true,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _IconBtn extends StatelessWidget {
//   final IconData icon;
//   final String tooltip;
//   final bool isCheckbox;

//   const _IconBtn({
//     required this.icon,
//     required this.tooltip,
//     this.isCheckbox = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Tooltip(
//       message: tooltip,
//       child: SizedBox(
//         width: 28,
//         height: 28,
//         child: isCheckbox
//             ? Checkbox(
//                 value: false,
//                 onChanged: (_) {},
//                 materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                 side: const BorderSide(color: AppTheme.textSecondary),
//               )
//             : Icon(icon, size: 16, color: AppTheme.primary),
//       ),
//     );
//   }
// }




























// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../models/aircraft_model.dart';
// import '../providers/aircraft_provider.dart';

// class AircraftDetailPanel extends StatelessWidget {
//   const AircraftDetailPanel({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<AircraftProvider>(
//       builder: (context, provider, child) {
//         final aircraft = provider.selectedAircraft;

//         if (aircraft == null) {
//           return _emptyState();
//         }

//         return Container(
//           width: 420,
//           decoration: BoxDecoration(
//             color: const Color(0xFF0F172A).withOpacity(0.95),
//             borderRadius: BorderRadius.circular(28),
//             border: Border.all(
//               color: Colors.white.withOpacity(0.08),
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.45),
//                 blurRadius: 30,
//                 spreadRadius: 2,
//               ),
//             ],
//           ),
//           child: Column(
//             children: [
//               _header(aircraft),
//               Expanded(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [

//                       /// TOP STATUS CARDS
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _statusCard(
//                               title: 'Altitude',
//                               value:
//                                   '${aircraft.altitudeFt.toStringAsFixed(0)} ft',
//                               icon: Icons.flight_takeoff,
//                             ),
//                           ),
//                           const SizedBox(width: 14),
//                           Expanded(
//                             child: _statusCard(
//                               title: 'Velocity',
//                               value:
//                                   '${aircraft.velocityKmh.toStringAsFixed(0)} km/h',
//                               icon: Icons.speed,
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 14),

//                       Row(
//                         children: [
//                           Expanded(
//                             child: _statusCard(
//                               title: 'Heading',
//                               value:
//                                   '${aircraft.headingDeg.toStringAsFixed(0)}°',
//                               icon: Icons.explore,
//                             ),
//                           ),
//                           const SizedBox(width: 14),
//                           Expanded(
//                             child: _statusCard(
//                               title: 'Vertical Rate',
//                               value:
//                                   '${aircraft.verticalRate.toStringAsFixed(0)} fpm',
//                               icon: Icons.trending_up,
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 22),

//                       /// INFORMATION SECTION
//                       _sectionTitle('Aircraft Information'),

//                       const SizedBox(height: 14),

//                       _infoTile(
//                         icon: Icons.badge,
//                         title: 'ICAO',
//                         value: aircraft.icao,
//                       ),

//                       _infoTile(
//                         icon: Icons.airplane_ticket,
//                         title: 'Callsign',
//                         value: aircraft.callsign,
//                       ),

//                       _infoTile(
//                         icon: Icons.category,
//                         title: 'Aircraft Type',
//                         value: aircraft.aircraftType,
//                       ),

//                       _infoTile(
//                         icon: Icons.confirmation_number,
//                         title: 'Registration',
//                         value: aircraft.registration,
//                       ),

//                       _infoTile(
//                         icon: Icons.precision_manufacturing,
//                         title: 'Manufacturer',
//                         value: aircraft.manufacturer,
//                       ),

//                       _infoTile(
//                         icon: Icons.airplanemode_active,
//                         title: 'Model',
//                         value: aircraft.model,
//                       ),

//                       _infoTile(
//                         icon: Icons.business,
//                         title: 'Operator',
//                         value: aircraft.operatorName,
//                       ),

//                       const SizedBox(height: 22),

//                       /// POSITION SECTION
//                       _sectionTitle('Position Data'),

//                       const SizedBox(height: 14),

//                       _infoTile(
//                         icon: Icons.location_on,
//                         title: 'Latitude',
//                         value:
//                             aircraft.latitude.toStringAsFixed(5),
//                       ),

//                       _infoTile(
//                         icon: Icons.location_pin,
//                         title: 'Longitude',
//                         value:
//                             aircraft.longitude.toStringAsFixed(5),
//                       ),

//                       _infoTile(
//                         icon: Icons.gps_fixed,
//                         title: 'Position Source',
//                         value: aircraft.positionSource,
//                       ),

//                       const SizedBox(height: 22),

//                       /// SIGNAL SECTION
//                       _sectionTitle('Signal Information'),

//                       const SizedBox(height: 14),

//                       _infoTile(
//                         icon: Icons.radar,
//                         title: 'Message Type',
//                         value: aircraft.messageType,
//                       ),

//                       _infoTile(
//                         icon: Icons.network_check,
//                         title: 'SNR',
//                         value:
//                             '${aircraft.snr.toStringAsFixed(1)} dB',
//                       ),

//                       _infoTile(
//                         icon: aircraft.crcValid
//                             ? Icons.verified
//                             : Icons.error,
//                         title: 'CRC Status',
//                         value:
//                             aircraft.crcValid ? 'Valid' : 'Invalid',
//                         valueColor: aircraft.crcValid
//                             ? Colors.greenAccent
//                             : Colors.redAccent,
//                       ),

//                       const SizedBox(height: 30),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _header(AircraftInfo aircraft) {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Colors.cyan.withOpacity(0.2),
//             Colors.blue.withOpacity(0.05),
//           ],
//         ),
//         borderRadius: const BorderRadius.vertical(
//           top: Radius.circular(28),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 74,
//             height: 74,
//             decoration: BoxDecoration(
//               color: Colors.cyan.withOpacity(0.12),
//               shape: BoxShape.circle,
//             ),
//             child: Transform.rotate(
//               angle:
//                   aircraft.headingDeg * 3.1415926535 / 180,
//               child: const Icon(
//                 Icons.airplanemode_active,
//                 color: Colors.cyanAccent,
//                 size: 38,
//               ),
//             ),
//           ),

//           const SizedBox(width: 18),

//           Expanded(
//             child: Column(
//               crossAxisAlignment:
//                   CrossAxisAlignment.start,
//               children: [

//                 Text(
//                   aircraft.callsign,
//                   style: const TextStyle(
//                     fontSize: 28,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),

//                 const SizedBox(height: 6),

//                 Text(
//                   aircraft.operatorName,
//                   style: TextStyle(
//                     fontSize: 16,
//                     color:
//                         Colors.white.withOpacity(0.7),
//                   ),
//                 ),

//                 const SizedBox(height: 10),

//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 12,
//                     vertical: 6,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.cyan.withOpacity(0.15),
//                     borderRadius:
//                         BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     aircraft.aircraftType,
//                     style: const TextStyle(
//                       color: Colors.cyanAccent,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _statusCard({
//     required String title,
//     required String value,
//     required IconData icon,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.04),
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(
//           color: Colors.white.withOpacity(0.05),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment:
//             CrossAxisAlignment.start,
//         children: [

//           Icon(
//             icon,
//             color: Colors.cyanAccent,
//             size: 24,
//           ),

//           const SizedBox(height: 16),

//           Text(
//             title,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.6),
//               fontSize: 13,
//             ),
//           ),

//           const SizedBox(height: 6),

//           Text(
//             value,
//             style: const TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _infoTile({
//     required IconData icon,
//     required String title,
//     required String value,
//     Color valueColor = Colors.white,
//   }) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.035),
//         borderRadius: BorderRadius.circular(18),
//       ),
//       child: Row(
//         children: [

//           Container(
//             width: 42,
//             height: 42,
//             decoration: BoxDecoration(
//               color: Colors.cyan.withOpacity(0.12),
//               borderRadius:
//                   BorderRadius.circular(14),
//             ),
//             child: Icon(
//               icon,
//               color: Colors.cyanAccent,
//               size: 22,
//             ),
//           ),

//           const SizedBox(width: 14),

//           Expanded(
//             child: Column(
//               crossAxisAlignment:
//                   CrossAxisAlignment.start,
//               children: [

//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 13,
//                     color:
//                         Colors.white.withOpacity(0.55),
//                   ),
//                 ),

//                 const SizedBox(height: 4),

//                 Text(
//                   value,
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: valueColor,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _sectionTitle(String title) {
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: Text(
//         title,
//         style: const TextStyle(
//           fontSize: 18,
//           fontWeight: FontWeight.bold,
//           color: Colors.white,
//         ),
//       ),
//     );
//   }

//   Widget _emptyState() {
//     return Container(
//       width: 420,
//       decoration: BoxDecoration(
//         color: const Color(0xFF0F172A).withOpacity(0.95),
//         borderRadius: BorderRadius.circular(28),
//       ),
//       child: Center(
//         child: Column(
//           mainAxisAlignment:
//               MainAxisAlignment.center,
//           children: [

//             Icon(
//               Icons.radar,
//               size: 80,
//               color: Colors.cyan.withOpacity(0.5),
//             ),

//             const SizedBox(height: 20),

//             const Text(
//               'No Aircraft Selected',
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),

//             const SizedBox(height: 10),

//             Text(
//               'Tap an aircraft marker on the map',
//               style: TextStyle(
//                 fontSize: 15,
//                 color: Colors.white.withOpacity(0.6),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// lib/widgets/aircraft_detail_panel.dart
// Side panel shown on map when an aircraft marker is tapped.

import 'package:adsb_tracker/screens/aircraft_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/aircraft_model.dart';
import '../providers/aircraft_provider.dart';
import '../utils/app_theme.dart';
class AircraftDetailPanel extends StatelessWidget {
  const AircraftDetailPanel({super.key, required ScrollController scrollController});

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AircraftProvider>().selectedAircraft;
    if (a == null) return const SizedBox.shrink();

    return Material(
      color: AppTheme2.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _PanelHeader(aircraft: a),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
              child: _PanelBody(aircraft: a),
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  final AircraftInfo aircraft;
  const _PanelHeader({required this.aircraft});

  @override
  Widget build(BuildContext context) {
    final a = aircraft;
    final tagColor = AppTheme2.tagColor(a.messageType);
    return Container(
      color: tagColor.withOpacity(0.12),
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.icao,
                  style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800,
                    color: tagColor, fontFamily: 'monospace',
                    letterSpacing: 1.5)),
                if (a.callsign.isNotEmpty)
                  Text(a.callsign, style: const TextStyle(
                    fontSize: 14, color: AppTheme2.textPrimary,
                    fontWeight: FontWeight.w600)),
                if (a.model?.isNotEmpty == true)
                  Text(a.model!, style: const TextStyle(
                    fontSize: 11, color: AppTheme2.textSecond)),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                color: AppTheme2.textSecond,
                tooltip: 'Full details',
                onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) =>
                    AircraftDetailScreen(aircraft: a))),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                color: AppTheme2.danger,
                tooltip: 'Close',
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                  context.read<AircraftProvider>().closePanel();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PanelBody extends StatelessWidget {
  final AircraftInfo aircraft;
  const _PanelBody({required this.aircraft});

  @override
  Widget build(BuildContext context) {
    final a = aircraft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // KPI strip
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(children: [
            _Mini('ALT', a.altitudeFt != null && a.altitudeFt! > 0
              ? '${a.altitudeFt!.toStringAsFixed(0)} ft' : 'N/A',
              AppTheme2.primary),
            const SizedBox(width: 8),
            _Mini('SPD', a.groundspeedKmh != null && a.groundspeedKmh! > 0
              ? '${a.groundspeedKmh!.toStringAsFixed(0)} km/h' : 'N/A',
              AppTheme2.success),
            const SizedBox(width: 8),
            _Mini('HDG', a.headingDeg != null && a.headingDeg! > 0
              ? '${a.headingDeg!.toStringAsFixed(1)}°' : 'N/A',
              AppTheme2.warning),
          ]),
        ),
        const _Div(),
        _Row('Registration',  a.registration ?? 'N/A'),
        _Row('Operator',      a.operatorName ?? 'N/A'),
        _Row('Manufacturer',  a.manufacturerName ?? 'N/A'),
        _Row('Model',         a.model ?? 'N/A'),
        _Row('ICAO Type',     a.aircraftType ?? 'N/A'),
        if (a.serialNumber != null) _Row('Serial No.', a.serialNumber!),
        if (a.engines != null)      _Row('Engines',    a.engines!),
        const _Div(),
        
        if (a.hasPosition) ...[
          _Row('Latitude',  a.latitude!.toStringAsFixed(6)),
          _Row('Longitude', a.longitude!.toStringAsFixed(6)),
          const _Div(),
        ],
        _Row('SNR',
          a.snrDb != null ? '${a.snrDb!.toStringAsFixed(1)} dB' : 'N/A',
          color: _snrColor(a.snrDb ?? 0)),
        _Row('CRC',
          a.crcValid == true
              ? '✓ Valid'
              : a.crcValid == false
                  ? '✗ Invalid'
                  : 'Unknown',
          color: a.crcValid == true
              ? AppTheme2.success
              : a.crcValid == false
                  ? AppTheme2.danger
                  : AppTheme2.warning),
        // _Row('Msg Type', a.messageType),
      ],
    );
  }

  static Color _snrColor(double snr) {
    if (snr >= 18) return AppTheme2.success;
    if (snr >= 10) return AppTheme2.warning;
    return AppTheme2.danger;
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  final Color? color;
  const _Row(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Row(
        children: [
          SizedBox(width: 110,
            child: Text(label, style: const TextStyle(
              fontSize: 11, color: AppTheme2.textSecond))),
          Expanded(child: Text(value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12, color: color ?? AppTheme2.textPrimary,
              fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

class _Div extends StatelessWidget {
  const _Div();
  @override
  Widget build(BuildContext context) =>
    Container(height: 1, color: AppTheme2.border, margin:
      const EdgeInsets.symmetric(vertical: 4));
}

class _Mini extends StatelessWidget {
  final String label, value;
  final Color  color;
  const _Mini(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(children: [
        Text(label, style: TextStyle(
          fontSize: 9, color: color, fontWeight: FontWeight.w700,
          letterSpacing: 0.8)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(
          fontSize: 12, color: AppTheme2.textPrimary,
          fontWeight: FontWeight.w700)),
      ]),
    ),
  );
}