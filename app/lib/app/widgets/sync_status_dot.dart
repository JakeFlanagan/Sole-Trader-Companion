import 'package:flutter/material.dart';

/// Per-row sync status (synced / pending / conflicted) as a small colored
/// dot - design spec §3: "shown as a small colored dot rather than the old
/// app's icon/text convention" (the old app used `packed`/`has_photos`
/// icons for a different purpose; this is new).
class SyncStatusDot extends StatelessWidget {
  const SyncStatusDot({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      'pending' => Colors.amber,
      'conflicted' => scheme.error,
      _ => Colors.green,
    };
    return Tooltip(
      message: status,
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
