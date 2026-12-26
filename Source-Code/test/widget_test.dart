import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardia/app.dart';
import 'package:guardia/models/safety_models.dart';
import 'package:guardia/services/storage_service.dart';
import 'package:guardia/state/guardia_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('M1 shell renders Overview dashboard and all 4 navigation tabs', (
    WidgetTester tester,
  ) async {
    final controller = GuardiaController(storage: StorageService.inMemory());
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
      final controller = GuardiaController(storage: StorageService.inMemory());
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
      final controller = GuardiaController(storage: StorageService.inMemory());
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
      await tester.scrollUntilVisible(
        find.text('Save 2 gaps to Follow-Up'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Identified Missing Actions (2)'), findsOneWidget);
      expect(find.text('Save 2 gaps to Follow-Up'), findsOneWidget);

      await tester.tap(find.text('Save 2 gaps to Follow-Up'));
      await tester.pumpAndSettle();

      expect(controller.followUps.length, 2);
      expect(controller.followUps.first.priority, SafetyPriority.high);
      expect(controller.followUps.last.priority, SafetyPriority.medium);
      await tester.scrollUntilVisible(
        find.text('All Gaps Saved — Open Follow-Up'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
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

  testWidgets(
    'M4 Follow-Up filters priorities, toggles completion, and validates custom actions',
    (WidgetTester tester) async {
      final controller = GuardiaController(storage: StorageService.inMemory());
      addTearDown(controller.dispose);

      await controller.setAnswer('acc_two_factor', AssessmentAnswer.missing);
      await controller.setAnswer(
        'priv_oversharing_docs',
        AssessmentAnswer.missing,
      );
      await controller.syncMissingToFollowUp();

      await tester.pumpWidget(GuardiaApp(controller: controller));
      await tester.tap(find.text('Follow-Up'));
      await tester.pumpAndSettle();

      expect(find.text('2 open  •  0 done'), findsOneWidget);
      expect(find.text('High (1)'), findsOneWidget);
      expect(find.text('Low (1)'), findsOneWidget);

      await tester.tap(find.text('High (1)'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enable two-step verification (2FA) on email and financial apps'),
        findsOneWidget,
      );
      expect(
        find.text('Never post IDs, boarding passes, tickets, or home clues online'),
        findsNothing,
      );

      await tester.tap(find.text('All (2)'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      expect(find.text('1 open  •  1 done'), findsOneWidget);

      await tester.tap(find.text('Add Action'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Action'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter an action title.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Action title'),
        'Review bank login alerts',
      );
      await tester.tap(find.text('Save Action'));
      await tester.pumpAndSettle();

      expect(controller.followUps.length, 3);
      expect(find.text('Review bank login alerts'), findsOneWidget);
    },
  );

  testWidgets(
    'M4 Guide searches topics, filters categories, and opens detail sheet',
    (WidgetTester tester) async {
      final controller = GuardiaController(storage: StorageService.inMemory());
      addTearDown(controller.dispose);

      await tester.pumpWidget(GuardiaApp(controller: controller));
      await tester.tap(find.text('Guide'));
      await tester.pumpAndSettle();

      expect(
        find.text('Your Right to Access, Correct & Delete Personal Data'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'phishing');
      await tester.pumpAndSettle();

      expect(
        find.text('Spotting Fake Urgency, Phishing Links & OTP Scams'),
        findsOneWidget,
      );
      expect(
        find.text('Your Right to Access, Correct & Delete Personal Data'),
        findsNothing,
      );

      await tester.tap(
        find.text('Spotting Fake Urgency, Phishing Links & OTP Scams'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Key Points'), findsOneWidget);
      expect(find.text('Practical Example'), findsOneWidget);
      expect(find.text('What You Can Do'), findsOneWidget);
      await tester.ensureVisible(find.text('Check Rights Items'));
      await tester.pumpAndSettle();
      expect(find.text('Check Rights Items'), findsOneWidget);

      await tester.tap(find.text('Check Rights Items'));
      await tester.pumpAndSettle();
      expect(controller.selectedTabIndex, 1);
      expect(controller.selectedChecklistCategory, SafetyCategory.rights);
    },
  );

  test(
    'M4 SharedPreferences persistence survives controller re-initialization and reset',
    () async {
      final first = GuardiaController();
      await first.initialize();
      await first.setThemeMode(ThemeMode.dark);
      await first.setAnswer('acc_two_factor', AssessmentAnswer.missing);
      await first.syncMissingToFollowUp();
      await first.addCustomFollowUp(
        title: 'Check phone SIM lock',
        category: SafetyCategory.devices,
        priority: SafetyPriority.medium,
      );
      first.dispose();

      final second = GuardiaController();
      addTearDown(second.dispose);
      await second.initialize();

      expect(second.themeMode, ThemeMode.dark);
      expect(second.answerFor('acc_two_factor'), AssessmentAnswer.missing);
      expect(second.followUps.length, 2);
      expect(
        second.followUps.any((i) => i.title == 'Check phone SIM lock'),
        isTrue,
      );

      await second.resetAssessmentAndFollowUps();
      expect(second.answeredCount, 0);
      expect(second.followUps, isEmpty);
    },
  );
}
