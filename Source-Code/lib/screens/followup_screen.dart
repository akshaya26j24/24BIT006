import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:guardia/models/safety_models.dart';
import 'package:guardia/state/guardia_controller.dart';
import 'package:guardia/widgets/priority_badge.dart';

/// Prioritized follow-up action checklist screen with filtering and custom tasks.
class FollowUpScreen extends StatefulWidget {
  const FollowUpScreen({super.key, required this.controller});

  final GuardiaController controller;

  @override
  State<FollowUpScreen> createState() => _FollowUpScreenState();
}

class _FollowUpScreenState extends State<FollowUpScreen> {
  SafetyPriority? _priorityFilter;
  bool _hideCompleted = false;

  Future<void> _copyPlan(BuildContext context) async {
    final summary = widget.controller.buildPlainTextSummary();
    await Clipboard.setData(ClipboardData(text: summary));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied safety checklist plan to clipboard.')),
    );
  }

  Future<void> _openAddTaskDialog(BuildContext context) async {
    final result = await showDialog<_NewFollowUpResult>(
      context: context,
      builder: (_) => const _AddFollowUpDialog(),
    );

    if (result != null) {
      await widget.controller.addCustomFollowUp(
        title: result.title,
        category: result.category,
        priority: result.priority,
        notes: result.notes,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final controller = widget.controller;
    final allItems = controller.followUps;
    final filteredItems = allItems.where((item) {
      if (_priorityFilter != null && item.priority != _priorityFilter) {
        return false;
      }
      if (_hideCompleted && item.isCompleted) {
        return false;
      }
      return true;
    }).toList(growable: false);

    return Scaffold(
      body: allItems.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      size: 52,
                      color: scheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No saved follow-up items yet',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Mark missing items in the Safety Checklist and save them here, '
                      'or add your own custom safety task.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              controller.openChecklistForCategory(null),
                          icon: const Icon(Icons.checklist),
                          label: const Text('Go to Safety Checklist'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _openAddTaskDialog(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Custom Action'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : Column(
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
                            children: [
                              Expanded(
                                child: Text(
                                  '${controller.openFollowUpCount} open  •  ${controller.completedFollowUpCount} done',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _copyPlan(context),
                                icon: const Icon(Icons.copy_outlined, size: 16),
                                label: const Text('Copy Plan'),
                              ),
                              if (controller.completedFollowUpCount > 0)
                                TextButton(
                                  onPressed: controller.clearCompletedFollowUps,
                                  child: const Text('Clear done'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: allItems.isEmpty
                                  ? 0
                                  : controller.completedFollowUpCount /
                                      allItems.length,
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
                          selected: _priorityFilter == null,
                          label: Text('All (${allItems.length})'),
                          onSelected: (_) =>
                              setState(() => _priorityFilter = null),
                        ),
                      ),
                      for (final priority in SafetyPriority.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: _priorityFilter == priority,
                            label: Text(
                              '${priority.label} (${allItems.where((i) => i.priority == priority).length})',
                            ),
                            onSelected: (_) => setState(() {
                              _priorityFilter = _priorityFilter == priority
                                  ? null
                                  : priority;
                            }),
                          ),
                        ),
                      FilterChip(
                        selected: _hideCompleted,
                        label: const Text('Open only'),
                        onSelected: (selected) =>
                            setState(() => _hideCompleted = selected),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: filteredItems.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'No follow-up items match this filter.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => setState(() {
                                  _priorityFilter = null;
                                  _hideCompleted = false;
                                }),
                                child: const Text('Show all items'),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 84),
                          itemCount: filteredItems.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return _FollowUpCard(
                              item: item,
                              onToggleCompleted: () =>
                                  controller.toggleFollowUpCompleted(item.id),
                              onChangePriority: (priority) =>
                                  controller.updateFollowUpPriority(
                                    item.id,
                                    priority,
                                  ),
                              onDelete: () =>
                                  controller.removeFollowUp(item.id),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddTaskDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Action'),
      ),
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({
    required this.item,
    required this.onToggleCompleted,
    required this.onChangePriority,
    required this.onDelete,
  });

  final FollowUpItem item;
  final VoidCallback onToggleCompleted;
  final ValueChanged<SafetyPriority> onChangePriority;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: item.isCompleted
          ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
          : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 10, 10, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: item.isCompleted,
              onChanged: (_) => onToggleCompleted(),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        item.category.icon,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.category.shortLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      PopupMenuButton<SafetyPriority>(
                        tooltip: 'Change priority',
                        onSelected: onChangePriority,
                        itemBuilder: (context) => [
                          for (final p in SafetyPriority.values)
                            PopupMenuItem(
                              value: p,
                              child: Text('Set ${p.label} priority'),
                            ),
                        ],
                        child: PriorityBadge(priority: item.priority),
                      ),
                      IconButton(
                        tooltip: 'Remove follow-up',
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: onDelete,
                      ),
                    ],
                  ),
                  Text(
                    item.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: item.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      color: item.isCompleted ? scheme.onSurfaceVariant : null,
                    ),
                  ),
                  if (item.notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.notes,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewFollowUpResult {
  const _NewFollowUpResult({
    required this.title,
    required this.category,
    required this.priority,
    required this.notes,
  });

  final String title;
  final SafetyCategory category;
  final SafetyPriority priority;
  final String notes;
}

class _AddFollowUpDialog extends StatefulWidget {
  const _AddFollowUpDialog();

  @override
  State<_AddFollowUpDialog> createState() => _AddFollowUpDialogState();
}

class _AddFollowUpDialogState extends State<_AddFollowUpDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  SafetyCategory _selectedCategory = SafetyCategory.accounts;
  SafetyPriority _selectedPriority = SafetyPriority.high;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Follow-Up Action'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Action title',
                  hintText: 'e.g. Enable 2FA on bank app',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an action title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<SafetyCategory>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final category in SafetyCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Text(category.label),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<SafetyPriority>(
                initialValue: _selectedPriority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final priority in SafetyPriority.values)
                    DropdownMenuItem(
                      value: priority,
                      child: Text(priority.label),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPriority = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Steps or reminder details',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(
                _NewFollowUpResult(
                  title: _titleController.text,
                  category: _selectedCategory,
                  priority: _selectedPriority,
                  notes: _notesController.text,
                ),
              );
            }
          },
          child: const Text('Save Action'),
        ),
      ],
    );
  }
}
