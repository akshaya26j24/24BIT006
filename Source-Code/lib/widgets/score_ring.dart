import 'package:flutter/material.dart';

/// Displays the user's online safety readiness percentage with a circular ring.
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.percent,
    this.size = 84,
    this.label = 'Readiness',
  });

  final int percent;
  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    final clamped = percent.clamp(0, 100);
    final scheme = Theme.of(context).colorScheme;
    final progressColor = clamped >= 75
        ? scheme.primary
        : clamped >= 40
            ? scheme.tertiary
            : scheme.secondary;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: clamped / 100,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              backgroundColor: scheme.surfaceContainerHighest,
              color: progressColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$clamped%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
