// lib/screens/home_screen.dart
// Root screen — adapts layout for mobile vs. web/tablet via LayoutBuilder.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/aircraft_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/map_view.dart';
import '../widgets/aircraft_detail_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
void initState() {
  super.initState();

  Future.microtask(() {
    context.read<AircraftProvider>().initialize();
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Breakpoint: ≥ 700 px wide → side-by-side layout (tablet / web).
          final isWide = constraints.maxWidth >= 700;
          return isWide
              ? _WideLayout(panelWidth: AppTheme.panelWidth)
              : const _NarrowLayout();
        },
      ),
    );
  }
}

// ── Wide layout (tablet / web) ─────────────────────────────────────────────
// Panel floats over the map on the left, matching the screenshot exactly.

class _WideLayout extends StatelessWidget {
  final double panelWidth;
  const _WideLayout({required this.panelWidth});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AircraftProvider>();

     print("Aircraft count: ${provider.activeAircraft.length}");

    return Stack(
      children: [
        // Full-screen map
        const Positioned.fill(child: MapView()),

        // ADS-B badge top-right
        const CydBadge(),

        // Loading overlay
        if (provider.isLoading) const _LoadingOverlay(),

        // Error snackbar trigger
        if (provider.errorMessage != null)
          _ErrorBanner(message: provider.errorMessage!),

        // Side panel — animated slide in from left
        AnimatedPositioned(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          left: provider.isPanelOpen ? 8 : -panelWidth - 16,
          top: 8,
          bottom: 8,
          width: panelWidth,
          child: const AircraftDetailPanel(),
        ),

        // Floating "tap an aircraft" hint when panel is closed
        if (!provider.isPanelOpen && !provider.isLoading)
          const _TapHint(),
      ],
    );
  }
}

// ── Narrow layout (mobile) ─────────────────────────────────────────────────
// Panel slides up from the bottom as a modal sheet.

class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AircraftProvider>();

    print("Aircraft count: ${provider.activeAircraft.length}");

    return Stack(
      children: [
        const Positioned.fill(child: MapView()),
        const CydBadge(),
        if (provider.isLoading) const _LoadingOverlay(),
      ],
    );
  }
}

// Trigger bottom sheet from mobile provider changes.
class _MobileSheetTrigger extends StatelessWidget {
  const _MobileSheetTrigger();

  @override
  Widget build(BuildContext context) {
    // Watch only isPanelOpen to avoid unnecessary rebuilds.
    final isOpen = context.select<AircraftProvider, bool>(
      (p) => p.isPanelOpen,
    );

    if (!isOpen) return const SizedBox.shrink();

    // Programmatically show modal sheet.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.3,
          maxChildSize: 0.92,
          builder: (_, scrollController) =>
              const AircraftDetailPanel(),
        ),
      );
    });

    return const SizedBox.shrink();
  }
}

// ── Helper widgets ─────────────────────────────────────────────────────────

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black26,
        child: const Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 16,
      left: 16,
      right: 16,
      child: Material(
        borderRadius: BorderRadius.circular(8),
        color: AppTheme.danger,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            'Error: $message',
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
      ),
    );
  }
}

class _TapHint extends StatelessWidget {
  const _TapHint();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 24,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app, color: Colors.white, size: 16),
              SizedBox(width: 6),
              Text(
                'Tap an aircraft to view details',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
