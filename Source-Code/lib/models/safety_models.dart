import 'package:flutter/material.dart';

/// Core domain models for GUARDIA's checklist assessment, follow-ups, and guide.
enum SafetyCategory { accounts, privacy, devices, rights }

extension SafetyCategoryX on SafetyCategory {
  String get label => switch (this) {
    SafetyCategory.accounts => 'Accounts & Passwords',
    SafetyCategory.privacy => 'Privacy & Sharing',
    SafetyCategory.devices => 'Devices & Networks',
    SafetyCategory.rights => 'Rights & Reporting',
  };

  String get shortLabel => switch (this) {
    SafetyCategory.accounts => 'Accounts',
    SafetyCategory.privacy => 'Privacy',
    SafetyCategory.devices => 'Devices',
    SafetyCategory.rights => 'Rights',
  };

  String get summary => switch (this) {
    SafetyCategory.accounts =>
      'Strong unique passwords, 2-step verification, and recovery backups.',
    SafetyCategory.privacy =>
      'Profile visibility, app permissions, and safe sharing habits.',
    SafetyCategory.devices =>
      'Screen locks, OS updates, and safer public Wi-Fi practices.',
    SafetyCategory.rights =>
      'Know your data rights, spot scams, and report abuse or breaches.',
  };

  IconData get icon => switch (this) {
    SafetyCategory.accounts => Icons.lock_outline,
    SafetyCategory.privacy => Icons.visibility_off_outlined,
    SafetyCategory.devices => Icons.devices_outlined,
    SafetyCategory.rights => Icons.gavel_outlined,
  };
}

enum SafetyPriority { high, medium, low }

extension SafetyPriorityX on SafetyPriority {
  String get label => switch (this) {
    SafetyPriority.high => 'High',
    SafetyPriority.medium => 'Medium',
    SafetyPriority.low => 'Low',
  };

  int get sortWeight => switch (this) {
    SafetyPriority.high => 0,
    SafetyPriority.medium => 1,
    SafetyPriority.low => 2,
  };
}

enum AssessmentAnswer { unanswered, done, missing, notApplicable }

extension AssessmentAnswerX on AssessmentAnswer {
  String get label => switch (this) {
    AssessmentAnswer.unanswered => 'Unanswered',
    AssessmentAnswer.done => 'Done',
    AssessmentAnswer.missing => 'Missing',
    AssessmentAnswer.notApplicable => 'N/A',
  };
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  if (name == null) return fallback;
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}

class CategoryReadiness {
  const CategoryReadiness({
    required this.category,
    required this.totalQuestions,
    required this.answeredCount,
    required this.doneCount,
    required this.missingCount,
    required this.readinessPercent,
  });

  final SafetyCategory category;
  final int totalQuestions;
  final int answeredCount;
  final int doneCount;
  final int missingCount;
  final int readinessPercent;

  int get applicableCount => doneCount + missingCount;
}

class ChecklistQuestion {
  const ChecklistQuestion({
    required this.id,
    required this.title,
    required this.category,
    required this.defaultPriority,
    required this.plainSummary,
    required this.example,
    required this.actionSteps,
  });

  final String id;
  final String title;
  final SafetyCategory category;
  final SafetyPriority defaultPriority;
  final String plainSummary;
  final String example;
  final List<String> actionSteps;
}

class FollowUpItem {
  const FollowUpItem({
    required this.id,
    this.sourceQuestionId,
    required this.title,
    required this.category,
    required this.priority,
    this.notes = '',
    this.isCompleted = false,
    required this.createdAtIso,
  });

  final String id;
  final String? sourceQuestionId;
  final String title;
  final SafetyCategory category;
  final SafetyPriority priority;
  final String notes;
  final bool isCompleted;
  final String createdAtIso;

  FollowUpItem copyWith({
    String? id,
    String? sourceQuestionId,
    String? title,
    SafetyCategory? category,
    SafetyPriority? priority,
    String? notes,
    bool? isCompleted,
    String? createdAtIso,
  }) {
    return FollowUpItem(
      id: id ?? this.id,
      sourceQuestionId: sourceQuestionId ?? this.sourceQuestionId,
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAtIso: createdAtIso ?? this.createdAtIso,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'sourceQuestionId': sourceQuestionId,
      'title': title,
      'category': category.name,
      'priority': priority.name,
      'notes': notes,
      'isCompleted': isCompleted,
      'createdAtIso': createdAtIso,
    };
  }

  factory FollowUpItem.fromJson(Map<String, dynamic> json) {
    return FollowUpItem(
      id: (json['id'] as String?) ?? '',
      sourceQuestionId: json['sourceQuestionId'] as String?,
      title: (json['title'] as String?) ?? '',
      category: _enumByName(
        SafetyCategory.values,
        json['category'] as String?,
        SafetyCategory.accounts,
      ),
      priority: _enumByName(
        SafetyPriority.values,
        json['priority'] as String?,
        SafetyPriority.medium,
      ),
      notes: (json['notes'] as String?) ?? '',
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      createdAtIso: (json['createdAtIso'] as String?) ?? '',
    );
  }
}

class GuideTopic {
  const GuideTopic({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.keyPoints,
    required this.example,
    required this.practicalSteps,
  });

  final String id;
  final String title;
  final SafetyCategory category;
  final String summary;
  final List<String> keyPoints;
  final String example;
  final List<String> practicalSteps;
}
