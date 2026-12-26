import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:guardia/models/safety_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first local persistence service backed by SharedPreferences.
class StorageService {
  StorageService({bool memoryOnly = false}) : _memoryOnly = memoryOnly;

  /// Creates an in-memory storage instance (useful for isolated tests).
  factory StorageService.inMemory() => StorageService(memoryOnly: true);

  static const String _answersKey = 'guardia_answers_v1';
  static const String _followUpsKey = 'guardia_followups_v1';
  static const String _themeModeKey = 'guardia_theme_mode_v1';

  final bool _memoryOnly;
  Map<String, AssessmentAnswer> _memAnswers = <String, AssessmentAnswer>{};
  List<FollowUpItem> _memFollowUps = <FollowUpItem>[];
  ThemeMode _memThemeMode = ThemeMode.system;

  Future<Map<String, AssessmentAnswer>> loadAnswers() async {
    if (_memoryOnly) {
      return Map<String, AssessmentAnswer>.from(_memAnswers);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_answersKey);
      if (raw == null || raw.isEmpty) return <String, AssessmentAnswer>{};

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return <String, AssessmentAnswer>{};
      }

      final result = <String, AssessmentAnswer>{};
      for (final entry in decoded.entries) {
        final name = entry.value?.toString();
        for (final answer in AssessmentAnswer.values) {
          if (answer.name == name && answer != AssessmentAnswer.unanswered) {
            result[entry.key] = answer;
            break;
          }
        }
      }
      return result;
    } catch (_) {
      return <String, AssessmentAnswer>{};
    }
  }

  Future<void> saveAnswers(Map<String, AssessmentAnswer> answers) async {
    if (_memoryOnly) {
      _memAnswers = Map<String, AssessmentAnswer>.from(answers);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      answers.map((key, value) => MapEntry(key, value.name)),
    );
    await prefs.setString(_answersKey, encoded);
  }

  Future<List<FollowUpItem>> loadFollowUps() async {
    if (_memoryOnly) {
      return List<FollowUpItem>.from(_memFollowUps);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_followUpsKey);
      if (raw == null || raw.isEmpty) return <FollowUpItem>[];

      final decoded = jsonDecode(raw);
      if (decoded is! List) return <FollowUpItem>[];

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(FollowUpItem.fromJson)
          .where((item) => item.id.isNotEmpty && item.title.isNotEmpty)
          .toList();
    } catch (_) {
      return <FollowUpItem>[];
    }
  }

  Future<void> saveFollowUps(List<FollowUpItem> items) async {
    if (_memoryOnly) {
      _memFollowUps = List<FollowUpItem>.from(items);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_followUpsKey, encoded);
  }

  Future<ThemeMode> loadThemeMode() async {
    if (_memoryOnly) {
      return _memThemeMode;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_themeModeKey);
      for (final mode in ThemeMode.values) {
        if (mode.name == raw) return mode;
      }
      return ThemeMode.system;
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    if (_memoryOnly) {
      _memThemeMode = mode;
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<void> clearProgress() async {
    if (_memoryOnly) {
      _memAnswers = <String, AssessmentAnswer>{};
      _memFollowUps = <FollowUpItem>[];
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_answersKey);
    await prefs.remove(_followUpsKey);
  }
}
