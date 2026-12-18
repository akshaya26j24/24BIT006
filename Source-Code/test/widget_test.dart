import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardia/app.dart';
import 'package:guardia/models/safety_models.dart';
import 'package:guardia/state/guardia_controller.dart';

void main() {
  testWidgets('M1 shell renders Overview dashboard and all 4 navigation tabs', (
    WidgetTester tester,
  ) async {
    final controller = GuardiaController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(GuardiaApp(controller: controller));

    expect(find.text('GUARDIA'), findsOneWidget);
    expect(find.text('Your Safety Readiness'), findsOneWidget);

    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Checklist'), findsOneWidget);
    expect(find.text('Follow-Up'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Rights & Reporting'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('4 Core Safety Pillars'), findsOneWidget);
    expect(find.text('Accounts & Passwords'), findsOneWidget);
    expect(find.text('Privacy & Sharing'), findsOneWidget);
    expect(find.text('Devices & Networks'), findsOneWidget);
    expect(find.text('Rights & Reporting'), findsOneWidget);

    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();
    expect(controller.selectedTabIndex, 1);
    expect(find.text('Safety Checklist'), findsOneWidget);

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(controller.selectedTabIndex, 3);
    expect(find.text('Rights & Guide'), findsOneWidget);
  });

  testWidgets(
    'M2 assessment filters categories, updates answers, and shows plain-language details',
    (WidgetTester tester) async {
      final controller = GuardiaController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(GuardiaApp(controller: controller));
      await tester.tap(find.text('Checklist'));
      await tester.pumpAndSettle();

      expect(find.text('0 / 12 reviewed'), findsOneWidget);
      expect(
        find.text('Use a unique password for every important account'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Done').first);
      await tester.pumpAndSettle();
      expect(find.text('1 / 12 reviewed'), findsOneWidget);
      expect(controller.completedCount, 1);
      expect(controller.readinessPercent, 100);

      await tester.tap(find.widgetWithText(FilterChip, 'Privacy'));
      await tester.pumpAndSettle();
      expect(
        find.text('Use a unique password for every important account'),
        findsNothing,
      );
      expect(
        find.text('Limit who can see your profile, friend list, and past posts'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Missing').first);
      await tester.pumpAndSettle();
      expect(controller.missingCount, 1);
      expect(controller.readinessPercent, 50);

      await tester.tap(find.text('Details').first);
      await tester.pumpAndSettle();
      expect(find.text('Why it matters'), findsOneWidget);
      expect(find.text('Real-world example'), findsOneWidget);
      expect(find.text('Practical steps'), findsOneWidget);
    },
  );

  test('GuardiaController updates theme mode and answers', () async {
    final controller = GuardiaController();
    addTearDown(controller.dispose);

    expect(controller.themeMode, ThemeMode.system);
    await controller.setThemeMode(ThemeMode.dark);
    expect(controller.themeMode, ThemeMode.dark);

    await controller.setAnswer('acc_two_factor', AssessmentAnswer.missing);
    expect(controller.answerFor('acc_two_factor'), AssessmentAnswer.missing);
    expect(controller.missingCount, 1);
  });
}
