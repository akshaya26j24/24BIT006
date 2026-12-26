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
      find.text('Readiness by Safety Pillar'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Readiness by Safety Pillar'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Rights & Reporting'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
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

  testWidgets(
    'M3 detects missing actions, scores categories, and saves prioritized gaps to Follow-Up',
    (WidgetTester tester) async {
      final controller = GuardiaController();
      addTearDown(controller.dispose);

      await controller.setAnswer('acc_unique_passwords', AssessmentAnswer.done);
      await controller.setAnswer('acc_two_factor', AssessmentAnswer.missing);
      await controller.setAnswer(
        'priv_social_visibility',
        AssessmentAnswer.missing,
      );
      await controller.setAnswer(
        'dev_screen_lock',
        AssessmentAnswer.notApplicable,
      );

      await tester.pumpWidget(GuardiaApp(controller: controller));

      expect(find.text('33%'), findsOneWidget);
      await tester.ensureVisible(find.text('Save 2 gaps to Follow-Up'));
      await tester.pumpAndSettle();
      expect(find.text('Identified Missing Actions (2)'), findsOneWidget);
      expect(find.text('Save 2 gaps to Follow-Up'), findsOneWidget);

      await tester.tap(find.text('Save 2 gaps to Follow-Up'));
      await tester.pumpAndSettle();

      expect(controller.followUps.length, 2);
      expect(controller.followUps.first.priority, SafetyPriority.high);
      expect(controller.followUps.last.priority, SafetyPriority.medium);
      await tester.ensureVisible(find.text('All Gaps Saved — Open Follow-Up'));
      await tester.pumpAndSettle();
      expect(find.text('All Gaps Saved — Open Follow-Up'), findsOneWidget);

      await tester.tap(find.text('All Gaps Saved — Open Follow-Up'));
      await tester.pumpAndSettle();

      expect(controller.selectedTabIndex, 2);
      expect(
        find.text('Enable two-step verification (2FA) on email and financial apps'),
        findsOneWidget,
      );
      expect(
        find.text('Limit who can see your profile, friend list, and past posts'),
        findsOneWidget,
      );
    },
  );

  test(
    'GuardiaController computes category readiness and avoids duplicate follow-ups',
    () async {
      final controller = GuardiaController();
      addTearDown(controller.dispose);

      expect(controller.themeMode, ThemeMode.system);
      await controller.setThemeMode(ThemeMode.dark);
      expect(controller.themeMode, ThemeMode.dark);

      await controller.setAnswer('acc_unique_passwords', AssessmentAnswer.done);
      await controller.setAnswer('acc_two_factor', AssessmentAnswer.missing);
      await controller.setAnswer(
        'acc_recovery_codes',
        AssessmentAnswer.notApplicable,
      );

      final accounts = controller.categoryReadiness(SafetyCategory.accounts);
      expect(accounts.totalQuestions, 3);
      expect(accounts.answeredCount, 3);
      expect(accounts.doneCount, 1);
      expect(accounts.missingCount, 1);
      expect(accounts.readinessPercent, 50);

      final addedFirst = await controller.syncMissingToFollowUp();
      final addedSecond = await controller.syncMissingToFollowUp();
      expect(addedFirst, 1);
      expect(addedSecond, 0);
      expect(controller.followUps.length, 1);
    },
  );
}
