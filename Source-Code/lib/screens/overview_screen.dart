import 'package:flutter/material.dart';
import 'package:guardia/models/safety_models.dart';
import 'package:guardia/state/guardia_controller.dart';
import 'package:guardia/widgets/score_ring.dart';

/// Readiness overview and plain-language entry screen for GUARDIA.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key, required this.controller});

  final GuardiaController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Online Safety & Digital Rights',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Check your safety habits in plain language.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Run a structured safety assessment, spot missing protections, '
                  'and save a prioritized follow-up checklist — completely offline.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => controller.setTabIndex(1),
                      icon: const Icon(Icons.checklist),
                      label: const Text('Start Checklist'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => controller.setTabIndex(3),
                      icon: const Icon(Icons.menu_book_outlined),
                      label: const Text('Read Rights Guide'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ScoreRing(percent: controller.readinessPercent),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Safety Readiness',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller.answeredCount == 0
                            ? 'No items checked yet. Start the checklist to identify missing steps.'
                            : '${controller.answeredCount} of ${controller.totalQuestionCount} items reviewed.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _StatPill(
                            label: 'Done',
                            value: '${controller.completedCount}',
                            color: scheme.primaryContainer,
                            textColor: scheme.onPrimaryContainer,
                          ),
                          _StatPill(
                            label: 'Missing',
                            value: '${controller.missingCount}',
                            color: scheme.errorContainer,
                            textColor: scheme.onErrorContainer,
                          ),
                          _StatPill(
                            label: 'Follow-ups',
                            value: '${controller.openFollowUpCount}',
                            color: scheme.secondaryContainer,
                            textColor: scheme.onSecondaryContainer,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          '4 Core Safety Pillars',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        for (final category in SafetyCategory.values) ...[
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: CircleAvatar(
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
                child: Icon(category.icon),
              ),
              title: Text(
                category.label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(category.summary),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => controller.setTabIndex(
                category == SafetyCategory.rights ? 3 : 1,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
    required this.textColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
