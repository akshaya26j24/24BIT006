import 'package:flutter/material.dart';
import 'package:guardia/models/safety_models.dart';

/// Offline-first local persistence service abstraction (stubbed for Step 3).
class StorageService {
  Future<Map<String, AssessmentAnswer>> loadAnswers() async {
    return <String, AssessmentAnswer>{};
  }

  Future<void> saveAnswers(Map<String, AssessmentAnswer> answers) async {}

  Future<List<FollowUpItem>> loadFollowUps() async {
    return <FollowUpItem>[];
  }

  Future<void> saveFollowUps(List<FollowUpItem> items) async {}

  Future<ThemeMode> loadThemeMode() async {
    return ThemeMode.system;
  }

  Future<void> saveThemeMode(ThemeMode mode) async {}
}
