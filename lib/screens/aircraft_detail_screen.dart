// lib/screens/aircraft_detail_screen.dart
// Full detail view opened when tapping a card in the list.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/aircraft_model.dart';
import '../utils/app_theme.dart';

class AircraftDetailScreen extends StatefulWidget {
  final AircraftInfo aircraft;
  const AircraftDetailScreen({super.key, required this.aircraft});

  @override
  State<AircraftDetailScreen> createState() => _AircraftDetailScreenState();

  static Color _snrColor(double snr) {
    if (snr >= 18) return AppTheme2.success;
    if (snr >= 10) return AppTheme2.warning;
    return AppTheme2.danger;
  }
}

class _AircraftDetailScreenState extends State<AircraftDetailScreen> {
  @override
  String? _selectedType;

  @override
  void initState() {
    super.initState();

    final keys = widget.aircraft.messagesByType.keys.toList();
    _selectedType = keys.isNotEmpty ? keys.first : null;
  }
  Widget build(BuildContext context) {
    final a = widget.aircraft;
    final tagColor = AppTheme2.tagColor(a.messageType);
    final pos = a.messagesByType[_selectedType ?? ''];
    final vel = a.messagesByType['VELOCITY'] ??
            a.messagesByType['AIRBORNE_VELOCITY'];

    return Scaffold(
      backgroundColor: AppTheme2.bg,
      body: CustomScrollView(
        slivers: [
          // ── Hero app bar ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppTheme2.surface,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              color: AppTheme2.textPrimary,
              onPressed: () => Navigator.pop(context),
            ),
            // actions: [
            //   Padding(
            //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            //     child: _TypeBadge(label: a.messageType, color: tagColor),
            //   ),
            // ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      tagColor.withOpacity(0.25),
                      AppTheme2.surface,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 80, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(a.icao,
                              style: TextStyle(
                                fontSize: 32, fontWeight: FontWeight.w800,
                                color: tagColor, fontFamily: 'monospace',
                                letterSpacing: 2)),
                            const SizedBox(width: 14),
                              Text(a.callsign,
                                style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w600,
                                  color: AppTheme2.textPrimary)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                           a.registration,
                            a.manufacturerName,
                           a.model,
                          ].join('  ·  '),
                          style: const TextStyle(
                            fontSize: 13, color: AppTheme2.textSecond),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

         SliverToBoxAdapter(
  child: Padding(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _KpiGrid(aircraft: a),
        const SizedBox(height: 16),

        _Section(
          title: 'Aircraft Identity',
          icon: Icons.badge_outlined,
          children: [
            _Row('ICAO Hex', a.icao, mono: true),
            _Row('Callsign', a.callsign),
            _Row('Registration', a.registration ?? 'Unknown'),
            _Row('Manufacturer', a.manufacturerName ?? 'Unknown'),
            _Row('Model', a.model ?? 'Unknown'),
            _Row('Type', a.aircraftType ?? 'Unknown'),
          ],
        ),

        const SizedBox(height: 12),

        _Section(
          title: 'Position',
          icon: Icons.location_on_outlined,
          children: [
           _Row(
  'Latitude',
  (a.getFieldAs<double>('POSITION', 'latitude') ?? a.latitude)?.toString() ?? 'Unknown',
),
            _Row(
              'Longitude',
              (a.getFieldAs<double>('POSITION', 'longitude') ?? a.longitude)?.toString() ?? 'Unknown',
            ),
            _Row(
              'Altitude',
              '${(a.getFieldAs<double>('POSITION', 'altitude_ft') ?? a.altitudeFt ?? 0).toString()} ft',
            ),
          ],
        ),

        const SizedBox(height: 12),

        _Section(
          title: 'Velocity',
          icon: Icons.speed_outlined,
          children: [
            _Row(
              'Ground Speed',
              '${a.groundspeedKmh ?? 0} km/h',
            ),
            _Row(
              'Heading',
              '${a.headingDeg ?? 0}°',
            ),
            _Row(
              'Vertical Rate',
              '${a.verticalRateFpm ?? 0} ft/min',
            ),
          ],
        ),

        const SizedBox(height: 12),

        _Section(
          title: 'Signal',
          icon: Icons.signal_cellular_alt_outlined,
          children: [
            _Row('SNR', '${a.snrDb ?? 0} dB'),
            _Row('CRC', a.crcValid == true ? 'Valid' : 'Invalid'),
            // _Row('Message Type', a.messageType),
          ],
        ),

        const SizedBox(height: 12),

        _Section(
          title: 'Operator',
          icon: Icons.business_outlined,
          children: [
            _Row('Airline', a.operatorName ?? 'Unknown'),
            _Row('ICAO', a.operatorIcao ?? 'Unknown'),
          ],
        ),

        const SizedBox(height: 32),
      ],
    ),
  ),
),
        ],
      ),
    );
  }
}

// ── KPI grid at the top ───────────────────────────────────────────────────

class _KpiGrid extends StatefulWidget {
  final AircraftInfo aircraft;
  const _KpiGrid({required this.aircraft});

  @override
  State<_KpiGrid> createState() => _KpiGridState();
}

class _KpiGridState extends State<_KpiGrid> {
  @override
  Widget build(BuildContext context) {
    final a = widget.aircraft;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.4,
      children: [
        _KpiCard(
          icon: Icons.flight,
          label: 'Altitude',
          value: a.altitudeFt != null && a.altitudeFt! > 0
            ? '${a.altitudeFt!.toStringAsFixed(0)} ft'
            : 'N/A',
          color: AppTheme2.primary,
        ),
        _KpiCard(
          icon: Icons.speed,
          label: 'Speed',
          value: a.groundspeedKmh != null && a.groundspeedKmh! > 0
            ? '${a.groundspeedKmh!.toStringAsFixed(0)} km/h'
            : 'N/A',
          color: AppTheme2.success,
        ),
        _KpiCard(
          icon: Icons.explore_outlined,
          label: 'Heading',
          value: a.headingDeg != null && a.headingDeg! > 0
            ? '${a.headingDeg!.toStringAsFixed(1)}°'
            : 'N/A',
          color: AppTheme2.warning,
        ),
        _KpiCard(
          icon: a.verticalStatus == 'Climbing'
            ? Icons.trending_up
            : a.verticalStatus == 'Descending'
              ? Icons.trending_down
              : Icons.trending_flat,
          label: 'Vertical',
          value: a.verticalRateFpm != null && a.verticalRateFpm! != 0
            ? '${a.verticalRateFpm! > 0 ? "+" : ""}${a.verticalRateFpm!.toStringAsFixed(0)} fpm'
            : 'Level',
          color: a.verticalStatus == 'Climbing'
            ? AppTheme2.success
            : a.verticalStatus == 'Descending'
              ? AppTheme2.danger
              : AppTheme2.textSecond,
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String   label, value;
  final Color    color;
  const _KpiCard({required this.icon, required this.label,
    required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: TextStyle(
                fontSize: 10, color: color.withOpacity(0.8),
                fontWeight: FontWeight.w600, letterSpacing: 0.5)),
              Text(value, style: const TextStyle(
                fontSize: 14, color: AppTheme2.textPrimary,
                fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Section card ──────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String         title;
  final IconData       icon;
  final List<Widget>   children;
  const _Section({required this.title, required this.icon,
    required this.children});

  @override
  Widget build(BuildContext context) {
    final nonEmpty = children.where((c) => c is! SizedBox).toList();
    if (nonEmpty.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme2.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme2.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                Icon(icon, size: 15, color: AppTheme2.primary),
                const SizedBox(width: 7),
                Text(title, style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: AppTheme2.textPrimary, letterSpacing: 0.3)),
              ],
            ),
          ),
          Container(height: 1, color: AppTheme2.border),
          ...children,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String  label, value;
  final bool    mono;
  final Color?  color;
  const _Row(this.label, this.value,
    {this.mono = false, this.color, this.highlight = false});
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        border: const Border(
          bottom: BorderSide(color: AppTheme2.border, width: 0.5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(
              fontSize: 12, color: AppTheme2.textSecond))),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: color ?? AppTheme2.textPrimary,
                fontWeight: FontWeight.w500,
                fontFamily: mono ? 'monospace' : null,
                backgroundColor: highlight
                  ? AppTheme2.primary.withOpacity(0.08) : null,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class _HexRow extends StatelessWidget {
  final String hex;
  const _HexRow({required this.hex});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: hex));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Hex copied to clipboard'),
          duration: Duration(seconds: 2),
          backgroundColor: AppTheme2.surface,
        ));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            const SizedBox(
              width: 130,
              child: Text('Raw Hex', style: TextStyle(
                fontSize: 12, color: AppTheme2.textSecond))),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(hex, style: const TextStyle(
                      fontSize: 11, color: AppTheme2.primary,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.copy, size: 12, color: AppTheme2.textMuted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final String label;
  final Color  color;
  const _TypeBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(label, style: TextStyle(
        fontSize: 11, fontWeight: FontWeight.w700,
        color: color, letterSpacing: 0.8)),
    );
  }
}