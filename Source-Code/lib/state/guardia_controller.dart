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
  final Map<String, AssessmentAnswer> _answers = <String, AssessmentAnswer>{};
  final List<FollowUpItem> _followUps = <FollowUpItem>[];

  ThemeMode get themeMode => _themeMode;
  int get selectedTabIndex => _selectedTabIndex;
  Map<String, AssessmentAnswer> get answers => Map.unmodifiable(_answers);
  List<FollowUpItem> get followUps => List.unmodifiable(_followUps);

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

  Future<void> setAnswer(String questionId, AssessmentAnswer answer) async {
    if (answer == AssessmentAnswer.unanswered) {
      _answers.remove(questionId);
    } else {
      _answers[questionId] = answer;
    }
    await _storage.saveAnswers(_answers);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _storage.saveThemeMode(mode);
    notifyListeners();
  }
}
