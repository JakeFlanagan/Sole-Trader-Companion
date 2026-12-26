import 'package:flutter/material.dart';

import '../../domain/pipeline.dart';
import '../theme.dart';

/// The small segmented progress bar showing how far along the List, Sold,
/// or Return pipeline an item is - mirrors `.pipeline`/`.pipeline-seg` in
/// `stc-old-frontend/static/style.css`. Renders nothing for [segments]
/// empty (Refund, or a Return branch endpoint - see [pipelineSegments]).
class PipelineBar extends StatelessWidget {
  const PipelineBar({super.key, required this.segments});

  final List<PipelineSegmentState> segments;

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) return const SizedBox.shrink();
    final colors = appColorsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Cap at 80px when there's room, but shrink to whatever the parent
        // actually allocates - a hard-coded width here would force this bar
        // to overflow instead of yielding space to its siblings.
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(0, 80).toDouble()
            : 80.0;
        return Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: width,
            height: 6,
            child: Row(
              children: [
                for (final segment in segments)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: switch (segment) {
                          PipelineSegmentState.done => colors.accentDark,
                          PipelineSegmentState.current => colors.cyan,
                          PipelineSegmentState.upcoming => colors.bg4,
                        },
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
