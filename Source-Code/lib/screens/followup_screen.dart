import 'package:flutter/material.dart';
import 'package:guardia/state/guardia_controller.dart';

/// Prioritized follow-up action checklist screen (skeleton for Step 3).
class FollowUpScreen extends StatelessWidget {
  const FollowUpScreen({super.key, required this.controller});

  final GuardiaController controller;

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('GUARDIA — Follow-Up Plan'),
    );
  }
}
