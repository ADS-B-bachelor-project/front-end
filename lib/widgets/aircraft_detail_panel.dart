// lib/widgets/aircraft_detail_panel.dart
// The white slide-in panel that shows aircraft details — mirrors the
// left panel in the screenshot (header + info rows + flights + active list).

import 'package:adsb_tracker/widgets/info_row.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/aircraft_model.dart';
import '../providers/aircraft_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import 'airplane_marker.dart';

class AircraftDetailPanel extends StatelessWidget {
  const AircraftDetailPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AircraftProvider>();
    final aircraft = provider.selectedAircraft;

    if (aircraft == null) return const SizedBox.shrink();

    return Material(
      elevation: AppTheme.panelElevation,
      borderRadius: BorderRadius.circular(AppTheme.panelRadius),
      color: AppTheme.surface,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PanelHeader(aircraft: aircraft),
            const PanelDivider(),
            _InfoSection(aircraft: aircraft),
            const PanelDivider(),
            _PreviousFlightsSection(aircraft: aircraft),
            const PanelDivider(),
            _ActiveAircraftSection(provider: provider),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────

class _PanelHeader extends StatelessWidget {
  final AircraftInfo aircraft;
  const _PanelHeader({required this.aircraft});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Text('Aircraft Information', style: AppTheme.titleStyle),
          ),
          // Red close button matching the screenshot's ×
          InkWell(
            borderRadius: BorderRadius.circular(4),
            onTap: () => context.read<AircraftProvider>().closePanel(),
            child: Container(
              padding: const EdgeInsets.all(4),
              child: const Icon(Icons.close,
                  color: AppTheme.danger, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Info rows ──────────────────────────────────────────────────────────────

class _InfoSection extends StatelessWidget {
  final AircraftInfo aircraft;
  const _InfoSection({required this.aircraft});

  @override
  Widget build(BuildContext context) {
    final ap = aircraft.aircraftPosition;
    final pp = aircraft.pilotPosition;
    final hp = aircraft.homePosition;

    return Column(
      children: [
        InfoRow(label: 'MAC Address', value: aircraft.macAddress),
        InfoRow(
          label: 'Serial Number',
          value: aircraft.serialNumber,
          hasBackground: true,
        ),
        InfoRow(
          label: 'Operator ID',
          value: aircraft.operatorId,
          isWarning: aircraft.operatorId == 'Not Specified',
        ),
        InfoRow(
          label: 'Aircraft Type',
          value: aircraft.aircraftType,
          hasBackground: true,
        ),
        InfoRow(
          label: 'Flight Purpose',
          value: aircraft.flightPurpose,
          isWarning: aircraft.flightPurpose == 'Not specified',
        ),
        InfoRow(
          label: 'Aircraft position',
          value: formatCoordinatePair(ap.latitude, ap.longitude),
          hasBackground: true,
        ),
        InfoRow(
          label: 'Pilot position',
          value: formatCoordinatePair(pp.latitude, pp.longitude),
        ),
        InfoRow(
          label: 'Home position',
          value: formatCoordinatePair(hp.latitude, hp.longitude),
          hasBackground: true,
        ),
        InfoRow(
          label: 'Speed xyz',
          value: formatSpeedXy(
              aircraft.speedXyz.x, aircraft.speedXyz.y),
        ),
        InfoRow(
          label: 'Altitude',
          value: formatMeters(aircraft.altitude),
          hasBackground: true,
        ),
        InfoRow(
          label: 'Pilot Height',
          value: formatMeters(aircraft.pilotHeight),
        ),
      ],
    );
  }
}

// ── Previous flights ───────────────────────────────────────────────────────

class _PreviousFlightsSection extends StatelessWidget {
  final AircraftInfo aircraft;
  const _PreviousFlightsSection({required this.aircraft});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Previous Flights'),
        ...aircraft.previousFlights.map(
          (flight) => _FlightRow(record: flight),
        ),
      ],
    );
  }
}

class _FlightRow extends StatelessWidget {
  final FlightRecord record;
  const _FlightRow({required this.record});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              formatFlightTimestamp(record.timestamp),
              style: AppTheme.valueStyle,
            ),
          ),
          // Play button icon
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: AppTheme.primary,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Active aircraft table ──────────────────────────────────────────────────

class _ActiveAircraftSection extends StatelessWidget {
  final AircraftProvider provider;
  const _ActiveAircraftSection({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Active Aircraft'),
        // Table header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text('MAC-Address', style: AppTheme.labelStyle),
              ),
              // Icon column headers
              ...List.generate(
                5,
                (i) => const SizedBox(width: 28),
              ),
            ],
          ),
        ),
        const PanelDivider(),
        // Table rows
        ...provider.activeAircraft.map(
          (aircraft) => _ActiveAircraftRow(
            aircraft: aircraft,
            isSelected:
                provider.selectedAircraft?.macAddress == aircraft.macAddress,
            onTap: () => provider.selectAircraft(aircraft),
          ),
        ),
      ],
    );
  }
}

class _ActiveAircraftRow extends StatelessWidget {
  final AircraftInfo aircraft;
  final bool isSelected;
  final VoidCallback onTap;

  const _ActiveAircraftRow({
    required this.aircraft,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: isSelected
            ? AppTheme.primary.withOpacity(0.08)
            : Colors.transparent,
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(aircraft.macAddress,
                  style: AppTheme.valueStyle
                      .copyWith(fontFamily: 'monospace')),
            ),
            // Action icon buttons (placeholders matching screenshot icons)
            _IconBtn(icon: Icons.track_changes, tooltip: 'Track'),
            _IconBtn(icon: Icons.bar_chart, tooltip: 'Stats'),
            _IconBtn(
              icon: Icons.airplanemode_active,
              tooltip: 'Replay',
              isCheckbox: true,
            ),
            _IconBtn(
              icon: Icons.person_outline,
              tooltip: 'Pilot',
              isCheckbox: true,
            ),
            _IconBtn(
              icon: Icons.home_outlined,
              tooltip: 'Home',
              isCheckbox: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isCheckbox;

  const _IconBtn({
    required this.icon,
    required this.tooltip,
    this.isCheckbox = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 28,
        height: 28,
        child: isCheckbox
            ? Checkbox(
                value: false,
                onChanged: (_) {},
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                side: const BorderSide(color: AppTheme.textSecondary),
              )
            : Icon(icon, size: 16, color: AppTheme.primary),
      ),
    );
  }
}

// class PanelDivider extends StatelessWidget {
//   const PanelDivider({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const Divider();
//   }
// }

// class SectionHeader extends StatelessWidget {
//   final String title;
//   const SectionHeader({required this.title});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
//       child: Text(title, style: AppTheme.titleStyle.copyWith(fontSize: 16)),
//     );
//   }
// }

// class InfoRow extends StatelessWidget {
//   final String label;
//   final String value;
//   final bool hasBackground;
//   final bool isWarning;

//   const InfoRow({
//     required this.label,
//     required this.value,
//     this.hasBackground = false,
//     this.isWarning = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: hasBackground ? AppTheme.surface.withOpacity(0.05) : null,
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//       child: Row(
//         children: [
//           SizedBox(
//             width: 120,
//             child: Text(label, style: AppTheme.labelStyle),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: isWarning
//                   ? AppTheme.valueStyle.copyWith(color: AppTheme.danger)
//                   : AppTheme.valueStyle,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
