import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:guardia/screens/assessment_screen.dart';
import 'package:guardia/screens/followup_screen.dart';
import 'package:guardia/screens/guide_screen.dart';
import 'package:guardia/screens/overview_screen.dart';
import 'package:guardia/state/guardia_controller.dart';
import 'package:guardia/theme/app_theme.dart';

/// Syncs unsaved missing actions to Follow-Up and displays a confirmation snackbar.
Future<void> syncMissingGapsWithFeedback(
  BuildContext context,
  GuardiaController controller,
) async {
  final added = await controller.syncMissingToFollowUp();
  if (!context.mounted) return;
  final message = added > 0
      ? 'Saved $added missing action${added == 1 ? '' : 's'} to Follow-Up checklist.'
      : 'All identified gaps are already in your Follow-Up checklist.';
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      action: SnackBarAction(
        label: 'View',
        onPressed: () => controller.setTabIndex(2),
      ),
    ),
  );
}

/// Root Material 3 application widget for GUARDIA.
class GuardiaApp extends StatefulWidget {
  const GuardiaApp({super.key, this.controller});

  final GuardiaController? controller;

  @override
  State<GuardiaApp> createState() => _GuardiaAppState();
}

class _GuardiaAppState extends State<GuardiaApp> {
  late final GuardiaController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? GuardiaController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'GUARDIA',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.themeMode,
          home: GuardiaShell(controller: _controller),
        );
      },
    );
  }
}

enum _ShellMenuAction {
  themeSystem,
  themeLight,
  themeDark,
  copySummary,
  resetProgress,
}

/// Primary 4-tab navigation shell for GUARDIA.
class GuardiaShell extends StatelessWidget {
  const GuardiaShell({super.key, required this.controller});

  final GuardiaController controller;

  static const List<String> _titles = <String>[
    'GUARDIA',
    'Safety Checklist',
    'Follow-Up Plan',
    'Rights & Guide',
  ];

  Future<void> _handleMenuAction(
    BuildContext context,
    _ShellMenuAction action,
  ) async {
    switch (action) {
      case _ShellMenuAction.themeSystem:
        await controller.setThemeMode(ThemeMode.system);
      case _ShellMenuAction.themeLight:
        await controller.setThemeMode(ThemeMode.light);
      case _ShellMenuAction.themeDark:
        await controller.setThemeMode(ThemeMode.dark);
      case _ShellMenuAction.copySummary:
        await Clipboard.setData(
          ClipboardData(text: controller.buildPlainTextSummary()),
        );
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Copied GUARDIA checklist summary to clipboard.'),
          ),
        );
      case _ShellMenuAction.resetProgress:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Reset saved progress?'),
            content: const Text(
              'This clears your checklist answers and saved follow-up items on this device.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Reset'),
              ),
            ],
          ),
        );
        if (confirmed == true) {
          await controller.resetAssessmentAndFollowUps();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Local progress cleared.')),
          );
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      OverviewScreen(controller: controller),
      AssessmentScreen(controller: controller),
      FollowUpScreen(controller: controller),
      GuideScreen(controller: controller),
    ];

    final openFollowUps = controller.openFollowUpCount;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shield_outlined,
              color: scheme.primary,
            ),
            const SizedBox(width: 8),
            Text(_titles[controller.selectedTabIndex]),
          ],
        ),
        actions: [
          PopupMenuButton<_ShellMenuAction>(
            tooltip: 'Appearance & options',
            icon: Icon(_themeIcon(controller.themeMode)),
            onSelected: (action) => _handleMenuAction(context, action),
            itemBuilder: (context) => const <PopupMenuEntry<_ShellMenuAction>>[
              PopupMenuItem(
                value: _ShellMenuAction.themeSystem,
                child: Text('System theme'),
              ),
              PopupMenuItem(
                value: _ShellMenuAction.themeLight,
                child: Text('Light theme'),
              ),
              PopupMenuItem(
                value: _ShellMenuAction.themeDark,
                child: Text('Dark theme'),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: _ShellMenuAction.copySummary,
                child: Text('Copy summary'),
              ),
              PopupMenuItem(
                value: _ShellMenuAction.resetProgress,
                child: Text('Reset progress'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (controller.lastError != null)
              MaterialBanner(
                content: Text(controller.lastError!),
                backgroundColor: scheme.errorContainer,
                actions: [
                  TextButton(
                    onPressed: controller.initialize,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            Expanded(
              child: IndexedStack(
                index: controller.selectedTabIndex,
                children: pages,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: controller.selectedTabIndex,
        onDestinationSelected: controller.setTabIndex,
        destinations: <NavigationDestination>[
          const NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: 'Overview',
          ),
          const NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Checklist',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: openFollowUps,
              isLabelVisible: openFollowUps > 0,
              child: const Icon(Icons.flag_outlined),
            ),
            selectedIcon: Badge.count(
              count: openFollowUps,
              isLabelVisible: openFollowUps > 0,
              child: const Icon(Icons.flag),
            ),
            label: 'Follow-Up',
          ),
          const NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Guide',
          ),
        ],
      ),
    );
  }

  IconData _themeIcon(ThemeMode mode) => switch (mode) {
    ThemeMode.system => Icons.brightness_auto_outlined,
    ThemeMode.light => Icons.light_mode_outlined,
    ThemeMode.dark => Icons.dark_mode_outlined,
  };
}
