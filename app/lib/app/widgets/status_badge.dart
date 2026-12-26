import 'package:flutter/material.dart';

import '../../domain/pipeline.dart';
import '../theme.dart';

/// The colored status pill shown on Inventory rows - mirrors `.badge-*` in
/// `stc-old-frontend/static/style.css` (dim background wash + the same hue
/// for the text), keyed off [badgeColorKey].
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.primaryStatus, required this.subStatus});

  final String primaryStatus;
  final String subStatus;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final (bg, fg) = switch (badgeColorKey(primaryStatus, subStatus)) {
      'green' => (colors.greenDim, colors.green),
      'amber' => (colors.amberDim, colors.amber),
      'cyan' => (colors.cyanDim, colors.cyan),
      'red' => (colors.redDim, colors.red),
      'purple' => (colors.purpleDim, colors.purple),
      _ => (colors.bg3, colors.t2),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
      child: Text(subStatus, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}
