// lib/screens/aircraft_list_screen.dart
//
// Full-screen list of every detected ADS-B message.
// Each card shows: ICAO, callsign, type badge, CRC status, SNR,
// operator, model, altitude, speed, heading, vertical rate.
// Tapping a card opens the detail panel (same as tapping a map marker).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/aircraft_model.dart';
import '../providers/aircraft_provider.dart';
import '../utils/app_theme.dart';
import 'aircraft_detail_screen.dart';

class AircraftListScreen extends StatefulWidget {
  const AircraftListScreen({super.key});

  @override
  State<AircraftListScreen> createState() => _AircraftListScreenState();
}

class _AircraftListScreenState extends State<AircraftListScreen> {
  String _search = '';
  String _filter = 'ALL'; // ALL | POSITION | IDENT | VELOCITY | SURFACE

  static const _filters = ['ALL', 'POSITION', 'IDENT', 'VELOCITY', 'SURFACE'];

  List<AircraftInfo> _apply(List<AircraftInfo> src) {
    var list = src;

    // Filter by message type
    if (_filter != 'ALL') {
      list = list.where((a) {
        final t = a.messageType.toUpperCase();
        switch (_filter) {
          case 'POSITION': return t.contains('POSITION');
          case 'IDENT':    return t == 'IDENTIFICATION';
          case 'VELOCITY': return t.contains('VELOCITY');
          case 'SURFACE':  return t == 'SURFACE_POSITION';
          default: return true;
        }
      }).toList();
    }

    // Text search — ICAO, callsign, registration, model, operator
    if (_search.trim().isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((a) =>
        a.icao.toLowerCase().contains(q) ||
        a.callsign.toLowerCase().contains(q) ||
        a.registration?.toLowerCase().contains(q) == true ||
        a.model?.toLowerCase().contains(q) == true ||
        a.operatorName?.toLowerCase().contains(q) == true,
      ).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AircraftProvider>();
    final filtered = _apply(provider.activeAircraft);

    return Scaffold(
      backgroundColor: AppTheme2.surface,
      appBar: _buildAppBar(provider),
      body: Column(
        children: [
          _SearchBar(onChanged: (v) => setState(() => _search = v)),
          const SizedBox(height: 14),
          // _FilterChips(
          //   selected: _filter,
          //   onSelected: (f) => setState(() => _filter = f),
          //   filters: _filters,
          // ),
          const SizedBox(height: 4),
          _StatsRow(aircraft: provider.activeAircraft),
          const SizedBox(height: 8),
          Expanded(
            child: provider.isLoading
                ? const _LoadingView()
                : filtered.isEmpty
                    ? _EmptyView(hasSearch: _search.isNotEmpty || _filter != 'ALL')
                    : RefreshIndicator(
                        color: AppTheme2.primary,
                        backgroundColor: AppTheme2.surface,
                        onRefresh: provider.refresh,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) => _AircraftCard(
                            aircraft: filtered[i],
                            index: i,
                            onTap: () => Navigator.push(
                              ctx,
                              MaterialPageRoute(
                                builder: (_) => AircraftDetailScreen(
                                  aircraft: filtered[i],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(AircraftProvider provider) {
    return AppBar(
      backgroundColor: AppTheme2.surface,
      title: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppTheme2.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.radar, color: AppTheme2.primary, size: 18),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ADS-B Detector',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                  color: AppTheme2.textPrimary)),
              Text('Live feed', style: TextStyle(fontSize: 11,
                color: AppTheme2.textSecond)),
            ],
          ),
        ],
      ),
      actions: [
        // Live indicator dot
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PulseDot(),
                const SizedBox(width: 4),
                const Text('LIVE', style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700,
                  color: AppTheme2.success, letterSpacing: 1)),
              ],
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: AppTheme2.textSecond),
          tooltip: 'Refresh',
          onPressed: provider.refresh,
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppTheme2.border),
      ),
    );
  }
}

// ── Search bar ────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: TextField(
        onChanged: onChanged,
        style: const TextStyle(color: AppTheme2.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search ICAO, callsign, registration, operator...',
          hintStyle: const TextStyle(color: AppTheme2.textMuted, fontSize: 13),
          prefixIcon: const Icon(Icons.search, color: AppTheme2.textMuted, size: 20),
          filled: true,
          fillColor: AppTheme2.surfaceAlt,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppTheme2.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppTheme2.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppTheme2.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

// ── Filter chips ──────────────────────────────────────────────────────────

class _FilterChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;
  final List<String> filters;
  const _FilterChips({required this.selected, required this.onSelected,
    required this.filters});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final f = filters[i];
          final isSelected = f == selected;
          return GestureDetector(
            onTap: () => onSelected(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme2.primary.withOpacity(0.2)
                    : AppTheme2.surfaceAlt,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppTheme2.primary : AppTheme2.border,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  f,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppTheme2.primary : AppTheme2.textSecond,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Stats row ─────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final List<AircraftInfo> aircraft;
  const _StatsRow({required this.aircraft});

  @override
  Widget build(BuildContext context) {
    final total    = aircraft.length;
    // final withPos  = aircraft.where((a) => a.hasPosition).length;
    final crcOk    = aircraft.where((a) => a.crcValid == true).length;
    // final climbing = aircraft.where((a) => a.isClimbing).length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _StatChip(label: '$total', sub: 'Total', color: AppTheme2.primary),
          const SizedBox(width: 8),
          // _StatChip(label: '$withPos', sub: 'Tracked', color: AppTheme2.success),
          // const SizedBox(width: 8),
          _StatChip(label: '$crcOk', sub: 'CRC ✓', color: AppTheme2.warning),
          // const SizedBox(width: 8),
          // _StatChip(label: '$climbing', sub: 'Climbing', color: const Color(0xFF58A6FF)),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label, sub;
  final Color color;
  const _StatChip({required this.label, required this.sub, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w700, color: color)),
            Text(sub, style: const TextStyle(
              fontSize: 10, color: AppTheme2.textSecond, letterSpacing: 0.3)),
          ],
        ),
      ),
    );
  }
}

// ── Aircraft card ─────────────────────────────────────────────────────────

class _AircraftCard extends StatelessWidget {
  final AircraftInfo aircraft;
  final int index;
  final VoidCallback onTap;
  const _AircraftCard({required this.aircraft, required this.index,
    required this.onTap});

  @override
  Widget build(BuildContext context) {
    final a = aircraft;
    final tagColor = AppTheme2.tagColor(a.messageType);
    final registration = a.registration?.trim();
    final modelName = a.model?.trim();
    final verticalRate = a.verticalRateFpm;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppTheme2.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme2.border),
            ),
            child: Column(
              children: [
                // ── Header row ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Row(
                    children: [
                      // Airplane icon circle
                      Container(
                        width: 60, height: 40,
                        decoration: BoxDecoration(
                          color: tagColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: FittedBox(
                            child: Center(
                              child: Text(
                                a.aircraftType ?? 'Unknown Type',
                                style: TextStyle(fontSize: 20, color: tagColor),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // ICAO + callsign
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(a.icao,
                                  style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700,
                                    color: AppTheme2.textPrimary,
                                    fontFamily: 'monospace',
                                    letterSpacing: 1.2)),
                                const SizedBox(width: 8),
                                if (a.callsign.isNotEmpty)
                                  Text(a.callsign,
                                    style: const TextStyle(
                                      fontSize: 13, color: AppTheme2.primary,
                                      fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if ((registration ?? '').isNotEmpty)
                                  registration
                                else
                                  'Unknown Registration',
                                if ((modelName ?? '').isNotEmpty)
                                  modelName
                                else
                                  'Unknown Model',
                              ].join('  •  '),
                              style: const TextStyle(
                                fontSize: 11, color: AppTheme2.textSecond),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Right badges
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // _TypeBadge(label: a.messageType, color: tagColor),
                          const SizedBox(height: 4),
                          _CrcBadge(valid: a.crcValid == true),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Divider ───────────────────────────────────────────
                Container(height: 1, color: AppTheme2.border.withOpacity(0.6)),

                // ── Data grid ─────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Row(
                    children: [
                      _DataCell(
                        icon: Icons.flight,
                        label: 'ALT',
                        value: a.altitudeFt != null && a.altitudeFt! > 0
                          ? '${_fmt(a.altitudeFt!)} ft'
                          : a.messageType == 'SURFACE_POSITION' ? 'GND' : '—',
                        color: AppTheme2.primary,
                      ),
                      _DataCell(
                        icon: Icons.speed,
                        label: 'SPD',
                        value: a.groundspeedKmh != null && a.groundspeedKmh! > 0
                          ? '${_fmt(a.groundspeedKmh!)} km/h'
                          : '—',
                        color: AppTheme2.success,
                      ),
                      _DataCell(
                        icon: Icons.explore_outlined,
                        label: 'HDG',
                        value: a.headingDeg != null && a.headingDeg! > 0
                          ? '${a.headingDeg!.toStringAsFixed(1)}°'
                          : '—',
                        color: AppTheme2.warning,
                      ),
                      _DataCell(
                        icon: Icons.signal_cellular_alt,
                        label: 'SNR',
                        value: a.snrDb != null && a.snrDb! > 0
                            ? '${a.snrDb!.toStringAsFixed(1)} dB'
                            : '—',
                        color: a.snrDb != null ? _snrColor(a.snrDb!) : AppTheme2.textMuted,
                      ),
                    ],
                  ),
                ),

                // ── Operator + vertical rate footer ───────────────────
                if (a.operatorName?.isNotEmpty == true ||
                    (verticalRate != null && verticalRate != 0))
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                    decoration: BoxDecoration(
                      color: AppTheme2.surfaceAlt.withOpacity(0.5),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (a.operatorName?.isNotEmpty == true) ...[
                          const Icon(Icons.business, size: 12,
                            color: AppTheme2.textMuted),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(a.operatorName ?? 'Unknown Operator',
                              style: const TextStyle(
                                fontSize: 11, color: AppTheme2.textSecond),
                              overflow: TextOverflow.ellipsis),
                          ),
                        ] else
                          const Spacer(),
                        if (verticalRate != null && verticalRate != 0) ...[
                          Icon(
                            verticalRate > 0
                                ? Icons.trending_up
                                : Icons.trending_down,
                            size: 13,
                            color: verticalRate > 0
                                ? AppTheme2.success
                                : AppTheme2.danger,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${verticalRate.abs().toStringAsFixed(0)} ft/min',
                            style: TextStyle(
                              fontSize: 11,
                              color: verticalRate > 0
                                  ? AppTheme2.success
                                  : AppTheme2.danger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _fmt(double v) => v.toStringAsFixed(0);

  static Color _snrColor(double snr) {
    if (snr >= 18) return AppTheme2.success;
    if (snr >= 10) return AppTheme2.warning;
    return AppTheme2.danger;
  }
}

// ── Small reusable widgets ────────────────────────────────────────────────

// class _TypeBadge extends StatelessWidget {
//   final String label;
//   final Color  color;
//   const _TypeBadge({required this.label, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.15),
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(color: color.withOpacity(0.4)),
//       ),
//       child: Text(label,
//         style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
//           color: color, letterSpacing: 0.8)),
//     );
//   }
// }

class _CrcBadge extends StatelessWidget {
  final bool valid;
  const _CrcBadge({required this.valid});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: (valid ? AppTheme2.success : AppTheme2.danger).withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        valid ? 'CRC ✓' : 'CRC ✗',
        style: TextStyle(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: valid ? AppTheme2.success : AppTheme2.danger,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final IconData icon;
  final String   label, value;
  final Color    color;
  const _DataCell({required this.icon, required this.label,
    required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 10, color: color.withOpacity(0.7)),
            const SizedBox(width: 3),
            Text(label, style: TextStyle(
              fontSize: 9, color: color.withOpacity(0.7),
              fontWeight: FontWeight.w600, letterSpacing: 0.8)),
          ]),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(
            fontSize: 12, color: AppTheme2.textPrimary,
            fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 8, height: 8,
        decoration: const BoxDecoration(
          color: AppTheme2.success, shape: BoxShape.circle),
      ),
    );
  }
}

// ── Empty / Loading states ────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: AppTheme2.primary, strokeWidth: 2),
          SizedBox(height: 16),
          Text('Scanning 1090 MHz...', style: TextStyle(
            color: AppTheme2.textSecond, fontSize: 13)),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final bool hasSearch;
  const _EmptyView({required this.hasSearch});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(hasSearch ? Icons.search_off : Icons.radar,
            size: 48, color: AppTheme2.textMuted),
          const SizedBox(height: 12),
          Text(hasSearch ? 'No matching aircraft' : 'No signals detected',
            style: const TextStyle(color: AppTheme2.textSecond, fontSize: 14)),
          const SizedBox(height: 4),
          Text(hasSearch ? 'Try a different search or filter' :
            'Waiting for ADS-B messages on 1090 MHz',
            style: const TextStyle(color: AppTheme2.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}