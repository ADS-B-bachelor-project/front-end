// lib/widgets/info_row.dart
// Reusable label/value row used throughout the detail panel.

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isWarning;   // Orange text for "Not Specified" etc.
  final bool hasBackground;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.isWarning = false,
    this.hasBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: hasBackground ? AppTheme.rowBg : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label — fixed width so values align
          SizedBox(
            width: 130,
            child: Text(label, style: AppTheme.labelStyle),
          ),
          Expanded(
            child: Text(
              value,
              style: isWarning ? AppTheme.warningStyle : AppTheme.valueStyle,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

/// Thin divider between sections.
class PanelDivider extends StatelessWidget {
  const PanelDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, thickness: 0.8, color: AppTheme.divider);
  }
}

/// Bold section header inside the panel.
class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Text(title, style: AppTheme.sectionHeaderStyle),
    );
  }
}
