import 'package:flutter/material.dart';
import 'package:guardia/models/safety_models.dart';

/// Compact tinted badge showing High, Medium, or Low priority.
class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final SafetyPriority priority;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg) = switch (priority) {
      SafetyPriority.high => (scheme.errorContainer, scheme.onErrorContainer),
      SafetyPriority.medium => (
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
        ),
      SafetyPriority.low => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        priority.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
