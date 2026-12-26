import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      OverviewScreen(controller: controller),
      AssessmentScreen(controller: controller),
      FollowUpScreen(controller: controller),
      GuideScreen(controller: controller),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shield_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(_titles[controller.selectedTabIndex]),
          ],
        ),
        actions: [
          PopupMenuButton<ThemeMode>(
            tooltip: 'Theme appearance',
            icon: Icon(_themeIcon(controller.themeMode)),
            onSelected: controller.setThemeMode,
            itemBuilder: (context) => const <PopupMenuEntry<ThemeMode>>[
              PopupMenuItem(
                value: ThemeMode.system,
                child: Text('System theme'),
              ),
              PopupMenuItem(
                value: ThemeMode.light,
                child: Text('Light theme'),
              ),
              PopupMenuItem(
                value: ThemeMode.dark,
                child: Text('Dark theme'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: controller.selectedTabIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: controller.selectedTabIndex,
        onDestinationSelected: controller.setTabIndex,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Checklist',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Follow-Up',
          ),
          NavigationDestination(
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
