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
      if (!mounted) return;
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
              : _NarrowLayout();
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
          child: AircraftDetailPanel(scrollController: ScrollController(),),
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

// ── Narrow layout (mobile) ─────────────────────────────────────────────────
// Completely optimized: listener is part of layout lifecycle, removing the 
// invisible widget that was breaking Stack constraints.
class _NarrowLayout extends StatefulWidget {
  const _NarrowLayout();

  @override
  State<_NarrowLayout> createState() => _NarrowLayoutState();
}

class _NarrowLayoutState extends State<_NarrowLayout> {
  bool _isSheetOpen = false;
  late AircraftProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<AircraftProvider>();
    _provider.addListener(_onProviderChanged);
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderChanged);
    super.dispose();
  }

  void _onProviderChanged() {
    if (!mounted) return;

    if (_provider.isPanelOpen &&
        _provider.selectedAircraft != null &&
        !_isSheetOpen) {
      
      _isSheetOpen = true;

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;

        await showModalBottomSheet(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) {
            return DraggableScrollableSheet(
              initialChildSize: 0.65,
              minChildSize: 0.3,
              maxChildSize: 0.92,
              builder: (_, scrollController) {
                return AircraftDetailPanel(
                  scrollController: scrollController,
                );
              },
            );
          },
        );

        if (!mounted) return;
        
        // Reset state after bottom sheet is dismissed by user
        context.read<AircraftProvider>().closePanel();
        _isSheetOpen = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final errorMessage = context.select<AircraftProvider, String?>(
      (p) => p.errorMessage,
    );
    final selected = context.select<AircraftProvider, dynamic>(
      (p) => p.selectedAircraft,
    );

    return Stack(
      children: [
        // Map consumes 100% of the constraints properly now
        const MapView(),
        
        const CydBadge(),
        
        if (errorMessage != null)
          _ErrorBanner(message: errorMessage),
          
        if (selected == null && errorMessage == null)
          const _TapHint(),
      ],
    );
  }
}

// ── Helper widgets ─────────────────────────────────────────────────────────

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black26,
      child: const Center(
        child: CircularProgressIndicator(
          color: AppTheme.danger,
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
