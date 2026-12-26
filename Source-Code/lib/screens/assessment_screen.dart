import 'package:flutter/material.dart';
import 'package:guardia/app.dart';
import 'package:guardia/models/safety_models.dart';
import 'package:guardia/state/guardia_controller.dart';
import 'package:guardia/widgets/priority_badge.dart';

/// Structured online safety checklist assessment screen.
class AssessmentScreen extends StatelessWidget {
  const AssessmentScreen({super.key, required this.controller});

  final GuardiaController controller;

  Future<void> _saveSingleGap(
    BuildContext context,
    ChecklistQuestion question,
  ) async {
    final added = await controller.saveQuestionAsFollowUp(question);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? 'Added "${question.title}" to Follow-Up checklist.'
              : 'Already saved in Follow-Up checklist.',
        ),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => controller.setTabIndex(2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedCategory = controller.selectedChecklistCategory;
    final questions = controller.questionsForCategory(selectedCategory);
    final total = controller.totalQuestionCount;
    final answered = controller.answeredCount;
    final progress = total == 0 ? 0.0 : answered / total;
    final unsavedGaps = controller.unsavedMissingQuestions.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Assessment Progress',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$answered / $total reviewed',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                    ),
                  ),
                  if (controller.missingCount > 0) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.flag_circle_outlined,
                          size: 18,
                          color: scheme.error,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${controller.missingCount} missing action${controller.missingCount == 1 ? '' : 's'} detected',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (unsavedGaps > 0)
                          FilledButton.tonal(
                            onPressed: () =>
                                syncMissingGapsWithFeedback(context, controller),
                            child: Text('Save $unsavedGaps to Follow-Up'),
                          )
                        else
                          TextButton(
                            onPressed: () => controller.setTabIndex(2),
                            child: const Text('View Follow-Up'),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: selectedCategory == null,
                  label: const Text('All'),
                  onSelected: (_) => controller.setChecklistCategory(null),
                ),
              ),
              for (final category in SafetyCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: selectedCategory == category,
                    avatar: Icon(category.icon, size: 16),
                    label: Text(category.shortLabel),
                    onSelected: (_) => controller.setChecklistCategory(
                      selectedCategory == category ? null : category,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: questions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final question = questions[index];
              final current = controller.answerFor(question.id);
              final isSaved = controller.isQuestionSavedAsFollowUp(question.id);
              return _ChecklistQuestionCard(
                question: question,
                currentAnswer: current,
                isSavedToFollowUp: isSaved,
                onSelectAnswer: (answer) =>
                    controller.setAnswer(question.id, answer),
                onSaveGap: () => _saveSingleGap(context, question),
                onOpenDetails: () => _showQuestionDetails(context, question),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showQuestionDetails(
    BuildContext context,
    ChecklistQuestion question,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(question.category.icon, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          question.category.label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      PriorityBadge(priority: question.defaultPriority),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    question.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Why it matters',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(question.plainSummary, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Real-world example',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(question.example, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Practical steps',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (var i = 0; i < question.actionSteps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${i + 1}. ',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: scheme.primary,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              question.actionSteps[i],
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ChecklistQuestionCard extends StatelessWidget {
  const _ChecklistQuestionCard({
    required this.question,
    required this.currentAnswer,
    required this.isSavedToFollowUp,
    required this.onSelectAnswer,
    required this.onSaveGap,
    required this.onOpenDetails,
  });

  final ChecklistQuestion question;
  final AssessmentAnswer currentAnswer;
  final bool isSavedToFollowUp;
  final ValueChanged<AssessmentAnswer> onSelectAnswer;
  final VoidCallback onSaveGap;
  final VoidCallback onOpenDetails;

  static const List<AssessmentAnswer> _choices = <AssessmentAnswer>[
    AssessmentAnswer.done,
    AssessmentAnswer.missing,
    AssessmentAnswer.notApplicable,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(question.category.icon, size: 18, color: scheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    question.category.shortLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                PriorityBadge(priority: question.defaultPriority),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              question.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              question.plainSummary,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final choice in _choices)
                        ChoiceChip(
                          label: Text(choice.label),
                          selected: currentAnswer == choice,
                          onSelected: (selected) {
                            onSelectAnswer(
                              selected ? choice : AssessmentAnswer.unanswered,
                            );
                          },
                        ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: onOpenDetails,
                  icon: const Icon(Icons.info_outline, size: 18),
                  label: const Text('Details'),
                ),
              ],
            ),
            if (currentAnswer == AssessmentAnswer.missing) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (isSavedToFollowUp)
                    Chip(
                      avatar: Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: scheme.primary,
                      ),
                      label: const Text('Saved in Follow-Up'),
                    )
                  else
                    ActionChip(
                      avatar: const Icon(Icons.add_task, size: 16),
                      label: const Text('Save to Follow-Up'),
                      onPressed: onSaveGap,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
