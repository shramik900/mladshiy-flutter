import 'package:flutter/material.dart';
import 'app/mladshiy_app.dart';
import 'shared/app_language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLanguage.load();
  runApp(const MladshiyApp(enable3D: true));
}
