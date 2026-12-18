import 'package:flutter/material.dart';
import 'package:guardia/state/guardia_controller.dart';

/// Plain-language digital rights and practical guidance screen (skeleton for Step 3).
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key, required this.controller});

  final GuardiaController controller;

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('GUARDIA — Rights & Guide'),
    );
  }
}
