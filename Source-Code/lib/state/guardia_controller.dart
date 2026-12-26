import 'package:flutter/material.dart';
import 'package:guardia/data/safety_catalog.dart';
import 'package:guardia/models/safety_models.dart';
import 'package:guardia/services/storage_service.dart';

/// Application state controller for GUARDIA.
class GuardiaController extends ChangeNotifier {
  GuardiaController({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;

  ThemeMode _themeMode = ThemeMode.system;
  int _selectedTabIndex = 0;
  SafetyCategory? _selectedChecklistCategory;
  final Map<String, AssessmentAnswer> _answers = <String, AssessmentAnswer>{};
  final List<FollowUpItem> _followUps = <FollowUpItem>[];

  ThemeMode get themeMode => _themeMode;
  int get selectedTabIndex => _selectedTabIndex;
  SafetyCategory? get selectedChecklistCategory => _selectedChecklistCategory;
  Map<String, AssessmentAnswer> get answers => Map.unmodifiable(_answers);
  List<FollowUpItem> get followUps => List.unmodifiable(
    <FollowUpItem>[..._followUps]
      ..sort((a, b) => a.priority.sortWeight.compareTo(b.priority.sortWeight)),
  );

  int get totalQuestionCount => SafetyCatalog.questions.length;

  int get answeredCount => _answers.values
      .where((answer) => answer != AssessmentAnswer.unanswered)
      .length;

  int get completedCount => _answers.values
      .where((answer) => answer == AssessmentAnswer.done)
      .length;

  int get missingCount => _answers.values
      .where((answer) => answer == AssessmentAnswer.missing)
      .length;

  int get openFollowUpCount =>
      _followUps.where((item) => !item.isCompleted).length;

  int get readinessPercent {
    final applicable = _answers.values
        .where(
          (a) => a == AssessmentAnswer.done || a == AssessmentAnswer.missing,
        )
        .length;
    if (applicable == 0) return 0;
    return ((completedCount / applicable) * 100).round();
  }

  AssessmentAnswer answerFor(String questionId) =>
      _answers[questionId] ?? AssessmentAnswer.unanswered;

  List<ChecklistQuestion> questionsForCategory(SafetyCategory? category) {
    if (category == null) return SafetyCatalog.questions;
    return SafetyCatalog.questions
        .where((q) => q.category == category)
        .toList(growable: false);
  }

  CategoryReadiness categoryReadiness(SafetyCategory category) {
    final items = questionsForCategory(category);
    var answered = 0;
    var done = 0;
    var missing = 0;

    for (final q in items) {
      final ans = answerFor(q.id);
      if (ans != AssessmentAnswer.unanswered) {
        answered++;
      }
      if (ans == AssessmentAnswer.done) {
        done++;
      } else if (ans == AssessmentAnswer.missing) {
        missing++;
      }
    }

    final applicable = done + missing;
    final percent = applicable == 0 ? 0 : ((done / applicable) * 100).round();

    return CategoryReadiness(
      category: category,
      totalQuestions: items.length,
      answeredCount: answered,
      doneCount: done,
      missingCount: missing,
      readinessPercent: percent,
    );
  }

  List<CategoryReadiness> get categoryReadinessList => SafetyCategory.values
      .map(categoryReadiness)
      .toList(growable: false);

  /// All questions currently marked as Missing, prioritized High -> Medium -> Low.
  List<ChecklistQuestion> get missingQuestions {
    final missing = SafetyCatalog.questions
        .where((q) => answerFor(q.id) == AssessmentAnswer.missing)
        .toList(growable: false);
    missing.sort(
      (a, b) => a.defaultPriority.sortWeight.compareTo(
        b.defaultPriority.sortWeight,
      ),
    );
    return missing;
  }

  bool isQuestionSavedAsFollowUp(String questionId) {
    return _followUps.any((item) => item.sourceQuestionId == questionId);
  }

  List<ChecklistQuestion> get unsavedMissingQuestions => missingQuestions
      .where((q) => !isQuestionSavedAsFollowUp(q.id))
      .toList(growable: false);

  Future<void> initialize() async {
    _themeMode = await _storage.loadThemeMode();
    _answers
      ..clear()
      ..addAll(await _storage.loadAnswers());
    _followUps
      ..clear()
      ..addAll(await _storage.loadFollowUps());
    notifyListeners();
  }

  void setTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setChecklistCategory(SafetyCategory? category) {
    if (_selectedChecklistCategory == category) return;
    _selectedChecklistCategory = category;
    notifyListeners();
  }

  void openChecklistForCategory(SafetyCategory? category) {
    _selectedChecklistCategory = category;
    _selectedTabIndex = 1;
    notifyListeners();
  }

  Future<void> setAnswer(String questionId, AssessmentAnswer answer) async {
    if (answer == AssessmentAnswer.unanswered) {
      _answers.remove(questionId);
    } else {
      _answers[questionId] = answer;
    }
    await _storage.saveAnswers(_answers);
    notifyListeners();
  }

  /// Saves a single missing checklist item into the follow-up plan if not already present.
  Future<bool> saveQuestionAsFollowUp(ChecklistQuestion question) async {
    if (isQuestionSavedAsFollowUp(question.id)) {
      return false;
    }
    _followUps.add(_buildFollowUpFromQuestion(question));
    await _storage.saveFollowUps(_followUps);
    notifyListeners();
    return true;
  }

  /// Saves all unsaved missing checklist items into the prioritized follow-up list.
  Future<int> syncMissingToFollowUp() async {
    final toAdd = unsavedMissingQuestions;
    if (toAdd.isEmpty) return 0;

    for (final q in toAdd) {
      _followUps.add(_buildFollowUpFromQuestion(q));
    }
    await _storage.saveFollowUps(_followUps);
    notifyListeners();
    return toAdd.length;
  }

  FollowUpItem _buildFollowUpFromQuestion(ChecklistQuestion question) {
    return FollowUpItem(
      id: 'gap_${question.id}',
      sourceQuestionId: question.id,
      title: question.title,
      category: question.category,
      priority: question.defaultPriority,
      notes: question.actionSteps.isNotEmpty
          ? question.actionSteps.first
          : question.plainSummary,
      createdAtIso: DateTime.now().toIso8601String(),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _storage.saveThemeMode(mode);
    notifyListeners();
  }
}
