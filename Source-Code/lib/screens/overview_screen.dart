import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:guardia/app.dart';
import 'package:guardia/models/safety_models.dart';
import 'package:guardia/state/guardia_controller.dart';
import 'package:guardia/widgets/priority_badge.dart';
import 'package:guardia/widgets/score_ring.dart';

/// Readiness overview, category breakdown, and gap-detection screen for GUARDIA.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key, required this.controller});

  final GuardiaController controller;

  Future<void> _copySummary(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: controller.buildPlainTextSummary()),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied readiness summary to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final missing = controller.missingQuestions;
    final unsavedCount = controller.unsavedMissingQuestions.length;
    final categories = controller.categoryReadinessList;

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
                      onPressed: () => controller.openChecklistForCategory(null),
                      icon: const Icon(Icons.checklist),
                      label: Text(
                        controller.answeredCount == 0
                            ? 'Start Checklist'
                            : 'Continue Checklist',
                      ),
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Your Safety Readiness',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (controller.answeredCount > 0 ||
                              controller.followUps.isNotEmpty)
                            IconButton(
                              tooltip: 'Copy safety summary',
                              icon: const Icon(Icons.copy_outlined, size: 18),
                              onPressed: () => _copySummary(context),
                            ),
                        ],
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
        if (missing.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            color: scheme.errorContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: scheme.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Identified Missing Actions (${missing.length})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final question in missing.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          PriorityBadge(priority: question.defaultPriority),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              question.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (missing.length > 3)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 6),
                      child: Text(
                        '+ ${missing.length - 3} more gap${missing.length - 3 == 1 ? '' : 's'} detected',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (unsavedCount > 0)
                        FilledButton.icon(
                          onPressed: () =>
                              syncMissingGapsWithFeedback(context, controller),
                          icon: const Icon(Icons.playlist_add_check),
                          label: Text(
                            'Save $unsavedCount gap${unsavedCount == 1 ? '' : 's'} to Follow-Up',
                          ),
                        )
                      else
                        FilledButton.tonalIcon(
                          onPressed: () => controller.setTabIndex(2),
                          icon: const Icon(Icons.flag_outlined),
                          label: const Text('All Gaps Saved — Open Follow-Up'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          'Readiness by Safety Pillar',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        for (final item in categories) ...[
          _CategoryReadinessCard(
            readiness: item,
            onTap: () => controller.openChecklistForCategory(item.category),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _CategoryReadinessCard extends StatelessWidget {
  const _CategoryReadinessCard({
    required this.readiness,
    required this.onTap,
  });

  final CategoryReadiness readiness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final category = readiness.category;
    final progress = readiness.totalQuestions == 0
        ? 0.0
        : readiness.answeredCount / readiness.totalQuestions;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                    child: Icon(category.icon),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          category.summary,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(
                      readiness.applicableCount == 0
                          ? 'Not started'
                          : '${readiness.readinessPercent}%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${readiness.answeredCount}/${readiness.totalQuestions} reviewed',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Done: ${readiness.doneCount}  •  Missing: ${readiness.missingCount}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: readiness.missingCount > 0
                          ? scheme.error
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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
