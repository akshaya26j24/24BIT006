import 'package:flutter/material.dart';
import 'package:guardia/models/safety_models.dart';
import 'package:guardia/state/guardia_controller.dart';
import 'package:guardia/widgets/priority_badge.dart';

/// Structured online safety checklist assessment screen.
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key, required this.controller});

  final GuardiaController controller;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  SafetyCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final controller = widget.controller;
    final questions = controller.questionsForCategory(_selectedCategory);
    final total = controller.totalQuestionCount;
    final answered = controller.answeredCount;
    final progress = total == 0 ? 0.0 : answered / total;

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
                  selected: _selectedCategory == null,
                  label: const Text('All'),
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
              ),
              for (final category in SafetyCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: _selectedCategory == category,
                    avatar: Icon(category.icon, size: 16),
                    label: Text(category.shortLabel),
                    onSelected: (_) => setState(() {
                      _selectedCategory =
                          _selectedCategory == category ? null : category;
                    }),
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
              return _ChecklistQuestionCard(
                question: question,
                currentAnswer: current,
                onSelectAnswer: (answer) =>
                    controller.setAnswer(question.id, answer),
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
    required this.onSelectAnswer,
    required this.onOpenDetails,
  });

  final ChecklistQuestion question;
  final AssessmentAnswer currentAnswer;
  final ValueChanged<AssessmentAnswer> onSelectAnswer;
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
          ],
        ),
      ),
    );
  }
}
