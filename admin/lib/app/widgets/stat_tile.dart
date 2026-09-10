import 'package:flutter/material.dart';

import '../theme.dart';

/// One headline figure with its label, and optionally a second line of
/// context underneath (what the number is out of, when it was measured).
///
/// Colour is not decoration here: [tone] is what makes "3 locked out" read
/// as amber and "0 locked out" read as ordinary, so a full row of these
/// can be scanned in one pass without reading a single label.
enum StatTone { neutral, good, warning, bad }

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.tone = StatTone.neutral,
    this.icon,
  });

  final String label;
  final String value;
  final String? detail;
  final StatTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final valueColor = switch (tone) {
      StatTone.neutral => colors.t1,
      StatTone.good => colors.green,
      StatTone.warning => colors.amber,
      StatTone.bad => colors.red,
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.bg2,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: colors.t3),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w600,
                    color: colors.t3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: valueColor),
          ),
          if (detail != null) ...[
            const SizedBox(height: 2),
            Text(detail!, style: TextStyle(fontSize: 12, color: colors.t2)),
          ],
        ],
      ),
    );
  }
}

/// The stat row every screen opens with. Wraps rather than scrolls, so a
/// narrow window stacks the tiles instead of hiding half of them off the
/// right edge.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.tiles, this.minTileWidth = 170});

  final List<Widget> tiles;
  final double minTileWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final columns = (constraints.maxWidth / (minTileWidth + spacing)).floor().clamp(1, 6);
        final width = (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [for (final tile in tiles) SizedBox(width: width, child: tile)],
        );
      },
    );
  }
}
