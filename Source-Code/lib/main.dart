import 'package:flutter/material.dart';
import 'package:guardia/app.dart';
import 'package:guardia/state/guardia_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = GuardiaController();
  await controller.initialize();
  runApp(GuardiaApp(controller: controller));
}
