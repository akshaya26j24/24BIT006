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
  bool _isInitialized = false;
  String? _lastError;

  ThemeMode get themeMode => _themeMode;
  int get selectedTabIndex => _selectedTabIndex;
  SafetyCategory? get selectedChecklistCategory => _selectedChecklistCategory;
  bool get isInitialized => _isInitialized;
  String? get lastError => _lastError;

  Map<String, AssessmentAnswer> get answers => Map.unmodifiable(_answers);

  /// Follow-up items sorted with incomplete high-priority tasks first.
  List<FollowUpItem> get followUps => List.unmodifiable(
    <FollowUpItem>[..._followUps]..sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      final priorityCompare = a.priority.sortWeight.compareTo(
        b.priority.sortWeight,
      );
      if (priorityCompare != 0) return priorityCompare;
      return b.createdAtIso.compareTo(a.createdAtIso);
    }),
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

  int get completedFollowUpCount =>
      _followUps.where((item) => item.isCompleted).length;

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

  List<GuideTopic> topicsMatching({
    String query = '',
    SafetyCategory? category,
  }) {
    final normalized = query.trim().toLowerCase();
    return SafetyCatalog.topics.where((topic) {
      if (category != null && topic.category != category) return false;
      if (normalized.isEmpty) return true;
      final haystack = [
        topic.title,
        topic.summary,
        topic.example,
        ...topic.keyPoints,
        ...topic.practicalSteps,
      ].join(' ').toLowerCase();
      return haystack.contains(normalized);
    }).toList(growable: false);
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
    try {
      _lastError = null;
      _themeMode = await _storage.loadThemeMode();
      _answers
        ..clear()
        ..addAll(await _storage.loadAnswers());
      _followUps
        ..clear()
        ..addAll(await _storage.loadFollowUps());
    } catch (error) {
      _lastError = 'Could not load saved local data: $error';
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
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
    await _persistAnswers();
    notifyListeners();
  }

  /// Saves a single missing checklist item into the follow-up plan if not already present.
  Future<bool> saveQuestionAsFollowUp(ChecklistQuestion question) async {
    if (isQuestionSavedAsFollowUp(question.id)) {
      return false;
    }
    _followUps.add(_buildFollowUpFromQuestion(question));
    await _persistFollowUps();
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
    await _persistFollowUps();
    notifyListeners();
    return toAdd.length;
  }

  Future<bool> addCustomFollowUp({
    required String title,
    required SafetyCategory category,
    required SafetyPriority priority,
    String notes = '',
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return false;

    final now = DateTime.now();
    _followUps.add(
      FollowUpItem(
        id: 'custom_${now.microsecondsSinceEpoch}',
        title: trimmed,
        category: category,
        priority: priority,
        notes: notes.trim(),
        createdAtIso: now.toIso8601String(),
      ),
    );
    await _persistFollowUps();
    notifyListeners();
    return true;
  }

  Future<void> toggleFollowUpCompleted(String id) async {
    final index = _followUps.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final current = _followUps[index];
    _followUps[index] = current.copyWith(isCompleted: !current.isCompleted);
    await _persistFollowUps();
    notifyListeners();
  }

  Future<void> updateFollowUpPriority(
    String id,
    SafetyPriority priority,
  ) async {
    final index = _followUps.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _followUps[index] = _followUps[index].copyWith(priority: priority);
    await _persistFollowUps();
    notifyListeners();
  }

  Future<void> removeFollowUp(String id) async {
    _followUps.removeWhere((item) => item.id == id);
    await _persistFollowUps();
    notifyListeners();
  }

  Future<int> clearCompletedFollowUps() async {
    final before = _followUps.length;
    _followUps.removeWhere((item) => item.isCompleted);
    final removed = before - _followUps.length;
    if (removed > 0) {
      await _persistFollowUps();
      notifyListeners();
    }
    return removed;
  }

  Future<void> resetAssessmentAndFollowUps() async {
    _answers.clear();
    _followUps.clear();
    _selectedChecklistCategory = null;
    try {
      await _storage.clearProgress();
      _lastError = null;
    } catch (error) {
      _lastError = 'Could not clear stored progress: $error';
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    try {
      await _storage.saveThemeMode(mode);
      _lastError = null;
    } catch (error) {
      _lastError = 'Could not save theme preference: $error';
    }
    notifyListeners();
  }

  String buildPlainTextSummary() {
    final buffer = StringBuffer()
      ..writeln('GUARDIA — Online Safety Checklist Summary')
      ..writeln(
        'Readiness: $readinessPercent% ($answeredCount/$totalQuestionCount reviewed, $completedCount done, $missingCount missing)',
      )
      ..writeln('');

    for (final cat in categoryReadinessList) {
      buffer.writeln(
        '- ${cat.category.label}: ${cat.applicableCount == 0 ? 'Not started' : '${cat.readinessPercent}%'} '
        '(${cat.doneCount} done, ${cat.missingCount} missing)',
      );
    }

    buffer.writeln('');
    if (followUps.isEmpty) {
      buffer.writeln('Prioritized Follow-Up Checklist: None saved.');
    } else {
      buffer.writeln('Prioritized Follow-Up Checklist:');
      for (final item in followUps) {
        final mark = item.isCompleted ? '[x]' : '[ ]';
        buffer.writeln(
          '$mark [${item.priority.label.toUpperCase()}] ${item.title} (${item.category.shortLabel})',
        );
      }
    }
    return buffer.toString().trimRight();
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

  Future<void> _persistAnswers() async {
    try {
      await _storage.saveAnswers(_answers);
      _lastError = null;
    } catch (error) {
      _lastError = 'Could not save checklist answers: $error';
    }
  }

  Future<void> _persistFollowUps() async {
    try {
      await _storage.saveFollowUps(_followUps);
      _lastError = null;
    } catch (error) {
      _lastError = 'Could not save follow-up items: $error';
    }
  }
}
